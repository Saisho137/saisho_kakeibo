# Privacy

Last updated: December 25, 2026.

**Kakeibo collects nothing.** Everything you record stays on your phone: there is no account, no server, no ads, no analytics and no crash reports.

You don't have to take our word for it. The published app does not have Android's internet permission, so it has no way to send your data anywhere; you can check it in the app's permissions or in [the code](android/app/src/release/AndroidManifest.xml).

## When your data leaves the app

Only in these cases:

- **You export a backup or a CSV file.** It goes where you choose in Android's file picker. The file is not encrypted: anyone who opens it can read your finances. If you save it in a cloud service, that service's privacy policy applies.
- **Android's own backup.** If you have it on, Android may keep a copy of the app's data in your Google Account. Google runs it, not Kakeibo, and you can turn it off in your phone's settings.

## Permissions

- **Notifications:** for the reminders you turn on. Android asks you first, and the app works without it.
- **Run at startup:** to schedule those reminders again after the phone restarts.
- **Vibration:** for the notifications.

## Delete your data

Uninstall the app or clear its data in Android's settings. Files you exported and Android's backup are deleted where they are kept.

## Questions

Open an [issue](https://github.com/Saisho137/saisho_kakeibo/issues), without including personal or financial data: issues are public.
