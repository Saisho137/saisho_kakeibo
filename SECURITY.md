# Security

## Supported versions

Only the [latest release](https://github.com/Saisho137/saisho_kakeibo/releases/latest) gets fixes.

## Report a vulnerability

Please don't open a public issue. Use [Report a vulnerability](https://github.com/Saisho137/saisho_kakeibo/security/advisories/new), which only the maintainer can read. Include the app's version, your Android version and the steps to reproduce it, never your real financial data.

This is a personal project, so there is no guaranteed response time and no bounty.

## Known limits

- **Exported backups are not encrypted.** The app says so before exporting.
- **The app has no lock of its own:** whoever unlocks the phone can open it.

## Check that an APK is the official one

Official APKs are only published in [Releases](https://github.com/Saisho137/saisho_kakeibo/releases) and signed with the certificate whose SHA-256 is:

`F3:87:75:8A:A1:D9:1F:93:CA:DD:B5:9A:98:23:E7:86:2A:BA:8B:B1:8C:8D:C1:2E:AC:72:7D:B1:62:18:B8:47`

To see the one of an APK, with Android's build tools: `apksigner verify --print-certs kakeibo.apk`

From version 1.0.0 on, GitHub also certifies that each APK was built from this repository's code: `gh attestation verify kakeibo.apk --repo Saisho137/saisho_kakeibo`
