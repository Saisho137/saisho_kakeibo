# Saisho Kakeibo

[![CI](https://github.com/Saisho137/saisho_kakeibo/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Saisho137/saisho_kakeibo/actions/workflows/ci.yml) [![Latest release](https://img.shields.io/github/v/release/Saisho137/saisho_kakeibo)](https://github.com/Saisho137/saisho_kakeibo/releases/latest) [![License: PolyForm Strict 1.0.0](https://img.shields.io/badge/license-PolyForm%20Strict%201.0.0-blue)](LICENSE.md)

Personal finance app for Android: record an expense in seconds, know your real balance in every account and see where your money goes, by category and by the four Kakeibo pillars (Survival, Leisure, Culture, Extras). No account, no ads, no internet.

**[Download the APK](https://github.com/Saisho137/saisho_kakeibo/releases/latest)** · **[User manual](docs/user-manual.md)** · **[Privacy](PRIVACY.md)**

<p align="center">
  <img src="docs/images/home.webp" width="24%" alt="Home: donut of expenses by category and pillar, with income, expenses, transfers and the balance">
  <img src="docs/images/new-expense.webp" width="24%" alt="New expense: amount with a calculator keypad, entity, note and category">
  <img src="docs/images/history.webp" width="24%" alt="History: expenses grouped by category, with their share of the total">
  <img src="docs/images/home-ai-dark.webp" width="24%" alt="Home in the Ai theme, dark mode">
</p>

## Highlights

- **Fast:** category first, then the amount, on a calculator keypad.
- **Honest numbers:** transfers are their own kind of movement, so paying a credit card or saving into a pocket never inflates income or expenses.
- **Every kind of account:** cash, bank, credit cards (with limit and payment day), investments and pockets, in more than one currency.
- **Payday-to-payday periods**, with recurring movements created on their own.
- **Debts** you owe and are owed, entities with price history, and reminders.
- **Private:** the app has no internet permission, so your data can't leave the phone unless you export it.
- **Yours:** export a backup to a file, import it on another phone, or take the movements to a spreadsheet as CSV.

## Install (Android)

Kakeibo is free and is not on the Play Store. Download the APK from the [latest release](https://github.com/Saisho137/saisho_kakeibo/releases/latest) and open it on your phone: `kakeibo-<version>-arm64-v8a.apk` works on almost every phone from the last years; if it fails to install, use `kakeibo-<version>-universal.apk`.

- Android will ask you to allow installs from that source (your browser or file manager). Allow it once.
- Play Protect may warn that the app is from an unknown developer. That is expected for apps outside the Play Store. [SECURITY.md](SECURITY.md) explains how to check that an APK is the official one.
- To update, install the newer APK over the current one; your data stays on the phone. Keep the same variant (`arm64-v8a` or `universal`) you installed first: Android rejects switching from `arm64-v8a` to `universal`.

## Build it yourself

You can read all the code and install your own build on your devices, without any key or account. You need Flutter 3.50 (see `.fvmrc`), the Android SDK with API 37 and Java 17 or later.

```sh
git clone https://github.com/Saisho137/saisho_kakeibo.git
cd saisho_kakeibo
flutter build apk --release --split-per-abi --dart-define-from-file=env/prod.json
```

The APKs are left in `build/app/outputs/flutter-apk/`; `app-arm64-v8a-release.apk` is the one for almost every phone. They are signed with your computer's debug key, so Android won't install them over the official app, or the other way around: export a backup, uninstall one, install the other and import the backup.

## Development

```sh
make setup   # dependencies + git hooks
make run     # run on a device or emulator
make check   # format, lint, tests with coverage and build (same as CI)
```

`make help` lists every command. The app was bootstrapped from [Archetype_Flutter](https://github.com/Saisho137/Archetype_Flutter#readme), whose README documents the architecture and conventions.

| Concern | Choice |
|---|---|
| Base | Flutter 3.50, `material_ui`, Clean Architecture by feature |
| State, navigation, injection | `flutter_bloc` + `freezed`, `go_router`, `get_it` |
| Data | `drift` (SQLite) with versioned and tested migrations |
| Charts | Custom `CustomPainter` donut + `fl_chart` |
| Reminders | `flutter_local_notifications` + `timezone` |
| Backup | `archive` + `flutter_file_dialog` (Android's file picker) |
| Quality | `very_good_analysis`, more than 1,000 tests, 80% minimum coverage enforced in CI |

Dependencies are pinned to exact versions in `pubspec.yaml` (no `^`) and GitHub Actions to commit SHAs, so nothing changes without review; Dependabot proposes updates (weekly for packages, monthly for actions).

Ideas, bugs and code: see [CONTRIBUTING.md](CONTRIBUTING.md).

### Releases

1. A pull request raises `version` in `pubspec.yaml` (the name and the build number) and adds its section to [CHANGELOG.md](CHANGELOG.md).
2. Once merged into `main`, [release.yml](.github/workflows/release.yml) builds and signs the APKs, checks their signature and that they have no internet permission, attests where they were built and leaves a draft release.
3. The draft's APK is tried on a phone and published by hand, which creates the tag. Until then, every push to `main` replaces the draft.

## Credits

The quick entry and the donut on the Home are inspired by [Monefy](https://monefy.com/). The four pillars come from *kakeibo*, the household ledger created by Hani Motoko in Japan in 1904. Kakeibo is an independent project, not affiliated with Monefy.

## License

[PolyForm Strict 1.0.0](LICENSE.md), with additional permissions. In short, and without replacing the license:

- ✅ Use the app for free to manage your own money, including what you earn from your job or business.
- ✅ Read and audit all the code, build it and change it for yourself, on your own devices.
- ✅ Fork it on GitHub to propose a change.
- ❌ Distribute the app or a version of it, in any store, site or form, whether paid or free. To share Kakeibo, share the link to this repository.

Only the author may distribute or sell it. This makes Kakeibo *source-available*, not open source.

The fonts (Manrope and Courgette, under the SIL Open Font License) and the packages keep their own licenses: see them in the app, in **Settings** → **Licenses**.
