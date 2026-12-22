import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tkhtkh/store.dart';
import 'package:tkhtkh/ui.dart';

// الجهاز اللي مفيهوش قائمة حلاقين (أول تشغيل على جهاز مربوط بالسحابة، أو حلاق
// اتشال) كان بيكسر شاشة الحلاق بـ Bad state: No element.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('دخول الحلاق على جهاز مفيهوش حلاقين ميكسرش', () async {
    SharedPreferences.setMockInitialValues({});
    AppStore.cloudFirst = true; // زي أول تشغيل على جهاز مربوط بالسحابة
    addTearDown(() => AppStore.cloudFirst = false);
    final s = AppStore();
    await s.load();
    expect(s.barbers, isEmpty);
    s.login('1001');
    expect(s.role, isNotNull);
    expect(s.me, isNull);
    expect(s.barberOrNull('b1'), isNull);
    expect(s.barberOrNull(null), isNull);
  });

  testWidgets('شاشة الحلاق بتعرض رسالة واضحة بدل ما تقع', (tester) async {
    SharedPreferences.setMockInitialValues({});
    AppStore.cloudFirst = true;
    addTearDown(() => AppStore.cloudFirst = false);
    final s = AppStore();
    await s.load();
    s.login('1001');
    await tester.pumpWidget(MaterialApp(home: BarberHomeScreen(store: s)));
    await tester.pump();
    expect(find.text('الحساب ده مش مربوط بحلاق على الجهاز ده'), findsOneWidget);
    expect(find.text('خروج'), findsOneWidget);
  });

  testWidgets('الحلاق اللي ليه بيانات بيفضل شغال زي الأول', (tester) async {
    SharedPreferences.setMockInitialValues({});
    AppStore.cloudFirst = false;
    final s = AppStore();
    await s.load();
    expect(s.barbers, isNotEmpty);
    s.login('1001');
    expect(s.me, isNotNull);
    await tester.pumpWidget(MaterialApp(home: BarberHomeScreen(store: s)));
    await tester.pump();
    expect(find.text('سجّل خدمة'), findsOneWidget);
    expect(find.text('الحساب ده مش مربوط بحلاق على الجهاز ده'), findsNothing);
  });
}
