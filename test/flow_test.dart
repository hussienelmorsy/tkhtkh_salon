import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tkhtkh/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('تذكرة الحلاق توصل للكاشير وتتحصّل مرة واحدة', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppStore();
    await s.load();
    s.login('1111');

    expect(s.openTickets, isEmpty);
    final t = await s.addTicket(customerId: 'c1', barberId: 'b2', serviceIds: ['s1', 's2']);
    expect(s.openTickets.length, 1);
    expect(s.ticketTotal(t), 150);
    expect(s.ticketMinutes(t), 45);
    expect(s.ticketServices(t), 'قص شعر + حلاقة دقن');

    final inv = await s.addInvoice(
      customerId: 'c1',
      items: [
        {'service': s.serviceById('s1'), 'parts': [{'id': 'b2', 'share': 1.0}]},
        {'service': s.serviceById('s2'), 'parts': [{'id': 'b2', 'share': 1.0}]},
      ],
      tip: 0, tipBarberId: null, payment: 'كاش', at: DateTime.now(),
    );
    expect(inv.total, 150);
    await s.dropTicket(t.id);
    expect(s.openTickets, isEmpty);
  });

  test('المالك يغيّر السعر والمدة فيمشي على التذكرة المفتوحة', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppStore();
    await s.load();
    s.login('3333');
    final t = await s.addTicket(customerId: 'c1', barberId: 'b1', serviceIds: ['s1']);
    await s.updateService('s1', price: 120, minutes: 35);
    expect(s.ticketTotal(t), 120);
    expect(s.ticketMinutes(t), 35);
  });

  test('حذف خدمة بيشيلها من تذاكر الكاشير', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppStore();
    await s.load();
    s.login('3333');
    await s.addTicket(customerId: 'c1', barberId: 'b1', serviceIds: ['s1', 's2']);
    await s.deleteService('s1');
    expect(s.openTickets.length, 1);
    expect(s.openTickets.first.serviceIds, ['s2']);
    await s.deleteService('s2');
    expect(s.openTickets, isEmpty);
  });

  test('إضافة خدمة جديدة من المالك بتظهر في القائمة', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppStore();
    await s.load();
    s.login('3333');
    final before = s.services.length;
    final sv = await s.addService('ماسك', 70, 20);
    expect(s.services.length, before + 1);
    expect(s.serviceById(sv.id)!.price, 70);
    expect(s.serviceById(sv.id)!.minutes, 20);
  });
}
