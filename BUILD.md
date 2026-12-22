# TKHTKH salon app — how to rebuild

Flutter 3.50.4, Dart 3.14.4. The SDK is not kept in /workspace (1 GB budget), so a fresh sandbox needs it again:

    cd /tmp
    curl -sL -o flutter.tar.xz https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.4-stable.tar.xz
    tar xf flutter.tar.xz          # ~2.5 GB in /tmp, takes about two minutes
    export PATH=/tmp/flutter/bin:$PATH

Then, from this directory:

    flutter pub get
    flutter analyze
    flutter build web --release     # about 50-90 seconds

Screenshot check (start the server and shoot in the same bash call; background servers die when the call ends):

    (python3 -m http.server 8080 --directory build/web &) ; sleep 2
    google-chrome --headless=new --no-sandbox --disable-gpu --use-gl=swiftshader \
      --window-size=390,900 --virtual-time-budget=30000 \
      --screenshot=/downloads/shot.png "http://localhost:8080/?tab=0"

## Logging in

The app opens on a PIN lock screen. Demo PINs: cashier 1111, owner 3333, barbers 1001-1005.
The owner changes them in Settings. There is no demo auto-login in the shipped code.

## Files

- `lib/models.dart` — Barber (percentage rules, daily target, product %), Service, Customer, Invoice, Line/LinePart, Booking, Advance, Settlement, Expense, StockItem, StockMove, Equipment, MessageLog, Role.
- `lib/store.dart` — persistence (SharedPreferences key `tkhtkh_store_v3`), sessions and roles, `addInvoice` (commission snapshotted at sale), day sheet, weekly settlement, advances, payouts, month report, stock, messages.
- `lib/ui.dart` — lock screen, shell/nav, cashier, day sheet + weekly settlement, bookings, barber home, barber percentages, customer card, settings.
- `lib/accounts.dart` — owner accounts dashboard (month / expenses / stock / equipment) and the cashier stock screen.
- `lib/messages.dart` — birthday and occasion messages, WhatsApp hand-off.
- `lib/receipt.dart` — 80 mm receipt PDF (Amiri font in `assets/fonts/`), printed through the system print dialog.
- `assets/logo.png` — the salon's logo from their Instagram page (450x450 source, upscaled 2x here; `assets/logo_1800.png` is the 4x master used for the app icons).

## Tests

    flutter test test/receipt_test.dart    # builds the receipt PDF to /tmp/receipt.pdf

## Not built here

Android: the project has the android/ folder and the launcher icons are generated, but no SDK is installed in this environment, so no APK has been built. iOS needs a Mac.

## الخدمات والتسعيرة (آخر إضافة)

- شاشة المالك «الخدمات والتسعيرة» (تبويب الخدمات): إضافة/تعديل/حذف خدمة، كل خدمة اسمها وسعرها ومدتها بالدقايق. القائمة دي هي المصدر الوحيد للأسعار.
- الحلاق: زرار «سجّل خدمة» في شاشته، بيختار الزبون والخدمات من نفس القائمة، فبتتكوّن تذكرة بتروح للكاشير.
- الكاشير: قسم «واصل من الحلاق» في أول شاشة الكاشير، بيفتح التذكرة في الفاتورة (البنود والحلاق جاهزين) ويحصّل. التذكرة بتتقفل لما الفاتورة تتحفظ.
- البيانات كلها محلية على الجهاز (shared_preferences) — مفيش سيرفر ولا مزامنة بين الأجهزة في النسخة دي.
- `test/flow_test.dart` بيغطي: وصول التذكرة، تغيير السعر/المدة، حذف خدمة من التذاكر، إضافة خدمة.

### لقطات الشاشة (اختياري)
`flutter build web --release --dart-define=SHOTS=true` بيسمح بـ `?pin=1111&tab=0` و`?screen=picker` لالتقاط الشاشات. من غير الـ define ده، الكود ده مش موجود في البيلد.

## النسخة المتصلة (Firebase)

الكود جاهز، وناقصه بس مشروع Firebase تحت حساب صالون تخ تخ.

- `lib/cloud.dart`: Firebase Auth + Firestore، كاش محلي (offline)، وكتابة الفروق بس.
- `lib/firebase_options.dart`: إعدادات المشروع بتتكتب هنا. طول ما هي `null` البرنامج بيشتغل محلي زي الأول، فمفيش تعطيل لأي جهاز.
- الدخول: كل موظف بكود + رقم سري (الحساب الحقيقي في Firebase Auth، والدور في `staff/{uid}`).
- `firestore.rules`: قواعد الوصول. الحلاق يقرا فواتيره هو بس (عن طريق `barberIds`)، مفيش تقارير ولا أسعار ولا حسابات. الكاشير ممنوع من الحسابات والتقارير.
- تذاكر الحلاق: التحصيل بترانزاكشن (`claimTicket`)، فالتذكرة ما بتتحصّلش مرتين من جهازين.
- شاشة «حسابات الفريق» في إعدادات المالك: إنشاء حسابات الموظفين وتحديد الدور.

خطوات التفعيل لما المشروع يتعمل:
1. حط إعدادات الويب في `lib/firebase_options.dart`.
2. شغّل قواعد `firestore.rules` على Firestore.
3. فعّل Email/Password في Authentication.
4. أول دخول بيعمل حساب المالك، وبعده حسابات الفريق من الإعدادات.
