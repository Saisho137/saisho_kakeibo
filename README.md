# Saisho Kakeibo

[![CI](https://github.com/Saisho137/saisho_kakeibo/actions/workflows/ci.yml/badge.svg)](https://github.com/Saisho137/saisho_kakeibo/actions/workflows/ci.yml)

Personal finance app built with Flutter: an improved take on Monefy's fast expense tracking, with expenses classified into the four Kakeibo pillars (Survival, Leisure, Culture, Extras). Offline-first and Android-first.

## Highlights

- Record an expense in under five seconds: category first, then amount.
- Transfers as a first-class movement type, so paying a credit card or saving into a pocket never inflates income or expenses.
- Accounts of every kind: cash, bank, credit cards (with limit and payment day), investments and pockets.
- Payday-to-payday periods and recurring movements created automatically.
- Debts (owed and receivable), entities with price history, and reminders.
- Your data stays on your phone: export a backup to a file, import it on another phone, or take the movements to a spreadsheet as CSV.

New to the app? The [user manual](docs/user-manual.md) covers everything it does, step by step.

## Install (Android)

Kakeibo is free and open source, and it is not on the Play Store. Download the APK from the [latest release](https://github.com/Saisho137/saisho_kakeibo/releases/latest) and open it on your phone: `kakeibo-<version>-arm64-v8a.apk` works on almost every phone from the last years; if it fails to install, use `kakeibo-<version>-universal.apk`.

- Android will ask you to allow installs from that source (your browser or file manager). Allow it once.
- Play Protect may warn that the app is from an unknown developer. That is expected for apps outside the Play Store.
- To update, install the newer APK over the current one; your data stays on the phone. Keep the same variant (`arm64-v8a` or `universal`) you installed first: Android rejects switching from `arm64-v8a` to `universal`.

## Tech stack

Bootstrapped from [Archetype_Flutter](https://github.com/Saisho137/Archetype_Flutter): Flutter 3.50 · `material_ui` · Clean Architecture · `flutter_bloc` + `freezed` · `get_it` · `go_router` · `drift` · `very_good_analysis`.

App-specific packages:

| Concern | Package |
|---|---|
| Charts | Custom `CustomPainter` donut + `fl_chart` |
| Reminders | `flutter_local_notifications` + `timezone` |
| Backup | `archive` + `flutter_file_dialog` (Android's file picker) |

## Getting started

Requirements: Flutter 3.50 (see `.fvmrc`), Android SDK with API 37 and Java 17+.

```sh
make setup   # dependencies + git hooks
make run     # run on a device or emulator
make check   # format, lint, tests with coverage and build (same as CI)
```

Dependencies are pinned to exact versions in `pubspec.yaml` (no `^`) and GitHub Actions to commit SHAs, so nothing changes without review; Dependabot proposes updates (weekly for packages, monthly for actions).

`make help` lists every command. Architecture, conventions and guides are documented in the [archetype README](https://github.com/Saisho137/Archetype_Flutter#readme).
