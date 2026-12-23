# TKHTKH — customer app (نسخة الزبون)

The customer side of صالون تخ تخ: sign in, see your stamp card and past visits, and book a chair
from home. A separate Flutter app from the staff app in the repo root; same brand tokens, same
Arabic RTL layout.

**Live demo:** https://hussienelmorsy.github.io/tkhtkh_salon/customer/

The demo opens on the sign-in screen. Tap **ادخل بحساب جوجل** to enter a ready-made demo account.
That is the whole sign-in: it is a test account on test data, there is no real Google account and
nothing is read from or written to the shop's Firebase.

<p>
<img src="../docs/screenshots/customer/01-home.png" width="200" alt="الرئيسية">
<img src="../docs/screenshots/customer/02-loyalty.png" width="200" alt="كارت الأختام">
<img src="../docs/screenshots/customer/03-book.png" width="200" alt="حجز كرسي">
<img src="../docs/screenshots/customer/04-booked.png" width="200" alt="تأكيد الحجز">
</p>

## What it does

- **Sign in** — the salon logo and a Google button (demo account for now).
- **Home** — the next appointment with a cancel action, the stamp card, visits / total spent / last
  visit, quick actions, and the customer's usual barber with the cut note the shop keeps for him.
- **Stamp card** — ten stamps, the tenth slot is the free haircut, stamp history, and the card terms.
- **Booking in three steps** — service, barber, then day and free time. Busy slots come out of the
  grid from the shop's own bookings; cancelling frees the slot again.
- **Confirmation**, **مواعيدي** (upcoming with cancel, past), **زياراتي**, **العروض**, **حسابي**.

## Stack and data

- Flutter 3.50 / Dart 3.14, Material 3, RTL, dark brand theme (`lib/theme.dart`: `#0B0B0C` ground,
  `#C9A227` gold, the barber-pole stripe).
- Test data and state live on the device through `shared_preferences` (`lib/store.dart`). The seed
  covers services, four barbers, one customer with 9 stamps and six past visits, one upcoming
  booking, and other customers' bookings so the free-slot grid looks real.
- `lib/models.dart` mirrors the staff app's Firestore documents (customers, barbers, services,
  bookings, invoices) so phase 3 is a data layer, not a rewrite.

## Run it

```bash
flutter pub get
flutter run -d chrome        # quick look in the browser
flutter test                 # store logic: seed, stamp math, slot booking and cancel
```

Screenshots use a `SHOTS` build that exposes `?screen=home|loyalty|book|booked|bookings|visits|profile|offers`
and `?screen=book&step=1..3`. That code does not exist without the dart-define.

## Deploy the demo

The demo sits next to the staff demo on the same GitHub Pages site, under `/customer/`, so the build
needs the base href:

```bash
flutter build web --release --dart-define=SHOTS=true --base-href /tkhtkh_salon/customer/
# then commit build/web to the gh-pages branch as customer/
```

## Not done yet (phase 3)

Deliberately left out until the shop's staff build has actually run in the shop:

- **Real sign-in and live data.** Google sign-in through Firebase Auth and the same Firestore project
  (`tkhtkh`), with rules that keep each customer to their own record and bookings. The draft rules
  are in `firestore.customer.rules` and are **not deployed**.
- **Points.** The shop's promo advertises loyalty points; the staff app tracks stamps only. A points
  rule (points per pound, how they are redeemed) is the owner's call, so the app shows stamps.
- **Opening hours.** The slot grid assumes 12:00–23:00, every 30 minutes. The owner has to confirm
  the real hours, especially Friday.
- **No-shows.** Cancelling is free and there is no penalty; the staff app already counts no-shows per
  customer if the shop wants a limit.
- **Reminders.** The profile shows reminder settings as "قريبًا"; push needs a backend function.
