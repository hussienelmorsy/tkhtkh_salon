import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

const _key = 'tkhtkh_customer_v1';

/// بيانات تجريبية بالكامل: مفيش أي اتصال بقاعدة بيانات المحل ولا بحساب جوجل حقيقي.
/// كل حاجة بتتخزن على الجهاز، والحجز بيعدّل القائمة المحلية بس.
class AppStore extends ChangeNotifier {
  bool loaded = false;
  bool signedIn = false;
  late Customer me;

  List<Service> services = [];
  List<Barber> barbers = [];
  List<Visit> visits = [];
  List<Booking> bookings = [];
  List<Offer> offers = [];

  // مواعيد المحل: افتراض للنسخة التجريبية، بيتظبط من إعدادات المالك في النسخة الحقيقية.
  static const int openHour = 12;
  static const int closeHour = 23;
  static const int slotStep = 30;

  Future<void> load() async {
    _seed();
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        signedIn = j['signedIn'] as bool? ?? false;
        if (j['me'] != null) me = Customer.fromJson(j['me'] as Map<String, dynamic>);
        if (j['bookings'] != null) {
          final saved = (j['bookings'] as List)
              .map((e) => Booking.fromJson(e as Map<String, dynamic>))
              .toList();
          // الحجوزات المحفوظة بتغلب التجريبية اللي بنفس المعرف.
          final ids = saved.map((b) => b.id).toSet();
          bookings = [...saved, ...bookings.where((b) => !ids.contains(b.id))];
        }
      } catch (_) {
        // بيانات قديمة بايظة: بنكمل على التجريبية بدل ما البرنامج يقف.
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key, jsonEncode({
      'signedIn': signedIn,
      'me': me.toJson(),
      'bookings': bookings.map((b) => b.toJson()).toList(),
    }));
  }

  void signInDemo() {
    signedIn = true;
    _save();
    notifyListeners();
  }

  void signOut() {
    signedIn = false;
    _save();
    notifyListeners();
  }

  Barber barberById(String id) => barbers.firstWhere((b) => b.id == id, orElse: () => barbers.first);
  Service serviceById(String id) => services.firstWhere((s) => s.id == id, orElse: () => services.first);

  int get stamps => me.stamps;
  int get stampsToNext => me.stamps >= 10 ? 10 : 10 - me.stamps;
  bool get rewardReady => me.stamps >= 9;

  int get visitCount => visits.length;
  int get totalSpent => visits.fold(0, (s, v) => s + v.paid);
  DateTime? get lastVisit => visits.isEmpty ? null : visits.first.at;

  List<Booking> get myBookings => bookings.where((b) => b.customerId == me.id).toList();

  Booking? get nextBooking {
    final now = DateTime.now();
    final up = myBookings.where((b) => b.status == 'upcoming' && b.start.isAfter(now)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return up.isEmpty ? null : up.first;
  }

  List<Booking> get upcoming => myBookings.where((b) => b.status == 'upcoming').toList()
    ..sort((a, b) => a.start.compareTo(b.start));

  List<Booking> get pastBookings {
    final now = DateTime.now();
    return myBookings.where((b) => b.status != 'upcoming' || b.start.isBefore(now)).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
  }

  /// الأوقات الفاضية لحلاق معيّن في يوم معيّن، بعد مدة الخدمة.
  List<DateTime> slotsFor({required String barberId, required DateTime day, required int minutes}) {
    final out = <DateTime>[];
    final now = DateTime.now();
    final dayStart = DateTime(day.year, day.month, day.day);
    var t = dayStart.add(const Duration(hours: openHour));
    final close = dayStart.add(Duration(hours: closeHour));
    while (!t.add(Duration(minutes: minutes)).isAfter(close)) {
      final end = t.add(Duration(minutes: minutes));
      final taken = bookings.any((b) {
        if (b.barberId != barberId) return false;
        if (b.status == 'cancelled') return false;
        return b.start.isBefore(end) && b.end.isAfter(t);
      });
      final tooSoon = t.isBefore(now.add(const Duration(minutes: 45)));
      if (!taken && !tooSoon) out.add(t);
      t = t.add(const Duration(minutes: slotStep));
    }
    return out;
  }

  Future<Booking> book({required Barber barber, required Service service, required DateTime start}) async {
    final b = Booking(
      id: 'bk-${DateTime.now().microsecondsSinceEpoch}',
      customerId: me.id,
      barberId: barber.id,
      barberName: barber.name,
      serviceId: service.id,
      serviceName: service.name,
      start: start,
      minutes: service.minutes,
      price: service.price,
    );
    bookings.add(b);
    await _save();
    notifyListeners();
    return b;
  }

  Future<void> cancelBooking(String id) async {
    for (final b in bookings) {
      if (b.id == id) b.status = 'cancelled';
    }
    await _save();
    notifyListeners();
  }

  static DateTime _at(int daysAgo, int hour, int minute) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day - daysAgo, hour, minute);
  }

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    services = const [
      Service(id: 's1', name: 'حلاقة شعر', price: 80, minutes: 30),
      Service(id: 's2', name: 'حلاقة + دقن', price: 120, minutes: 45),
      Service(id: 's3', name: 'تحديد دقن', price: 50, minutes: 20),
      Service(id: 's4', name: 'حلاقة أطفال', price: 60, minutes: 25),
      Service(id: 's5', name: 'ماسك وعلاج للشعر', price: 70, minutes: 20),
      Service(id: 's6', name: 'تظبيط خط (Line up)', price: 40, minutes: 15),
    ];

    barbers = const [
      Barber(id: 'b1', name: 'أحمد سيد', specialty: 'فيد وسكين — دقيق في التدرج', rating: 4.9, chair: 1),
      Barber(id: 'b2', name: 'محمود عبد الله', specialty: 'قصات كلاسيك وموس', rating: 4.7, chair: 2),
      Barber(id: 'b3', name: 'كريم فتحي', specialty: 'تحديد دقن و Line up', rating: 4.8, chair: 3),
      Barber(id: 'b4', name: 'يوسف حسن', specialty: 'شعر أطفال وتعامل هادي', rating: 4.6, chair: 4),
    ];

    me = Customer(
      id: 'c1',
      name: 'حسين محمود',
      phone: '0127 963 6883',
      stamps: 9,
      birthMonth: 9,
      birthDay: 1,
      barberId: 'b1',
      cutNote: 'قصيرة من الجنب، 2 من فوق',
      since: 'من مارس 2024',
    );

    visits = [
      Visit(id: 'v1', at: _at(14, 19, 30),
          barberName: 'أحمد سيد', services: ['حلاقة شعر', 'تحديد دقن'], paid: 130),
      Visit(id: 'v2', at: _at(31, 20, 0),
          barberName: 'أحمد سيد', services: ['حلاقة + دقن'], paid: 120),
      Visit(id: 'v3', at: _at(52, 18, 30),
          barberName: 'كريم فتحي', services: ['حلاقة شعر'], paid: 80),
      Visit(id: 'v4', at: _at(74, 21, 0),
          barberName: 'أحمد سيد', services: ['حلاقة شعر', 'ماسك وعلاج للشعر'], paid: 150),
      Visit(id: 'v5', at: _at(96, 19, 0),
          barberName: 'أحمد سيد', services: ['حلاقة + دقن'], paid: 120),
      Visit(id: 'v6', at: _at(121, 17, 30),
          barberName: 'محمود عبد الله', services: ['حلاقة شعر'], paid: 80),
    ];

    bookings = [
      // ميعادي الجاي
      Booking(
        id: 'bk-next', customerId: 'c1', barberId: 'b1', barberName: 'أحمد سيد',
        serviceId: 's2', serviceName: 'حلاقة + دقن',
        start: today.add(const Duration(days: 1, hours: 19)), minutes: 45, price: 120,
      ),
      // حجوزات زباين تانية، عشان الأوقات المشغولة تبان في الحجز
      Booking(id: 'seed-1', customerId: 'c2', barberId: 'b1', barberName: 'أحمد سيد',
        serviceId: 's1', serviceName: 'حلاقة شعر',
        start: today.add(const Duration(hours: 17)), minutes: 30, price: 80),
      Booking(id: 'seed-2', customerId: 'c3', barberId: 'b1', barberName: 'أحمد سيد',
        serviceId: 's1', serviceName: 'حلاقة شعر',
        start: today.add(const Duration(hours: 17, minutes: 30)), minutes: 30, price: 80),
      Booking(id: 'seed-3', customerId: 'c4', barberId: 'b1', barberName: 'أحمد سيد',
        serviceId: 's3', serviceName: 'تحديد دقن',
        start: today.add(const Duration(hours: 20)), minutes: 20, price: 50),
      Booking(id: 'seed-4', customerId: 'c5', barberId: 'b2', barberName: 'محمود عبد الله',
        serviceId: 's1', serviceName: 'حلاقة شعر',
        start: today.add(const Duration(days: 1, hours: 18)), minutes: 30, price: 80),
      Booking(id: 'seed-5', customerId: 'c6', barberId: 'b3', barberName: 'كريم فتحي',
        serviceId: 's3', serviceName: 'تحديد دقن',
        start: today.add(const Duration(days: 1, hours: 16)), minutes: 20, price: 50),
    ];

    offers = const [
      Offer(id: 'o1', title: 'الزيارة العاشرة علينا', body: 'كل 10 أختام على كارتك = حلاقة شعر ببلاش، من غير أي شروط.', badge: 'الأختام'),
      Offer(id: 'o2', title: 'الخميس والجمعة نص ساعة زيادة', body: 'بنفتح بدري من 12 الضهر، فاحجز قبل ما الزحمة تبدأ.', badge: 'المواعيد'),
      Offer(id: 'o3', title: 'عيد ميلادك معانا', body: 'في شهر ميلادك، خصم 20% على أي خدمة مع حلاقك المفضل.', badge: 'المناسبات'),
    ];
  }
}
