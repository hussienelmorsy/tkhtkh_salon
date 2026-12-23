# TKHTKH — salon management app (Flutter)

Arabic-first (RTL) salon app built for a real barbershop, صالون تخ تخ in المنزلة, Egypt. It runs the shop day: the cashier writes invoices, every barber's commission is calculated per service as the sale happens, and the owner gets the day sheet, the weekly settlement and the month accounts.

## Live demo

**https://hussienelmorsy.github.io/tkhtkh_salon/**

**Customer app (phase 2):** https://hussienelmorsy.github.io/tkhtkh_salon/customer/ — the salon
customer's side (stamp card, visits, booking a chair), a separate Flutter app in [customer/](customer/README.md),
on test data for now.

The demo build opens on the PIN lock screen. To skip it, use a demo role link:

| Role | Link | PIN |
| --- | --- | --- |
| Cashier | `.../tkhtkh_salon/?pin=1111&tab=0` | 1111 |
| Owner | `.../tkhtkh_salon/?pin=3333&tab=0` | 3333 |

The barber codes (1001–1005) open a barber's own day. The demo build seeds sample barbers, services, customers, today's invoices and an advance in the browser, so every demo screen has something to show; that seeding exists only in the demo build (the `SHOTS` dart-define), never in the Android or cloud build, and it writes nothing to Firebase.

The demo runs entirely in the browser: its data lives in that browser's local storage, nothing is written to a server, and a reload starts from the shop's sample data.

<p>
<img src="docs/screenshots/01-login.png" width="240" alt="PIN lock screen">
<img src="docs/screenshots/02-cashier.png" width="240" alt="Cashier invoice screen">
<img src="docs/screenshots/03-owner.png" width="240" alt="Owner screen">
</p>

## What it does

**Cashier**
- New invoice: customer, barber, services from the shop's own price list, products, discount, payment method.
- Tickets sent by barbers from their phones arrive in a "واصل من الحلاق" section; the cashier opens the ticket, collects and closes it.
- Day sheet: every invoice of the day, totals by payment method, and the cash taken.

**Barbers**
- Each barber has a PIN and a home screen with their own day: services sold, their cut, their target, and their ticket list.
- "سجّل خدمة" builds a ticket (customer + services) that goes straight to the cashier.
- Commission rules are per barber: percentage per service, a daily target, and a product percentage.

**Owner**
- Accounts dashboard: month revenue, expenses, stock value, equipment.
- Services & pricing screen — the single source of truth for prices; barbers and the cashier both read it.
- Weekly settlement per barber (commission minus advances and payouts), advances, payouts, month report.
- Stock (items, movements), equipment, expenses, customers, bookings.
- Team accounts (roles), settings, backup / restore, Excel export.
- Birthday and occasion messages with a WhatsApp hand-off.
- 80 mm receipt PDF (Amiri font bundled) through the system print dialog.

## Stack

- Flutter 3.50 / Dart 3.14, Material 3, dark theme, RTL.
- Local-first: everything is stored on the device with `shared_preferences` (key `tkhtkh_store_v3`), no server needed.
- Optional cloud: Firebase Auth + Cloud Firestore (`lib/cloud.dart`) with an offline cache; while `lib/firebase_options.dart` holds no project config the app runs fully local. Rules in `firestore.rules`.
- `pdf` + `printing` for receipts, `share_plus`, `archive` for backup, a small XLSX writer in `lib/xlsx.dart`.

## Run it

```bash
flutter pub get
flutter run                 # Android device or emulator
flutter run -d chrome       # web build, for a quick look
```

Demo PINs: cashier `1111`, owner `3333`, barbers `1001`–`1005`. The owner changes them in Settings.

Rebuilding, the file map and the Firebase activation steps are in [BUILD.md](BUILD.md).

## Tests

```bash
flutter test
```

`test/flow_test.dart` covers the service ticket flow (ticket reaching the cashier, price/duration edits, deleting a service from open tickets), `test/receipt_test.dart` builds the receipt PDF, `test/backup_test.dart` covers backup/restore.

## Layout

```
lib/main.dart        app entry, theme, boot (cloud then local)
lib/models.dart      Barber, Service, Customer, Invoice, Booking, Advance, Settlement, Expense, StockItem, ...
lib/store.dart       persistence, sessions and roles, invoices, day sheet, settlement, reports, stock
lib/ui.dart          lock screen, shell, cashier, day sheet, bookings, barber screens, customer card, settings
lib/accounts.dart    owner accounts dashboard, cashier stock screen
lib/services.dart    services & pricing screen
lib/messages.dart    birthday / occasion messages, WhatsApp hand-off
lib/receipt.dart     80 mm receipt PDF
lib/cloud.dart       Firebase Auth + Firestore sync
lib/team.dart        staff accounts and roles
lib/backup.dart      backup / restore archive
lib/xlsx.dart        minimal XLSX writer for the exports
```

## Status

Working app for one shop, built to be handed to the owner. The Android build is not published yet; the Firebase project is connected but the app works offline-first. No online payment — money is handled in the shop.
