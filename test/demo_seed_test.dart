import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tkhtkh/store.dart';

// seedDemoData بيتنادى من بيلد العرض بس، ولازم ما يلمسش أي بيانات موجودة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('بيانات العرض بتتملى على جهاز فاضي مربوط بالسحابة', () async {
    SharedPreferences.setMockInitialValues({});
    AppStore.cloudFirst = true; // أول تشغيل على جهاز مربوط بالسحابة: مفيش بذرة
    addTearDown(() => AppStore.cloudFirst = false);
    final s = AppStore();
    await s.load();
    expect(s.barbers, isEmpty);

    await s.seedDemoData();
    expect(s.barbers, isNotEmpty);
    expect(s.services, isNotEmpty);
    expect(s.invoices, isNotEmpty);
    s.login('1001');
    expect(s.me, isNotNull);
    expect(s.me!.id, 'b1');
    // شغل النهاردة لازم يبان في كشف يوم الحلاق
    final day = s.daySheet(s.me!, DateTime.now());
    expect(day['visits'] as int, greaterThan(0));
    expect(day['revenue'] as int, greaterThan(0));
  });

  test('بيانات العرض مش بتلمس بيانات موجودة', () async {
    SharedPreferences.setMockInitialValues({});
    AppStore.cloudFirst = false; // جهاز عادي فيه بذرته
    final s = AppStore();
    await s.load();
    final before = s.barbers.length;
    final names = s.barbers.map((b) => b.name).toList();
    await s.seedDemoData();
    expect(s.barbers.length, before);
    expect(s.barbers.map((b) => b.name).toList(), names);
  });
}
