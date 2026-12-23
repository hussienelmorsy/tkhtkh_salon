import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tkhtkh_customer/main.dart';
import 'package:tkhtkh_customer/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('البيانات التجريبية بتحمّل والكارت والأوقات مظبوطة', () async {
    final store = AppStore();
    await store.load();
    expect(store.loaded, isTrue);
    expect(store.services, isNotEmpty);
    expect(store.barbers, isNotEmpty);
    expect(store.stamps, 9);
    expect(store.stampsToNext, 1);
    expect(store.visitCount, 6);
    expect(store.totalSpent, 680);
    expect(store.nextBooking, isNotNull);
  });

  test('الحجز بيضيف ميعاد وبيلغي الأوقات المتعارضة', () async {
    final store = AppStore();
    await store.load();
    final barber = store.barbers.first;
    final service = store.services.first;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final day = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);

    final slots = store.slotsFor(barberId: barber.id, day: day, minutes: service.minutes);
    expect(slots, isNotEmpty);
    final pick = slots.first;
    final before = store.slotsFor(barberId: barber.id, day: day, minutes: service.minutes).length;

    final b = await store.book(barber: barber, service: service, start: pick);
    expect(b.status, 'upcoming');
    expect(store.myBookings.any((x) => x.id == b.id), isTrue);

    final after = store.slotsFor(barberId: barber.id, day: day, minutes: service.minutes);
    expect(after.length, lessThan(before));
    expect(after.contains(pick), isFalse);

    await store.cancelBooking(b.id);
    expect(store.myBookings.firstWhere((x) => x.id == b.id).status, 'cancelled');
    expect(store.slotsFor(barberId: barber.id, day: day, minutes: service.minutes).contains(pick), isTrue);
  });

  testWidgets('زرار جوجل بيدخل على الرئيسية', (tester) async {
    await tester.pumpWidget(const CustomerApp());
    await tester.pumpAndSettle();
    expect(find.text('ادخل بحساب جوجل'), findsOneWidget);
    await tester.tap(find.text('ادخل بحساب جوجل'));
    await tester.pumpAndSettle();
    expect(find.text('احجز كرسي'), findsWidgets);
  });

  testWidgets('كارت الحلاق بيفتح من الرئيسية وفيه زرار حجز', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const CustomerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('ادخل بحساب جوجل'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tile-barber')));
    await tester.pumpAndSettle();
    expect(find.textContaining('احجز مع'), findsOneWidget);
  });

  testWidgets('فلو الحجز كامل: خدمة ثم حلاق ثم وقت ثم تأكيد', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const CustomerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('ادخل بحساب جوجل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احجز كرسي'));
    await tester.pumpAndSettle();

    expect(find.text('اختار خدمة الأول عشان تكمل.'), findsOneWidget);
    await tester.tap(find.text('حلاقة شعر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('كريم فتحي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    final slot = find.byWidgetPredicate((w) =>
        w is Text && w.data != null && RegExp(r'^\d{1,2}:\d{2} [صم]$').hasMatch(w.data!));
    expect(slot, findsWidgets);
    await tester.tap(slot.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('أكّد الحجز'));
    await tester.pumpAndSettle();

    expect(find.textContaining('اتحجز'), findsOneWidget);
    expect(find.textContaining('TK-'), findsOneWidget);
  });
}
