# WATHAQ Android Release Signing

This document describes how to create, protect, and use the permanent Android
release signing key for WATHAQ.

## 1. Signing identity

The release workflow uses these GitHub Actions repository secrets:

| Secret | Description |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded JKS keystore |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Private-key alias |
| `ANDROID_KEY_PASSWORD` | Private-key password |

Expected key alias:

`wathaq-release`

Expected keystore filename on the developer's secure device:

`wathaq-release.jks`

## 2. Generate the permanent keystore

Generate the key on a trusted device with Java keytool:

```bash
keytool -genkeypair -v \
  -keystore wathaq-release.jks \
  -storetype JKS \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias wathaq-release
```

Use a strong keystore password. Record it securely.

When keytool asks for the key password, press ENTER to use the same
password as the keystore, or set a separate password and record it.

The certificate identity fields should identify WATHAQ. The certificate
subject is an identifier and does not need to match the application ID.

## 3. Verify the keystore

```bash
keytool -list -v \
  -keystore wathaq-release.jks \
  -alias wathaq-release
```

Confirm that the entry type is `PrivateKeyEntry`, the alias is
`wathaq-release`, and the certificate validity is correct.

Keep the SHA-256 certificate fingerprint in a secure record.

## 4. Create the Base64 value

Linux / Termux:

```bash
base64 -w 0 wathaq-release.jks > wathaq-keystore.base64
```

Windows PowerShell:

```powershell
$bytes = [IO.File]::ReadAllBytes("wathaq-release.jks")
[Convert]::ToBase64String($bytes) |
  Set-Content -NoNewline "wathaq-keystore.base64"
```

Base64 is an encoding, not encryption. Treat the resulting file as
a copy of the private signing key.

Never commit either the JKS file or its Base64 representation.

## 5. Configure GitHub Actions secrets

Open:

https://github.com/asdzko2023-pixel/Wathaq/settings/secrets/actions

Create the following **Repository secrets**:

- `ANDROID_KEYSTORE_BASE64`: the complete Base64 file content.
- `ANDROID_KEYSTORE_PASSWORD`: the keystore password.
- `ANDROID_KEY_ALIAS`: `wathaq-release`.
- `ANDROID_KEY_PASSWORD`: the private-key password.

If the key password was set to the same value as the keystore password,
use that same value for both secrets.

Do not put secret values in source files, workflow YAML, issues,
pull requests, logs, or chat messages.

## 6. Release workflow behavior

The `flutter-android-release.yml` workflow:

1. Checks that all four signing secrets are present.
2. Decodes the Base64 keystore into the runner's temporary directory.
3. Configures the generated Android Gradle Kotlin DSL file for release signing.
4. Builds the three ABI-specific release APKs.
5. Checks that the ARM64 APK has a non-debug signing certificate.
6. Uploads the APK artifacts only after successful verification.

The separate `flutter-android.yml` debug workflow must remain unchanged.

## 7. Backup and recovery

Keep at least two independent backups of the original
`wathaq-release.jks` file.

Recommended:

- One encrypted offline backup.
- One additional encrypted backup in a separate secure location.

Keep the keystore password, key password, alias, and certificate
fingerprint in a secure password manager or equivalent protected record.

Do not store the only backup on the phone used to generate the key.

Losing the private key or its passwords can prevent future APK updates
from being accepted as updates to the installed application.

## 8. GitHub Codespaces

Codespaces is optional. The release workflow runs on GitHub Actions and
does not require a Codespace.

If Codespaces is used to inspect or edit the project:

- Do not commit the JKS file or Base64 file.
- Do not paste signing secrets into terminal commands or source files.
- Do not print secret values in terminal output.
- Do not use an ephemeral Codespace as the only location for the signing key.
- Keep the permanent keystore and independent backups in secure storage.

The GitHub Actions repository secrets are consumed by the release
workflow; they do not need to be copied into the repository.

## 9. Important Android update compatibility note

Android accepts an APK update only when its signing identity is compatible
with the installed application.

If an existing WATHAQ installation was signed with a different debug key,
the permanently signed release APK may not install as an in-place update.
A one-time uninstall and reinstall may be required.

After moving to the permanent release key, preserve that same key for
every future release.
