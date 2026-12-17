BEGIN;

-- NOTE: Trigger C takes FOR SHARE on merchant row while Trigger D takes
-- UPDATE on merchant row. Concurrent operations may deadlock; PostgreSQL
-- detects and aborts one transaction. Retry logic can be added later if needed.

-- NOTE: app.audit_source is set by admin RPCs to prevent duplicate audit.
-- This is a PostgreSQL custom setting, transaction-local via set_config(..., true).
-- It is not a security boundary; it only prevents internal duplicate audit entries.
-- The setting is used internally by the functions defined in this migration.

CREATE OR REPLACE FUNCTION private.audit_loyalty_program_changes()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_old jsonb;
  v_new jsonb;
  v_row jsonb;
  v_merchant_id uuid;
  v_entity_id text;
  v_action text;
BEGIN
  IF current_setting('app.audit_source', true) = 'rpc' THEN
    RETURN NULL;
  END IF;

  IF TG_OP = 'INSERT' THEN
    v_new := to_jsonb(NEW);
    v_row := v_new;
    v_action := 'loyalty_program.created';
  ELSIF TG_OP = 'UPDATE' THEN
    v_old := to_jsonb(OLD);
    v_new := to_jsonb(NEW);
    v_row := v_new;
    v_action := 'loyalty_program.updated';
  ELSE
    v_old := to_jsonb(OLD);
    v_row := v_old;
    v_action := 'loyalty_program.deleted';
  END IF;

  v_merchant_id := nullif(v_row ->> 'merchant_id', '')::uuid;
  v_entity_id := v_row ->> 'id';

  INSERT INTO public.audit_events (
    actor_user_id, merchant_id, action, entity_type, entity_id, details
  )
  VALUES (
    (SELECT auth.uid()),
    v_merchant_id,
    v_action,
    'loyalty_program',
    v_entity_id,
    jsonb_build_object(
      'old', v_old,
      'new', v_new,
      'audit_source',
      coalesce(nullif(current_setting('app.audit_source', true), ''), 'trigger')
    )
  );

  RETURN NULL;
END;
$function$;

REVOKE ALL ON FUNCTION private.audit_loyalty_program_changes()
  FROM PUBLIC, anon, authenticated;

CREATE TRIGGER loyalty_programs_audit
AFTER INSERT OR UPDATE OR DELETE ON public.loyalty_programs
FOR EACH ROW EXECUTE FUNCTION private.audit_loyalty_program_changes();


CREATE OR REPLACE FUNCTION private.audit_reward_changes()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_old jsonb;
  v_new jsonb;
  v_row jsonb;
  v_merchant_id uuid;
  v_entity_id text;
  v_action text;
BEGIN
  IF current_setting('app.audit_source', true) = 'rpc' THEN
    RETURN NULL;
  END IF;

  IF TG_OP = 'INSERT' THEN
    v_new := to_jsonb(NEW);
    v_row := v_new;
    v_action := 'reward.created';
  ELSIF TG_OP = 'UPDATE' THEN
    v_old := to_jsonb(OLD);
    v_new := to_jsonb(NEW);
    v_row := v_new;
    v_action := 'reward.updated';
  ELSE
    v_old := to_jsonb(OLD);
    v_row := v_old;
    v_action := 'reward.deleted';
  END IF;

  v_merchant_id := nullif(v_row ->> 'merchant_id', '')::uuid;
  v_entity_id := v_row ->> 'id';

  INSERT INTO public.audit_events (
    actor_user_id, merchant_id, action, entity_type, entity_id, details
  )
  VALUES (
    (SELECT auth.uid()),
    v_merchant_id,
    v_action,
    'reward',
    v_entity_id,
    jsonb_build_object(
      'old', v_old,
      'new', v_new,
      'audit_source',
      coalesce(nullif(current_setting('app.audit_source', true), ''), 'trigger')
    )
  );

  RETURN NULL;
END;
$function$;

REVOKE ALL ON FUNCTION private.audit_reward_changes()
  FROM PUBLIC, anon, authenticated;

CREATE TRIGGER rewards_audit
AFTER INSERT OR UPDATE OR DELETE ON public.rewards
FOR EACH ROW EXECUTE FUNCTION private.audit_reward_changes();


CREATE OR REPLACE FUNCTION private.prevent_program_activation_for_suspended_merchant()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_merchant_state public.merchant_state;
BEGIN
  IF NEW.state IS DISTINCT FROM 'active'::public.program_state THEN
    RETURN NEW;
  END IF;

  -- An already-active program may be updated while its merchant is suspended;
  -- the merchant suspension trigger is responsible for pausing it.
  IF TG_OP = 'UPDATE'
     AND OLD.state = 'active'::public.program_state
     AND OLD.merchant_id = NEW.merchant_id THEN
    RETURN NEW;
  END IF;

  SELECT status
    INTO v_merchant_state
    FROM public.merchants
   WHERE id = NEW.merchant_id
   FOR SHARE;

  IF v_merchant_state IS DISTINCT FROM 'active'::public.merchant_state THEN
    RAISE EXCEPTION 'loyalty program cannot be activated unless merchant is active'
      USING ERRCODE = '23514';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION private.prevent_program_activation_for_suspended_merchant()
  FROM PUBLIC, anon, authenticated;

CREATE TRIGGER loyalty_programs_activation_guard
BEFORE INSERT OR UPDATE ON public.loyalty_programs
FOR EACH ROW EXECUTE FUNCTION private.prevent_program_activation_for_suspended_merchant();


CREATE OR REPLACE FUNCTION private.admin_set_loyalty_program_state(
  p_program_id uuid,
  p_state public.program_state
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_program public.loyalty_programs%rowtype;
  v_merchant_state public.merchant_state;
BEGIN
  IF (SELECT auth.uid()) IS NULL THEN
    RAISE EXCEPTION 'authentication required' USING ERRCODE = '28000';
  END IF;
  IF NOT private.is_platform_admin() THEN
    RAISE EXCEPTION 'platform administrator required' USING ERRCODE = '42501';
  END IF;
  IF p_program_id IS NULL OR p_state IS NULL THEN
    RAISE EXCEPTION 'program and target state are required' USING ERRCODE = '22023';
  END IF;

  SELECT * INTO v_program
    FROM public.loyalty_programs
   WHERE id = p_program_id
   FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'loyalty program not found' USING ERRCODE = 'P0002';
  END IF;
  IF v_program.state = p_state THEN
    RETURN jsonb_build_object('ok', true, 'changed', false, 'state', v_program.state);
  END IF;
  IF v_program.state = 'archived' THEN
    RETURN jsonb_build_object('ok', false, 'error', 'archived_is_terminal');
  END IF;
  IF NOT (
    (v_program.state = 'draft' AND p_state IN ('active', 'archived'))
    OR (v_program.state = 'active' AND p_state IN ('paused', 'archived'))
    OR (v_program.state = 'paused' AND p_state IN ('active', 'archived'))
  ) THEN
    RETURN jsonb_build_object('ok', false, 'error', 'invalid_state_transition');
  END IF;

  IF p_state = 'active' THEN
    SELECT status INTO v_merchant_state
      FROM public.merchants
     WHERE id = v_program.merchant_id;
    IF v_merchant_state IS DISTINCT FROM 'active'::public.merchant_state THEN
      RETURN jsonb_build_object('ok', false, 'error', 'merchant_not_active');
    END IF;
  END IF;

  PERFORM set_config('app.audit_source', 'rpc', true);
  UPDATE public.loyalty_programs
     SET state = p_state
   WHERE id = p_program_id;

  INSERT INTO public.audit_events (
    actor_user_id, merchant_id, action, entity_type, entity_id, details
  )
  VALUES (
    (SELECT auth.uid()),
    v_program.merchant_id,
    'platform.loyalty_program_state_changed',
    'loyalty_program',
    p_program_id::text,
    jsonb_build_object(
      'previous_state', v_program.state,
      'new_state', p_state,
      'program_name', v_program.name
    )
  );

  RETURN jsonb_build_object('ok', true, 'changed', true, 'state', p_state);
END;
$function$;

REVOKE ALL ON FUNCTION private.admin_set_loyalty_program_state(uuid, public.program_state)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.admin_set_loyalty_program_state(uuid, public.program_state)
  TO authenticated;


CREATE OR REPLACE FUNCTION private.admin_set_reward_active(
  p_reward_id uuid,
  p_active boolean
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_reward public.rewards%rowtype;
  v_program_state public.program_state;
  v_merchant_state public.merchant_state;
BEGIN
  IF (SELECT auth.uid()) IS NULL THEN
    RAISE EXCEPTION 'authentication required' USING ERRCODE = '28000';
  END IF;
  IF NOT private.is_platform_admin() THEN
    RAISE EXCEPTION 'platform administrator required' USING ERRCODE = '42501';
  END IF;
  IF p_reward_id IS NULL OR p_active IS NULL THEN
    RAISE EXCEPTION 'reward and target state required' USING ERRCODE = '22023';
  END IF;

  SELECT * INTO v_reward
    FROM public.rewards
   WHERE id = p_reward_id
   FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'reward not found' USING ERRCODE = 'P0002';
  END IF;
  IF v_reward.is_active = p_active THEN
    RETURN jsonb_build_object('ok', true, 'changed', false, 'is_active', v_reward.is_active);
  END IF;

  IF p_active THEN
    SELECT state INTO v_program_state
      FROM public.loyalty_programs
     WHERE id = v_reward.program_id;
    SELECT status INTO v_merchant_state
      FROM public.merchants
     WHERE id = v_reward.merchant_id;
    IF v_program_state IS DISTINCT FROM 'active'::public.program_state
       OR v_merchant_state IS DISTINCT FROM 'active'::public.merchant_state THEN
      RETURN jsonb_build_object('ok', false, 'error', 'active_program_and_merchant_required');
    END IF;
  END IF;

  PERFORM set_config('app.audit_source', 'rpc', true);
  UPDATE public.rewards
     SET is_active = p_active
   WHERE id = p_reward_id;

  INSERT INTO public.audit_events (
    actor_user_id, merchant_id, action, entity_type, entity_id, details
  )
  VALUES (
    (SELECT auth.uid()),
    v_reward.merchant_id,
    'platform.reward_status_changed',
    'reward',
    p_reward_id::text,
    jsonb_build_object(
      'previous_active', v_reward.is_active,
      'active', p_active,
      'title', v_reward.title
    )
  );

  RETURN jsonb_build_object('ok', true, 'changed', true, 'is_active', p_active);
END;
$function$;

REVOKE ALL ON FUNCTION private.admin_set_reward_active(uuid, boolean)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.admin_set_reward_active(uuid, boolean)
  TO authenticated;


CREATE OR REPLACE FUNCTION private.pause_programs_on_merchant_suspension()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_previous_audit_source text;
BEGIN
  v_previous_audit_source :=
    nullif(current_setting('app.audit_source', true), '');

  -- audit_source = 'auto-pause' identifies programs paused automatically
  -- because their merchant was suspended. Trigger A records this reason.
  PERFORM set_config('app.audit_source', 'auto-pause', true);

  UPDATE public.loyalty_programs
     SET state = 'paused'::public.program_state
   WHERE merchant_id = NEW.id
     AND state = 'active'::public.program_state;

  PERFORM set_config(
    'app.audit_source',
    coalesce(v_previous_audit_source, ''),
    true
  );

  RETURN NULL;
END;
$function$;

REVOKE ALL ON FUNCTION private.pause_programs_on_merchant_suspension()
  FROM PUBLIC, anon, authenticated;

CREATE TRIGGER merchants_auto_pause_loyalty_programs
AFTER UPDATE OF status ON public.merchants
FOR EACH ROW
WHEN (
  NEW.status = 'suspended'::public.merchant_state
  AND OLD.status IS DISTINCT FROM 'suspended'::public.merchant_state
)
EXECUTE FUNCTION private.pause_programs_on_merchant_suspension();

-- Programs remain paused when a merchant is reactivated; no automatic resume.

COMMIT;
