import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cloud.dart';
import 'models.dart';

const _key = 'tkhtkh_store_v3';

const paymentMethods = ['كاش', 'فودافون كاش', 'إنستاباي'];

class AppStore extends ChangeNotifier {
  List<Barber> barbers = [];
  List<Service> services = [];
  List<Customer> customers = [];
  List<Invoice> invoices = [];
  List<Booking> bookings = [];
  List<Advance> advances = [];
  List<Settlement> settlements = [];
  List<Expense> expenses = [];
  List<StockItem> stock = [];
  List<StockMove> stockMoves = [];
  List<Equipment> equipment = [];
  List<MessageLog> messages = [];
  List<Ticket> tickets = [];

  // الجلسة: مفيش دور = الشاشة مقفولة
  Role? role;
  String? barberId; // بيتحدد لما الحلاق يدخل برقمه

  // إعدادات المالك
  Map<String, String> pins = {'cashier': '1111', 'owner': '3333'};
  Map<String, String> barberPins = {'b1': '1001', 'b2': '1002', 'b3': '1003', 'b4': '1004', 'b5': '1005'};
  int maxDiscountPct = 10;
  int graceMinutes = 10;
  int weekStart = 6; // 6 = السبت
  // خصم الميلاد ثابت بقرار صاحب الصالون: 50% وصلاحيته 3 أيام
  int birthdayDiscountPct = 50;
  int birthdayValidDays = 3;

  int openHour = 14;
  int closeHour = 2;
  int slotMinutes = 30;
  int loyaltyTarget = 10;
  bool commissionAfterDiscount = true;
  bool loaded = false;
  /// أول تشغيل على جهاز مربوط بالسحابة: مفيش بيانات تجريبية محلية.
  static bool cloudFirst = false;

  // ---------- وضع السحابة ----------
  // من غير مشروع Firebase البرنامج بيشتغل محلي (زي الأول).
  Cloud? cloud;
  Map<String, dynamic>? meStaff;
  final Map<String, String> _hash = {};
  final List<StreamSubscription> _subs = [];
  bool get isCloud => cloud != null;

  bool get locked => role == null;
  bool get canDiscount => role?.canDiscount ?? false;
  bool get canSeeReports => role?.canSeeReports ?? false;
  bool get isOwner => role?.isOwner ?? false;
  bool get isManager => role?.isManager ?? false;
  bool get isWorker => role == Role.worker;
  Barber? get me => barberOrNull(barberId);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null) {
      if (!cloudFirst) _seed();
      await _persist();
    } else {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      barbers = (j['barbers'] as List).map((e) => Barber.fromJson(e as Map<String, dynamic>)).toList();
      services = (j['services'] as List).map((e) => Service.fromJson(e as Map<String, dynamic>)).toList();
      customers = (j['customers'] as List).map((e) => Customer.fromJson(e as Map<String, dynamic>)).toList();
      invoices = (j['invoices'] as List).map((e) => Invoice.fromJson(e as Map<String, dynamic>)).toList();
      bookings = (j['bookings'] as List).map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
      advances = (j['advances'] as List).map((e) => Advance.fromJson(e as Map<String, dynamic>)).toList();
      settlements = (j['settlements'] as List? ?? [])
          .map((e) => Settlement.fromJson(e as Map<String, dynamic>)).toList();
      expenses = (j['expenses'] as List? ?? [])
          .map((e) => Expense.fromJson(e as Map<String, dynamic>)).toList();
      stock = (j['stock'] as List? ?? [])
          .map((e) => StockItem.fromJson(e as Map<String, dynamic>)).toList();
      stockMoves = (j['stockMoves'] as List? ?? [])
          .map((e) => StockMove.fromJson(e as Map<String, dynamic>)).toList();
      equipment = (j['equipment'] as List? ?? [])
          .map((e) => Equipment.fromJson(e as Map<String, dynamic>)).toList();
      messages = (j['messages'] as List? ?? [])
          .map((e) => MessageLog.fromJson(e as Map<String, dynamic>)).toList();
      tickets = (j['tickets'] as List? ?? [])
          .map((e) => Ticket.fromJson(e as Map<String, dynamic>)).toList();
      openHour = j['openHour'] as int? ?? 14;
      closeHour = j['closeHour'] as int? ?? 2;
      commissionAfterDiscount = j['commissionAfterDiscount'] as bool? ?? true;
      slotMinutes = j['slotMinutes'] as int? ?? 30;
      loyaltyTarget = j['loyaltyTarget'] as int? ?? 10;
      maxDiscountPct = j['maxDiscountPct'] as int? ?? 10;
      graceMinutes = j['graceMinutes'] as int? ?? 10;
      weekStart = j['weekStart'] as int? ?? 6;
      birthdayDiscountPct = 50;
      birthdayValidDays = 3;
      final pinsIn = j['pins'] as Map<String, dynamic>?;
      if (pinsIn != null) {
        pins = pinsIn.map((k, v) => MapEntry(k, v as String));
      }
      final bpIn = j['barberPins'] as Map<String, dynamic>?;
      if (bpIn != null) {
        barberPins = bpIn.map((k, v) => MapEntry(k, v as String));
      }
    }
    loaded = true;
    notifyListeners();
  }

  /// بيانات العرض: بتتنادى من بيلد العرض بس (SHOTS) في main.dart. مش بتشتغل
  /// في بيلد الأندرويد ولا في بيلد السحابة، لأن الشرط اللي بيناديها ثابت على
  /// false وقت الترجمة فبيتشال من البيلد خالص. ومش بتكتب غير في تخزين الجهاز،
  /// ومش بتلمس أي بيانات موجودة.
  Future<void> seedDemoData() async {
    if (barbers.isNotEmpty || services.isNotEmpty) return;
    _seed();
    // الفواتير التجريبية بتتحط في شيفت النهاردة، عشان شاشة الحلاق وكشف اليوم
    // يبانوا مليانين مهما كان وقت فتح العرض.
    final now = DateTime.now();
    final slots = [
      DateTime(now.year, now.month, now.day, 14, 20),
      DateTime(now.year, now.month, now.day, 15, 10),
      DateTime(now.year, now.month, now.day, 16, 0),
      DateTime(now.year, now.month, now.day, 16, 40),
    ];
    invoices = [
      for (var i = 0; i < invoices.length; i++)
        Invoice(
          id: invoices[i].id,
          at: i < slots.length ? slots[i] : invoices[i].at,
          customerId: invoices[i].customerId,
          customerName: invoices[i].customerName,
          lines: invoices[i].lines,
          tip: invoices[i].tip,
          tipBarberId: invoices[i].tipBarberId,
          payment: invoices[i].payment,
          isReward: invoices[i].isReward,
          discount: invoices[i].discount,
          discountKind: invoices[i].discountKind,
          discountValue: invoices[i].discountValue,
          discountBy: invoices[i].discountBy,
        ),
    ];
    await _persist();
  }

  void _seed() {
    final start = DateTime(2026, 1, 1);
    barbers = [
      for (var i = 0; i < 5; i++)
        Barber(
          id: 'b${i + 1}',
          name: ['محمد', 'أحمد', 'كريم', 'مصطفى', 'عمرو'][i],
          chair: i + 1,
          rules: [PayRule(pct: 40, from: start)],
        ),
    ];
    services = [
      Service(id: 's1', name: 'قص شعر', price: 100, minutes: 30),
      Service(id: 's2', name: 'حلاقة دقن', price: 50, minutes: 15),
      Service(id: 's3', name: 'قص وحلاقة', price: 150, minutes: 45),
      Service(id: 's4', name: 'تنظيف بشرة', price: 80, minutes: 30),
      Service(id: 's5', name: 'استشوار', price: 60, minutes: 20),
      Service(id: 's6', name: 'صبغة', price: 250, minutes: 60),
    ];
    customers = [
      Customer(id: 'c1', name: 'حسن عبد الله', phone: '01000000001', machine: '2', cutNote: 'قصيرة من الجنب، 2 من فوق', stamps: 8, noShows: 0, birthMonth: 12, birthDay: 24, barberId: 'b1'),
      Customer(id: 'c2', name: 'محمود سيد', phone: '01000000002', machine: '1', cutNote: 'فيدد، 1 على الجنبين', stamps: 3, noShows: 2, birthMonth: 12, birthDay: 28, barberId: 'b2'),
      Customer(id: 'c3', name: 'إبراهيم فتحي', phone: '01000000003', machine: '3', cutNote: 'دقن مظبوطة بالماكينة 1', stamps: 9, noShows: 0, birthMonth: 3, birthDay: 5, barberId: 'b3'),
    ];
    final now = DateTime.now();
    bookings = [
      Booking(id: 'bk-demo-1', customerId: 'c1', customerName: 'حسن عبد الله',
          barberId: 'b1', start: DateTime(now.year, now.month, now.day, 16), serviceName: 'قص شعر'),
      Booking(id: 'bk-demo-2', customerId: 'c2', customerName: 'محمود سيد',
          barberId: 'b2', start: DateTime(now.year, now.month, now.day, 17), serviceName: 'قص وحلاقة'),
      Booking(id: 'bk-demo-3', customerId: 'c3', customerName: 'إبراهيم فتحي',
          barberId: 'b3', start: DateTime(now.year, now.month, now.day, 18, 30), serviceName: 'قص شعر'),
    ];
    invoices = [
      _demo('inv-demo-1', now.subtract(const Duration(hours: 5)), customers[0], 'b1', services[2], 10, 'كاش'),
      _demo('inv-demo-2', now.subtract(const Duration(hours: 3)), customers[1], 'b2', services[0], 0, 'فودافون كاش'),
      _demo('inv-demo-3', now.subtract(const Duration(hours: 1)), customers[2], 'b1', services[1], 5, 'إنستاباي'),
      _demo('inv-demo-4', now.subtract(const Duration(minutes: 25)), customers[1], 'b3', services[3], 0, 'كاش',
          discountPct: 10, discountBy: 'كاشير'),
    ];
    advances = [
      Advance(id: 'adv-demo-1', barberId: 'b1', date: DateTime.now().subtract(const Duration(days: 2)),
          amount: 100, note: 'سلفة نص الأسبوع'),
    ];
    final m0 = DateTime(now.year, now.month, 1);
    expenses = [
      Expense(id: 'exp-1', date: m0.add(const Duration(days: 0)), category: 'إيجار',
          amount: 6000, note: 'إيجار المحل', by: 'المالك'),
      Expense(id: 'exp-2', date: m0.add(const Duration(days: 1)), category: 'كهرباء ومياه',
          amount: 850, note: 'فاتورة الشهر', by: 'المالك'),
      Expense(id: 'exp-3', date: m0.add(const Duration(days: 2)), category: 'رواتب',
          amount: 9000, note: 'رواتب ثابتة', by: 'المالك'),
      Expense(id: 'exp-4', date: m0.add(const Duration(days: 4)), category: 'مستلزمات',
          amount: 1200, note: 'شامبو وموس', by: 'المالك'),
    ];
    stock = [
      StockItem(id: 'st-1', name: 'شامبو', unit: 'زجاجة', qty: 12, minQty: 4),
      StockItem(id: 'st-2', name: 'موس حلاقة', unit: 'علبة', qty: 30, minQty: 10),
      StockItem(id: 'st-3', name: 'مناديل', unit: 'باكو', qty: 8, minQty: 5),
      StockItem(id: 'st-4', name: 'سكاكين ماكينة', unit: 'قطعة', qty: 6, minQty: 3),
      StockItem(id: 'st-5', name: 'كولونيا', unit: 'زجاجة', qty: 3, minQty: 4),
    ];
    stockMoves = [
      StockMove(id: 'sm-1', itemId: 'st-2', itemName: 'موس حلاقة', qty: 4,
          date: DateTime.now().subtract(const Duration(hours: 6)), by: 'كاشير', kind: 'out'),
      StockMove(id: 'sm-2', itemId: 'st-1', itemName: 'شامبو', qty: 2,
          date: DateTime.now().subtract(const Duration(hours: 3)), by: 'كاشير', kind: 'out'),
    ];
    equipment = [
      Equipment(id: 'eq-1', name: 'كرسي حلاقة', boughtAt: DateTime(2024, 3, 1), cost: 4500,
          condition: 'شغال', note: 'كرسي 1'),
      Equipment(id: 'eq-2', name: 'كرسي حلاقة', boughtAt: DateTime(2024, 3, 1), cost: 4500,
          condition: 'شغال', note: 'كرسي 2'),
      Equipment(id: 'eq-3', name: 'ماكينة حلاقة', boughtAt: DateTime(2025, 6, 12), cost: 2200,
          condition: 'محتاجة سكينة', note: 'الماكينة الرئيسية'),
      Equipment(id: 'eq-4', name: 'مكواة شعر', boughtAt: DateTime(2025, 1, 20), cost: 700,
          condition: 'شغال', note: ''),
    ];
    messages = [];
    final lastWeek = weekStartOf(DateTime.now()).subtract(const Duration(days: 7));
    settlements = [
      Settlement(id: 'set-demo-1', barberId: 'b1', weekStart: lastWeek,
          amount: 320, paidAt: lastWeek.add(const Duration(days: 7, hours: 1))),
    ];
  }

  Invoice _demo(String id, DateTime at, Customer c, String bId, Service sv, int tip,
      String payment, {double discountPct = 0, String discountBy = ''}) {
    final b = barber(bId);
    final pct = b.pctOn(at);
    final discount = (sv.price * discountPct / 100).round();
    final base = (sv.price - discount).toDouble();
    return Invoice(
      id: id, at: at, customerId: c.id, customerName: c.name,
      lines: [Line(serviceName: sv.name, price: sv.price, parts: [
          LinePart(barberId: bId, barberName: b.name, share: 1, pct: pct,
              base: base, commission: base * pct / 100),
        ])],
      tip: tip, tipBarberId: tip > 0 ? bId : null, payment: payment,
      discount: discount, discountKind: discountPct > 0 ? 'percent' : 'none',
      discountValue: discountPct, discountBy: discountBy,
    );
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode({
      'barbers': barbers.map((b) => b.toJson()).toList(),
      'services': services.map((s) => s.toJson()).toList(),
      'customers': customers.map((c) => c.toJson()).toList(),
      'invoices': invoices.map((i) => i.toJson()).toList(),
      'bookings': bookings.map((b) => b.toJson()).toList(),
      'advances': advances.map((a) => a.toJson()).toList(),
      'settlements': settlements.map((x) => x.toJson()).toList(),
      'expenses': expenses.map((x) => x.toJson()).toList(),
      'stock': stock.map((x) => x.toJson()).toList(),
      'stockMoves': stockMoves.map((x) => x.toJson()).toList(),
      'equipment': equipment.map((x) => x.toJson()).toList(),
      'messages': messages.map((x) => x.toJson()).toList(),
      'tickets': tickets.map((x) => x.toJson()).toList(),
      'openHour': openHour, 'closeHour': closeHour,
      'commissionAfterDiscount': commissionAfterDiscount,
      'slotMinutes': slotMinutes, 'loyaltyTarget': loyaltyTarget,
      'maxDiscountPct': maxDiscountPct, 'graceMinutes': graceMinutes,
      'weekStart': weekStart, 'pins': pins, 'barberPins': barberPins,
      'birthdayDiscountPct': birthdayDiscountPct, 'birthdayValidDays': birthdayValidDays,
    }));
  }

  Future<void> save() async {
    if (cloud != null) {
      try {
        await cloud!.push(_snapshot(), _hash);
      } catch (_) {
        // مفيش نت: Firestore بيحفظ الكتابة محليًا ويبعتها لما يرجع.
      }
    } else {
      await _persist();
    }
    notifyListeners();
  }

  Map<String, Map<String, Map<String, dynamic>>> _snapshot() => {
        'services': {for (final x in services) x.id: x.toJson()},
        'barbers': {for (final x in barbers) x.id: x.toJson()},
        'customers': {for (final x in customers) x.id: x.toJson()},
        'invoices': {for (final x in invoices) x.id: x.toJson()},
        'bookings': {for (final x in bookings) x.id: x.toJson()},
        'advances': {for (final x in advances) x.id: x.toJson()},
        'settlements': {for (final x in settlements) x.id: x.toJson()},
        'expenses': {for (final x in expenses) x.id: x.toJson()},
        'stock': {for (final x in stock) x.id: x.toJson()},
        'stockMoves': {for (final x in stockMoves) x.id: x.toJson()},
        'equipment': {for (final x in equipment) x.id: x.toJson()},
        'messages': {for (final x in messages) x.id: x.toJson()},
        'tickets': {for (final x in tickets) x.id: x.toJson()},
      };

  /// ربط الجهاز بقاعدة البيانات والاشتراك في التغييرات.
  Future<void> startCloud(Cloud c) async {
    cloud = c;
    _hash.clear();
    final only = role == Role.barber ? barberId : null;
    for (final col in cloudCollections) {
      _subs.add(c.watch(col, barberId: only).listen((docs) => _applySnapshot(col, docs)));
    }
    await _seedCloudIfEmpty();
    notifyListeners();
  }

  void _applySnapshot(String col, List<Map<String, dynamic>> docs) {
    for (final d in docs) {
      _hash['$col/${d['id']}'] = Cloud.encode(d);
    }
    switch (col) {
      case 'services':
        services = docs.map(Service.fromJson).toList();
      case 'barbers':
        barbers = docs.map(Barber.fromJson).toList();
      case 'customers':
        customers = docs.map(Customer.fromJson).toList();
      case 'invoices':
        invoices = docs.map(Invoice.fromJson).toList();
      case 'bookings':
        bookings = docs.map(Booking.fromJson).toList();
      case 'advances':
        advances = docs.map(Advance.fromJson).toList();
      case 'settlements':
        settlements = docs.map(Settlement.fromJson).toList();
      case 'expenses':
        expenses = docs.map(Expense.fromJson).toList();
      case 'stock':
        stock = docs.map(StockItem.fromJson).toList();
      case 'stockMoves':
        stockMoves = docs.map(StockMove.fromJson).toList();
      case 'equipment':
        equipment = docs.map(Equipment.fromJson).toList();
      case 'messages':
        messages = docs.map(MessageLog.fromJson).toList();
      case 'tickets':
        tickets = docs.map(Ticket.fromJson).toList();
    }
    notifyListeners();
  }

  /// أول تشغيل على قاعدة فاضية: بنحط الخدمات والحلاقين الافتراضيين بس،
  /// من غير فواتير ولا زباين وهميين.
  Future<void> _seedCloudIfEmpty() async {
    // السييد للمالك بس: هو اللي بيعرّف الخدمات والحلاقين، وجهاز موظف على قاعدة
    // فاضية مش المفروض يكتب حاجة (والقواعد بترفض كتابته أصلاً).
    if (!isOwner) return;
    if (services.isEmpty) {
      services = [
        Service(id: 's1', name: 'قص شعر', price: 100, minutes: 30),
        Service(id: 's2', name: 'حلاقة دقن', price: 50, minutes: 15),
        Service(id: 's3', name: 'قص وحلاقة', price: 150, minutes: 45),
        Service(id: 's4', name: 'تنظيف بشرة', price: 80, minutes: 30),
        Service(id: 's5', name: 'استشوار', price: 60, minutes: 20),
        Service(id: 's6', name: 'صبغة', price: 250, minutes: 60),
      ];
    }
    if (barbers.isEmpty) {
      final start = DateTime(2026, 1, 1);
      barbers = [
        for (var i = 0; i < 5; i++)
          Barber(
            id: 'b${i + 1}',
            name: ['محمد', 'أحمد', 'كريم', 'مصطفى', 'عمرو'][i],
            chair: i + 1,
            rules: [PayRule(pct: 40, from: start)],
          ),
      ];
    }
    await save();
  }

  // ---------- الدخول والصلاحيات ----------

  Role? login(String pin) {
    final p = pin.trim();
    for (final r in [Role.cashier, Role.owner]) {
      if (pins[r.k] == p) {
        role = r;
        barberId = null;
        notifyListeners();
        return r;
      }
    }
    for (final e in barberPins.entries) {
      if (e.value == p) {
        role = Role.barber;
        barberId = e.key;
        notifyListeners();
        return Role.barber;
      }
    }
    return null;
  }

  /// الدخول في وضع السحابة: كود الموظف + رقمه السري.
  /// الدور بييجي من قاعدة البيانات، مش من الجهاز.
  Future<String?> loginCloud(String code, String pin) async {
    if (cloud == null) return 'مفيش اتصال بالسحابة';
    try {
      final staff = await cloud!.signIn(code, pin);
      if (staff == null) return 'مفيش حساب بالكود ده';
      meStaff = staff;
      final r = (staff['role'] as String?) ?? 'cashier';
      if (r == 'owner') {
        // أول دخول للمالك بيثبت إعدادات الصالون، والقواعد بعدها بتمنع أي مالك تاني.
        await cloud!.saveShopConfig(shopConfigJson());
      }
      role = switch (r) {
        'owner' => Role.owner,
        'assistant' => Role.assistant,
        'barber' => Role.barber,
        'worker' => Role.worker,
        _ => Role.cashier,
      };
      barberId = staff['barberId'] as String?;
      await startCloud(cloud!);
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'wrong-password' || 'invalid-credential' || 'invalid-login-credentials' => 'الرقم السري غلط',
        'user-not-found' => 'مفيش حساب بالكود ده',
        'network-request-failed' => 'مفيش نت. اتأكد من الاتصال.',
        'too-many-requests' => 'محاولات كتير. استنى شوية وجرب تاني.',
        _ => 'مشكلة في الدخول: ${e.code}',
      };
    } catch (e) {
      return 'مشكلة في الدخول: $e';
    }
  }

  /// إعدادات الصالون زي ما بتتخزن في `shop/config`.
  Map<String, dynamic> shopConfigJson() => {
        'maxDiscountPct': maxDiscountPct,
        'graceMinutes': graceMinutes,
        'weekStart': weekStart,
        'openHour': openHour,
        'closeHour': closeHour,
        'slotMinutes': slotMinutes,
        'loyaltyTarget': loyaltyTarget,
        'commissionAfterDiscount': commissionAfterDiscount,
        'birthdayDiscountPct': birthdayDiscountPct,
        'birthdayValidDays': birthdayValidDays,
      };

  /// أول تشغيل على قاعدة فاضية: بنعمل حساب المالك وبنكتب إعداد الصالون
  /// في نفس الطلب، عشان القواعد تقفل باب "أول مالك" في نفس اللحظة.
  Future<String?> createFirstOwner({
    required String email,
    required String password,
    required String name,
  }) async {
    if (cloud == null) return 'مفيش اتصال بالسحابة';
    try {
      await cloud!.createFirstOwner(
        email: email, password: password, name: name, shopConfig: shopConfigJson());
    } catch (e) {
      return 'مش اتعمل: $e';
    }
    return loginCloud(email, password);
  }

  /// رجوع للوضع المحلي: لو السحابة مش متاحة (Firestore لسه متفعّلش مثلًا)
  /// البرنامج بيفضل شغال على الجهاز بدل ما يقف.
  void useLocalMode() {
    cloud = null;
    cloudFirst = false;
    for (final sub in _subs) { sub.cancel(); }
    _subs.clear();
    notifyListeners();
  }

  void logout() {
    role = null;
    barberId = null;
    meStaff = null;
    if (cloud != null) {
      for (final sub in _subs) { sub.cancel(); }
      _subs.clear();
      cloud!.signOut();
      _hash.clear();
    }
    notifyListeners();
  }

  Future<void> setBarberPin(String id, String pin) async {
    barberPins[id] = pin.trim();
    await save();
  }

  Future<void> setPin(Role r, String pin) async {
    pins[r.k] = pin.trim();
    await save();
  }

  // ---------- الخدمات والتسعيرة (المالك هو المصدر) ----------

  Service? serviceById(String id) {
    for (final s in services) {
      if (s.id == id) return s;
    }
    return null;
  }

  Future<Service> addService(String name, int price, int minutes) async {
    final s = Service(
      id: 's${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(), price: price, minutes: minutes,
    );
    services.add(s);
    await save();
    return s;
  }

  Future<void> updateService(String id, {String? name, int? price, int? minutes}) async {
    final s = serviceById(id);
    if (s == null) return;
    if (name != null && name.trim().isNotEmpty) s.name = name.trim();
    if (price != null) s.price = price < 0 ? 0 : price;
    if (minutes != null) s.minutes = minutes < 1 ? 1 : minutes;
    await save();
  }

  /// حذف خدمة من قائمة المالك بيشيلها كمان من أي تذكرة لسه واصلة للكاشير.
  Future<void> deleteService(String id) async {
    services.removeWhere((s) => s.id == id);
    for (final t in tickets) {
      t.serviceIds.removeWhere((x) => x == id);
    }
    tickets.removeWhere((t) => t.serviceIds.isEmpty);
    await save();
  }

  // ---------- الزباين ----------

  Future<Customer> addCustomer(String name, String phone) async {
    final c = Customer(
      id: 'c${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(), phone: phone.trim(), machine: '', cutNote: '',
      stamps: 0, noShows: 0, birthMonth: 0, birthDay: 0,
    );
    customers.add(c);
    await save();
    return c;
  }

  // ---------- تذاكر الحلاق ----------

  List<Ticket> get openTickets => tickets.where((t) => t.status == 'open').toList()
    ..sort((a, b) => a.at.compareTo(b.at));

  /// التذكرة بتتقفل بعد التحصيل، وبتفضل في السجل بدل ما تتمسح.
  Future<void> markTicketCharged(String id) async {
    for (final t in tickets) {
      if (t.id == id) t.status = 'charged';
    }
    await save();
  }

  int ticketTotal(Ticket t) =>
      t.serviceIds.fold<int>(0, (a, id) => a + (serviceById(id)?.price ?? 0));

  int ticketMinutes(Ticket t) =>
      t.serviceIds.fold<int>(0, (a, id) => a + (serviceById(id)?.minutes ?? 0));

  String ticketServices(Ticket t) => t.serviceIds
      .map((id) => serviceById(id)?.name)
      .whereType<String>()
      .join(' + ');

  Future<Ticket> addTicket({
    required String customerId,
    required String barberId,
    required List<String> serviceIds,
  }) async {
    final t = Ticket(
      id: 't${DateTime.now().microsecondsSinceEpoch}',
      customerId: customerId, barberId: barberId,
      serviceIds: [...serviceIds], at: DateTime.now(),
    );
    tickets.add(t);
    await save();
    return t;
  }

  Future<void> dropTicket(String id) async {
    tickets.removeWhere((t) => t.id == id);
    await save();
  }

  /// الحلاق بيلغي تذكرته بعلامة، مش بيمسحها: السجل بيفضل موجود للكاشير والمالك.
  Future<void> cancelTicket(String id) async {
    for (final t in tickets) {
      if (t.id == id) t.status = 'cancelled';
    }
    await save();
  }

  /// الخصم مسموح للمشرف والمالك، وبسقف بيحدده المالك.
  int clampDiscount(int amount, int servicesTotal) {
    if (!canDiscount) return 0;
    final cap = (servicesTotal * maxDiscountPct / 100).floor();
    final v = amount < 0 ? 0 : amount;
    return v > cap ? cap : v;
  }

  // ---------- الحلاقين ----------

  Barber barber(String id) => barbers.firstWhere((b) => b.id == id);

  /// زي [barber] بس بترجع null بدل ما ترمي استثناء لما الحلاق مش موجود في
  /// القائمة: حساب موظف على جهاز لسه مفيهوش حلاقين، أو حلاق اتشال من الصالون.
  Barber? barberOrNull(String? id) {
    if (id == null) return null;
    for (final b in barbers) {
      if (b.id == id) return b;
    }
    return null;
  }
  Customer? customerOrNull(String id) {
    for (final c in customers) { if (c.id == id) return c; }
    return null;
  }

  double pctFor(String barberId, DateTime at) => barber(barberId).pctOn(at);

  Future<void> setDailyTarget(String barberId, int target) async {
    barber(barberId).dailyTarget = target.clamp(1, 40);
    await save();
  }

  Future<void> setProductPct(String barberId, double pct) async {
    barber(barberId).productPct = pct.clamp(0, 50);
    await save();
  }

  /// عدد القصات اللي الحلاق عملها في يوم معيّن (زبون اتحسب مرة واحدة).
  int cutsOn(String barberId, DateTime day) =>
      (daySheet(barber(barberId), day)['visits'] as int);

  /// أحسن يوم للحلاق من الفواتير المسجلة.
  Map<String, dynamic> recordOf(String barberId) {
    final perDay = <String, int>{};
    for (final inv in invoices) {
      final key = '${inv.at.year}-${inv.at.month}-${inv.at.day}';
      var counted = false;
      for (final line in inv.lines) {
        for (final part in line.parts) {
          if (part.barberId == barberId) counted = true;
        }
      }
      if (counted) perDay[key] = (perDay[key] ?? 0) + 1;
    }
    var best = 0;
    for (final v in perDay.values) { if (v > best) best = v; }
    return {'best': best, 'days': perDay.length};
  }

  Future<void> addPayRule(String barberId, double pct, DateTime from) async {
    barber(barberId).rules.add(PayRule(pct: pct, from: DateTime(from.year, from.month, from.day)));
    await save();
  }

  Future<void> setCustomerCut(String customerId, String machine, String note) async {
    final c = customerOrNull(customerId);
    if (c == null) return;
    c.machine = machine;
    c.cutNote = note;
    await save();
  }

  // ---------- الفواتير ----------

  /// العمولة بتتحسب هنا لحظة البيع، من نسبة الحلاق السارية في التاريخ ده،
  /// وبتتخزن على كل جزء من البند. الخصم بيتوزع على البنود بنسبة سعرها،
  /// والعمولة بتتحسب على الصافي أو الإجمالي حسب إعداد المالك.
  Future<Invoice> addInvoice({
    required String customerId,
    required List<Map<String, dynamic>> items,
    required int tip,
    required String? tipBarberId,
    required String payment,
    required DateTime at,
    bool isReward = false,
    int discount = 0,
    String discountKind = 'none',
    double discountValue = 0,
  }) async {
    final cust = customerOrNull(customerId);
    final servicesTotal = items.fold<int>(0, (a, it) => a + (it['service'] as Service).price);
    // زيارة مكافأة: الفاتورة بتطلع بخصم كامل (ببلاش)، مش بس الكارت بيتصفر.
    final disc = isReward ? servicesTotal : clampDiscount(discount, servicesTotal);
    final lines = <Line>[];
    for (final it in items) {
      final sv = it['service'] as Service;
      final partsIn = (it['parts'] as List).cast<Map<String, dynamic>>();
      final lineDiscount = servicesTotal == 0 ? 0.0 : disc * sv.price / servicesTotal;
      final parts = <LinePart>[];
      for (final pi in partsIn) {
        final b = barber(pi['id'] as String);
        final share = (pi['share'] as num).toDouble();
        final pct = b.pctOn(at);
        final grossShare = sv.price * share;
        final netShare = grossShare - lineDiscount * share;
        final base = commissionAfterDiscount ? netShare : grossShare;
        // زيارة مكافأة: الزبون بيدفع صفر، بس الحلاق بياخد عمولته على سعر
        // الخدمة كامل والصالون هو اللي بيستحملها (بتظهر في عمولات الشهر).
        final commissionBase = isReward ? grossShare : base;
        parts.add(LinePart(
          barberId: b.id, barberName: b.name, share: share, pct: pct,
          base: netShare, commission: commissionBase * pct / 100,
        ));
      }
      lines.add(Line(serviceName: sv.name, price: sv.price, parts: parts));
    }
    final inv = Invoice(
      id: 'inv${DateTime.now().microsecondsSinceEpoch}',
      at: at,
      customerId: customerId,
      customerName: cust?.name ?? 'زبون',
      lines: lines, tip: tip, tipBarberId: tipBarberId, payment: payment,
      isReward: isReward, discount: disc, discountKind: disc > 0 ? discountKind : 'none',
      discountValue: disc > 0 ? discountValue : 0,
      discountBy: disc > 0 ? (role?.ar ?? '') : '',
    );
    invoices.add(inv);
    if (cust != null && items.isNotEmpty) {
      cust.stamps = isReward ? 0 : cust.stamps + 1;
    }
    await save();
    return inv;
  }

  Future<void> redeemReward(String customerId) async {
    final c = customerOrNull(customerId);
    if (c == null) return;
    c.stamps = 0;
    await save();
  }

  // ---------- السلف والتسوية الأسبوعية ----------

  Future<void> addAdvance(String barberId, int amount, DateTime date, String note) async {
    advances.add(Advance(
      id: 'adv${DateTime.now().microsecondsSinceEpoch}',
      barberId: barberId, amount: amount, date: date, note: note,
    ));
    await save();
  }

  DateTime weekStartOf(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    final diff = (day.weekday - weekStart) % 7;
    return day.subtract(Duration(days: diff));
  }

  DateTime weekEndOf(DateTime d) => weekStartOf(d).add(const Duration(days: 7));

  List<Invoice> invoicesIn(DateTime from, DateTime toExclusive) =>
      invoices.where((i) => !i.at.isBefore(from) && i.at.isBefore(toExclusive)).toList();

  Map<String, dynamic> weekSheet(Barber b, DateTime anyDayInWeek) {
    final from = weekStartOf(anyDayInWeek);
    final to = from.add(const Duration(days: 7));
    var visits = 0, revenue = 0, tips = 0;
    var commission = 0.0;
    for (final inv in invoicesIn(from, to)) {
      var counted = false;
      for (final line in inv.lines) {
        for (final part in line.parts) {
          if (part.barberId != b.id) continue;
          counted = true;
          revenue += part.base.round();
          commission += part.commission;
        }
      }
      if (counted) visits++;
      if (inv.tipBarberId == b.id) tips += inv.tip;
    }
    final adv = advancesInWeek(b.id, from, to);
    // رصيد الأسابيع اللي فاتت بيتكمل زي ما هو، حتى لو بالسالب.
    final carry = carryFor(b.id, anyDayInWeek);
    final due = carry + commission + tips - adv;
    return {
      'visits': visits, 'revenue': revenue, 'commission': commission,
      'tips': tips, 'advances': adv, 'carry': carry, 'due': due,
      'from': from, 'to': to,
    };
  }

  /// مستحق الحلاق في أسبوع معيّن قبل أي ترحيل: عمولة + إكرامية − سلف.
  double weekDue(String barberId, DateTime weekStart) {
    final to = DateTime(weekStart.year, weekStart.month, weekStart.day + 7);
    var commission = 0.0, tips = 0;
    for (final inv in invoicesIn(weekStart, to)) {
      for (final line in inv.lines) {
        for (final part in line.parts) {
          if (part.barberId == barberId) commission += part.commission;
        }
      }
      if (inv.tipBarberId == barberId) tips += inv.tip;
    }
    return commission + tips - advancesInWeek(barberId, weekStart, to);
  }

  /// رصيد الحلاق من كل الأسابيع اللي فاتت: مجموع (المستحق − اللي اتدفع).
  /// بيطلع بالسالب لما السلف تبقى أكبر من الشغل، وبيتكمل على الأسبوع الجديد
  /// زي ما هو (مش بيتقصّر على صفر).
  double carryFor(String barberId, DateTime anyDayInWeek) {
    final ws = weekStartOf(anyDayInWeek);
    DateTime? first;
    void consider(DateTime d) {
      final w = weekStartOf(d);
      if (first == null || w.isBefore(first!)) first = w;
    }
    for (final inv in invoices) {
      for (final line in inv.lines) {
        for (final part in line.parts) {
          if (part.barberId == barberId) consider(inv.at);
        }
      }
    }
    for (final a in advances) {
      if (a.barberId == barberId) consider(a.date);
    }
    for (final x in settlements) {
      if (x.barberId == barberId) consider(x.weekStart);
    }
    if (first == null || !first!.isBefore(ws)) return 0;
    var carry = 0.0;
    var w = first!;
    for (var i = 0; i < 520 && w.isBefore(ws); i++) {
      final paid = settlementFor(barberId, w)?.amount ?? 0;
      carry += weekDue(barberId, w) - paid;
      w = DateTime(w.year, w.month, w.day + 7);
    }
    return carry;
  }

  List<Advance> advancesOfWeek(String barberId, DateTime anyDay) {
    final from = weekStartOf(anyDay);
    final to = from.add(const Duration(days: 7));
    return advances
        .where((a) => a.barberId == barberId && !a.date.isBefore(from) && a.date.isBefore(to))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// تسوية الأسبوع لو اتدفعت خلاص. الأسبوع مايتدفعش مرتين.
  Settlement? settlementFor(String barberId, DateTime anyDayInWeek) {
    final ws = weekStartOf(anyDayInWeek);
    for (final x in settlements) {
      if (x.barberId == barberId && x.weekStart == ws) return x;
    }
    return null;
  }

  Future<Settlement?> paySettlement(String barberId, DateTime anyDayInWeek, int amount) async {
    final ws = weekStartOf(anyDayInWeek);
    if (settlementFor(barberId, ws) != null) return null;
    final x = Settlement(
      id: 'set${DateTime.now().microsecondsSinceEpoch}',
      barberId: barberId, weekStart: ws, amount: amount, paidAt: DateTime.now(),
    );
    settlements.add(x);
    await save();
    return x;
  }

  List<Settlement> settlementsOf(String barberId) => settlements
      .where((x) => x.barberId == barberId)
      .toList()
    ..sort((a, b) => b.weekStart.compareTo(a.weekStart));

  int advancesInWeek(String barberId, DateTime from, DateTime to) => advances
      .where((a) => a.barberId == barberId && !a.date.isBefore(from) && a.date.isBefore(to))
      .fold(0, (a, x) => a + x.amount);

  // ---------- المواعيد ----------

  /// الكرسي بيتفتح تاني لو الحجز اتلغى، أو العميل ماوصلش بعد فترة السماح.
  bool isSlotFree(String barberId, DateTime start) {
    final now = DateTime.now();
    for (final b in bookings) {
      if (b.barberId != barberId || b.start != start) continue;
      if (b.status == 'cancelled' || b.status == 'noshow') continue;
      if (b.status == 'booked' && now.isAfter(b.start.add(Duration(minutes: graceMinutes)))) continue;
      return false;
    }
    return true;
  }

  String effectiveStatus(Booking b) {
    if (b.status != 'booked') return b.status;
    if (DateTime.now().isAfter(b.start.add(Duration(minutes: graceMinutes)))) return 'expired';
    return 'booked';
  }

  List<Booking> bookingsOn(DateTime day) => bookings
      .where((b) => b.start.year == day.year && b.start.month == day.month && b.start.day == day.day)
      .toList()
    ..sort((a, b) => a.start.compareTo(b.start));

  Future<void> addBooking(Customer c, Barber b, Service s, DateTime start) async {
    bookings.add(Booking(
      id: 'bk${DateTime.now().microsecondsSinceEpoch}',
      customerId: c.id, customerName: c.name, barberId: b.id,
      start: start, serviceName: s.name,
    ));
    c.barberId = b.id;
    await save();
  }

  Future<void> markAttended(String bookingId) async {
    for (final b in bookings) {
      if (b.id == bookingId) b.status = 'attended';
    }
    await save();
  }

  /// مفيش غرامة على العميل، بس الغياب بيتسجل على كارت العميل عشان المالك يشوف المتكرر.
  Future<void> markNoShow(String bookingId) async {
    for (final b in bookings) {
      if (b.id != bookingId) continue;
      b.status = 'noshow';
      final c = customerOrNull(b.customerId);
      if (c != null) c.noShows += 1;
    }
    await save();
  }

  Future<void> cancelBooking(String bookingId) async {
    for (final b in bookings) {
      if (b.id == bookingId) b.status = 'cancelled';
    }
    await save();
  }

  /// مواعيد الكرسي في اليوم ده. الميعاد اللي فات مش بيتعرض، وميعاد قريب أوي
  /// (أقل من [leadMinutes]) كمان مش بيتعرض، عشان محدش يحجز في وقت عدّى.
  List<DateTime> slotsFor(DateTime day, {DateTime? now, int leadMinutes = 10}) {
    final from = (now ?? DateTime.now()).add(Duration(minutes: leadMinutes));
    final out = <DateTime>[];
    var t = DateTime(day.year, day.month, day.day, openHour);
    final end = closeHour <= openHour
        ? DateTime(day.year, day.month, day.day + 1, closeHour)
        : DateTime(day.year, day.month, day.day, closeHour);
    while (t.isBefore(end)) {
      if (!t.isBefore(from)) out.add(t);
      t = t.add(Duration(minutes: slotMinutes));
    }
    return out;
  }

  // ---------- كشف اليوم ----------

  List<Invoice> invoicesOn(DateTime day) => invoices
      .where((i) => i.at.year == day.year && i.at.month == day.month && i.at.day == day.day)
      .toList();

  Map<String, int> paymentsOn(DateTime day) {
    final out = <String, int>{for (final p in paymentMethods) p: 0};
    for (final i in invoicesOn(day)) {
      out[i.payment] = (out[i.payment] ?? 0) + i.total;
    }
    return out;
  }

  Map<String, dynamic> daySheet(Barber b, DateTime day) {
    final list = invoicesOn(day);
    var visits = 0, revenue = 0, tips = 0;
    var commission = 0.0;
    for (final inv in list) {
      var counted = false;
      for (final line in inv.lines) {
        for (final part in line.parts) {
          if (part.barberId != b.id) continue;
          counted = true;
          revenue += part.base.round();
          commission += part.commission;
        }
      }
      if (counted) visits++;
      if (inv.tipBarberId == b.id) tips += inv.tip;
    }
    return {
      'visits': visits, 'revenue': revenue,
      'commission': commission, 'tips': tips, 'net': commission + tips,
    };
  }

  // ---------- المصروفات والمخزن والمعدات ----------

  Future<void> addExpense(DateTime date, String category, int amount, String note) async {
    expenses.add(Expense(
      id: 'exp${DateTime.now().microsecondsSinceEpoch}',
      date: date, category: category, amount: amount, note: note,
      by: role?.ar ?? '',
    ));
    await save();
  }

  Future<void> removeExpense(String id) async {
    expenses.removeWhere((e) => e.id == id);
    await save();
  }

  List<Expense> expensesIn(DateTime month) => expenses
      .where((e) => e.date.year == month.year && e.date.month == month.month)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  Future<void> addStockItem(String name, String unit, int qty, int minQty) async {
    stock.add(StockItem(
      id: 'st${DateTime.now().microsecondsSinceEpoch}',
      name: name, unit: unit, qty: qty, minQty: minQty,
    ));
    await save();
  }

  StockItem? stockItem(String id) {
    for (final x in stock) { if (x.id == id) return x; }
    return null;
  }

  /// صرف من المخزن: الكاشير بيسجله، والكمية بتنقص.
  Future<bool> stockOut(String itemId, int qty) async {
    final it = stockItem(itemId);
    if (it == null || qty <= 0 || qty > it.qty) return false;
    it.qty -= qty;
    stockMoves.add(StockMove(
      id: 'sm${DateTime.now().microsecondsSinceEpoch}', itemId: it.id, itemName: it.name,
      qty: qty, date: DateTime.now(), by: role?.ar ?? '', kind: 'out',
    ));
    await save();
    return true;
  }

  Future<void> stockIn(String itemId, int qty, {String note = ''}) async {
    final it = stockItem(itemId);
    if (it == null || qty <= 0) return;
    it.qty += qty;
    stockMoves.add(StockMove(
      id: 'sm${DateTime.now().microsecondsSinceEpoch}', itemId: it.id, itemName: it.name,
      qty: qty, date: DateTime.now(), by: role?.ar ?? '', kind: 'in',
    ));
    await save();
  }

  List<StockMove> movesOf(String itemId) => stockMoves
      .where((m) => m.itemId == itemId)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  List<StockMove> movesOn(DateTime day) => stockMoves
      .where((m) => m.date.year == day.year && m.date.month == day.month && m.date.day == day.day)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  Future<void> addEquipment(String name, DateTime boughtAt, int cost, String condition, String note) async {
    equipment.add(Equipment(
      id: 'eq${DateTime.now().microsecondsSinceEpoch}',
      name: name, boughtAt: boughtAt, cost: cost, condition: condition, note: note,
    ));
    await save();
  }

  // ---------- تقرير الشهر ----------

  /// الإيراد = قيمة الخدمات بعد الخصم (من غير الإكراميات).
  /// الصافي = الإيراد − عمولات الحلاقين − المصروفات. الإكراميات بتتسلم للحلاقين.
  Map<String, dynamic> monthReport(DateTime anyDayInMonth) {
    final from = DateTime(anyDayInMonth.year, anyDayInMonth.month, 1);
    final to = DateTime(anyDayInMonth.year, anyDayInMonth.month + 1, 1);
    var revenue = 0, tips = 0;
    var commissions = 0.0;
    for (final inv in invoicesIn(from, to)) {
      revenue += inv.servicesTotal - inv.discount;
      tips += inv.tip;
      for (final line in inv.lines) {
        for (final part in line.parts) {
          commissions += part.commission;
        }
      }
    }
    final byCat = <String, int>{for (final c in expenseCategories) c: 0};
    var expensesTotal = 0;
    for (final e in expensesIn(from)) {
      byCat[e.category] = (byCat[e.category] ?? 0) + e.amount;
      expensesTotal += e.amount;
    }
    final net = revenue - commissions - expensesTotal;
    return {
      'from': from, 'to': to, 'invoices': invoicesIn(from, to).length,
      'revenue': revenue, 'commissions': commissions, 'tips': tips,
      'byCat': byCat, 'expensesTotal': expensesTotal, 'net': net,
    };
  }

  // ---------- الرسائل ----------

  List<Customer> birthdaysIn(int month) => customers
      .where((c) => c.birthMonth == month)
      .toList()
    ..sort((a, b) => a.birthDay.compareTo(b.birthDay));

  Future<void> prepareMessage(Customer c, String kind, String text) async {
    messages.add(MessageLog(
      id: 'msg${DateTime.now().microsecondsSinceEpoch}',
      customerId: c.id, customerName: c.name, kind: kind, text: text,
      at: DateTime.now(),
    ));
    await save();
  }

  Future<void> markMessageSent(String id) async {
    for (final m in messages) { if (m.id == id) m.status = 'اتبعتت'; }
    await save();
  }
}
