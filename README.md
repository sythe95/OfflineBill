<div align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="88" height="88" alt="OfflineBill app icon">
  <h1>OfflineBill</h1>
  <p><strong>Offline GST invoicing for Android</strong></p>
  <p>Make professional invoices, record payments, and see what each customer owes.</p>
  <p>
    <a href="#invoice-preview">Invoice preview</a> ·
    <a href="#features">Features</a> ·
    <a href="#run-from-source">Run from source</a> ·
    <a href="#license">GPLv3</a>
  </p>
</div>

OfflineBill is built for small businesses and freelancers in India. The app stores customer and billing records on the device and works without an account or an internet connection.

## Invoice preview

Four A4 layouts with customer details, GST breakdowns, Indian number formatting, and amounts in words. A drawn business signature appears when one is set.

<img src="docs/images/invoice-layouts.png" width="760" alt="Sample invoices in Business Invoice, Service Invoice, Violet Tax Register, and Trade Invoice layouts">

*Illustrative invoices with sample data.*

## Features

| Workflow | What you can do |
| --- | --- |
| **Invoices** | Draft, issue, print, and share A4 PDFs. Choose GST-inclusive or GST-exclusive pricing and set rates and HSN/SAC by item. |
| **Payments** | Record cash, bank transfer, UPI, and other receipts. Track partial payments, balances due, and overdue invoices. |
| **Customer statements** | Review invoices, receipts, cancellations, and payment reversals. Filter by date, transaction type, payment method, or reference. |
| **Customer and item catalogues** | Save reusable contact, billing, and item details for the next invoice. |
| **Backup and restore** | Share a passphrase-protected `.obak` file and restore it locally. Backup reminders are weekly by default and can be set to monthly or turned off. |

When Android Back would close the app, press it twice within two seconds to exit.

## Run from source

Use Flutter, JDK 17, and the Android SDK. See the [development setup guide](docs/DEVELOPMENT_SETUP.md) for toolchain versions and signing.

```sh
flutter pub get
flutter run
```

To verify the source and build a release-mode APK:

```sh
flutter analyze
flutter test
flutter build apk --release
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. The build uses Android debug signing unless a release keystore is configured.

## Project docs

- [Architecture](docs/planning/ARCHITECTURE.md)
- [Invoice calculation rules](docs/planning/INVOICE_ENGINE.md)
- [Database schema](docs/planning/DATABASE_SCHEMA.md)

The app is built with Flutter, Dart, Riverpod, GoRouter, and Drift over SQLite. Currency calculations use integer paise.

## License

OfflineBill is licensed under the [GNU General Public License v3.0 only](LICENSE) (`GPL-3.0-only`). Bundled fonts and other third-party components retain their respective licenses.
