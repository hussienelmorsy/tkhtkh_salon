// في صالون بالحجم ده الكاشير والمشرف نفس الشخص، فالأدوار: زبون، كاشير، مالك.
// دور الحلاق (شاشته لوحده) لسه مستني قرار صاحب الصالون.
enum Role { customer, cashier, barber, worker, assistant, owner }

extension RoleX on Role {
  String get ar => switch (this) {
        Role.customer => 'زبون',
        Role.cashier => 'كاشير',
        Role.barber => 'حلاق',
        Role.worker => 'عامل',
        Role.assistant => 'مساعد مدير',
        Role.owner => 'مدير',
      };
  String get k => name;
  bool get canDiscount => this != Role.customer;
  /// المدير ومساعد المدير: التقارير والحسابات وشاشات الإدارة.
  bool get isManager => this == Role.owner || this == Role.assistant;
  bool get canSeeReports => isManager;
  bool get canEditPay => isManager;
  bool get isOwner => this == Role.owner;
}

class PayRule {
  final double pct;
  final DateTime from;
  PayRule({required this.pct, required this.from});
  Map<String, dynamic> toJson() => {'pct': pct, 'from': from.toIso8601String()};
  factory PayRule.fromJson(Map<String, dynamic> j) =>
      PayRule(pct: (j['pct'] as num).toDouble(), from: DateTime.parse(j['from'] as String));
}

class Barber {
  final String id;
  String name;
  int chair;
  int dailyTarget; // عدد القصات المستهدف في اليوم، بيحدده المالك
  double productPct; // عمولة المنتجات، افتراضي 0%
  List<PayRule> rules;
  Barber({required this.id, required this.name, required this.chair,
      this.dailyTarget = 8, this.productPct = 0, List<PayRule>? rules})
      : rules = rules ?? [];

  double pctOn(DateTime date) {
    final sorted = [...rules]..sort((a, b) => a.from.compareTo(b.from));
    double pct = 0;
    for (final r in sorted) {
      final end = DateTime(r.from.year, r.from.month, r.from.day, 23, 59, 59);
      if (!date.isAfter(end)) break;
      pct = r.pct;
    }
    return pct;
  }

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'chair': chair, 'dailyTarget': dailyTarget,
        'productPct': productPct,
        'rules': rules.map((r) => r.toJson()).toList(),
      };
  factory Barber.fromJson(Map<String, dynamic> j) => Barber(
        id: j['id'] as String, name: j['name'] as String, chair: j['chair'] as int,
        dailyTarget: j['dailyTarget'] as int? ?? 8,
        productPct: (j['productPct'] as num?)?.toDouble() ?? 0,
        rules: (j['rules'] as List).map((e) => PayRule.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class Service {
  final String id;
  String name;
  int price;
  int minutes;
  Service({required this.id, required this.name, required this.price, required this.minutes});
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'price': price, 'minutes': minutes};
  factory Service.fromJson(Map<String, dynamic> j) => Service(
      id: j['id'] as String, name: j['name'] as String,
      price: j['price'] as int, minutes: j['minutes'] as int);
}

/// تذكرة خدمة: الحلاق بيسجل اللي عمله من قائمة خدمات المالك،
/// والتذكرة دي بتوصل للكاشير عشان يحصّل من غير ما يكتب حاجة.
class Ticket {
  final String id;
  final String customerId;
  final String barberId;
  final List<String> serviceIds;
  final DateTime at;
  String status; // open | charged
  Ticket({required this.id, required this.customerId, required this.barberId,
      required this.serviceIds, required this.at, this.status = 'open'});
  Map<String, dynamic> toJson() => {
        'id': id, 'customerId': customerId, 'barberId': barberId,
        'serviceIds': serviceIds, 'at': at.toIso8601String(), 'status': status,
      };
  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
        id: j['id'] as String,
        customerId: j['customerId'] as String,
        barberId: j['barberId'] as String,
        serviceIds: (j['serviceIds'] as List).map((e) => e as String).toList(),
        at: DateTime.parse(j['at'] as String),
        status: j['status'] as String? ?? 'open',
      );
}

class Customer {
  final String id;
  String name;
  String phone;
  String machine;
  String cutNote;
  int stamps;
  int noShows;
  int birthMonth; // 0 = مش معروف
  int birthDay;
  String? barberId;
  Customer({required this.id, required this.name, required this.phone,
    this.machine = '', this.cutNote = '', this.stamps = 0, this.noShows = 0,
    this.birthMonth = 0, this.birthDay = 0, this.barberId});
  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'phone': phone, 'machine': machine,
        'cutNote': cutNote, 'stamps': stamps, 'noShows': noShows,
        'birthMonth': birthMonth, 'birthDay': birthDay, 'barberId': barberId,
      };
  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
        id: j['id'] as String, name: j['name'] as String, phone: j['phone'] as String,
        machine: j['machine'] as String? ?? '', cutNote: j['cutNote'] as String? ?? '',
        stamps: j['stamps'] as int? ?? 0, noShows: j['noShows'] as int? ?? 0,
        birthMonth: j['birthMonth'] as int? ?? 0, birthDay: j['birthDay'] as int? ?? 0,
        barberId: j['barberId'] as String?,
      );
}

class LinePart {
  final String barberId;
  final String barberName;
  final double share;
  final double pct;
  final double base;       // السعر اللي اتحسبت عليه العمولة بعد توزيع الخصم
  final double commission;
  LinePart({required this.barberId, required this.barberName, required this.share,
    required this.pct, required this.base, required this.commission});
  Map<String, dynamic> toJson() => {
        'barberId': barberId, 'barberName': barberName, 'share': share,
        'pct': pct, 'base': base, 'commission': commission,
      };
  factory LinePart.fromJson(Map<String, dynamic> j) => LinePart(
        barberId: j['barberId'] as String, barberName: j['barberName'] as String,
        share: (j['share'] as num).toDouble(), pct: (j['pct'] as num).toDouble(),
        base: (j['base'] as num?)?.toDouble() ?? 0,
        commission: (j['commission'] as num).toDouble(),
      );
}

class Line {
  final String serviceName;
  final int price;
  final List<LinePart> parts;
  Line({required this.serviceName, required this.price, required this.parts});
  Map<String, dynamic> toJson() => {
        'serviceName': serviceName, 'price': price,
        'parts': parts.map((p) => p.toJson()).toList(),
      };
  factory Line.fromJson(Map<String, dynamic> j) => Line(
        serviceName: j['serviceName'] as String, price: j['price'] as int,
        parts: (j['parts'] as List).map((e) => LinePart.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class Invoice {
  final String id;
  final DateTime at;
  final String customerId;
  final String customerName;
  final List<Line> lines;
  final int tip;
  final String? tipBarberId;
  final String payment;
  final bool isReward;
  final int discount;
  final String discountKind;   // none | percent | amount
  final double discountValue;
  final String discountBy;     // الدور اللي عمل الخصم
  Invoice({required this.id, required this.at, required this.customerId,
    required this.customerName, required this.lines, required this.tip,
    required this.tipBarberId, required this.payment, this.isReward = false,
    this.discount = 0, this.discountKind = 'none', this.discountValue = 0,
    this.discountBy = ''});
  int get servicesTotal => lines.fold(0, (a, l) => a + l.price);
  int get total => servicesTotal - discount + tip;
  Map<String, dynamic> toJson() => {
        'id': id, 'at': at.toIso8601String(), 'customerId': customerId,
        'customerName': customerName, 'lines': lines.map((l) => l.toJson()).toList(),
        'tip': tip, 'tipBarberId': tipBarberId, 'payment': payment, 'isReward': isReward,
        'discount': discount, 'discountKind': discountKind,
        'discountValue': discountValue, 'discountBy': discountBy,
        // الحلاقين اللي لهم في الفاتورة: قواعد الوصول بتسمح للحلاق يقرا فواتيره بس.
        'barberIds': lines.expand((l) => l.parts).map((p) => p.barberId).toSet().toList(),
      };
  factory Invoice.fromJson(Map<String, dynamic> j) => Invoice(
        id: j['id'] as String, at: DateTime.parse(j['at'] as String),
        customerId: j['customerId'] as String, customerName: j['customerName'] as String,
        lines: (j['lines'] as List).map((e) => Line.fromJson(e as Map<String, dynamic>)).toList(),
        tip: j['tip'] as int? ?? 0, tipBarberId: j['tipBarberId'] as String?,
        payment: j['payment'] as String? ?? 'كاش', isReward: j['isReward'] as bool? ?? false,
        discount: j['discount'] as int? ?? 0,
        discountKind: j['discountKind'] as String? ?? 'none',
        discountValue: (j['discountValue'] as num?)?.toDouble() ?? 0,
        discountBy: j['discountBy'] as String? ?? '',
      );
}

class Booking {
  final String id;
  final String customerId;
  final String customerName;
  final String barberId;
  final DateTime start;
  final String serviceName;
  String status; // booked | attended | noshow | cancelled
  Booking({required this.id, required this.customerId, required this.customerName,
    required this.barberId, required this.start, required this.serviceName,
    this.status = 'booked'});
  Map<String, dynamic> toJson() => {
        'id': id, 'customerId': customerId, 'customerName': customerName,
        'barberId': barberId, 'start': start.toIso8601String(),
        'serviceName': serviceName, 'status': status,
      };
  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String, customerId: j['customerId'] as String,
        customerName: j['customerName'] as String, barberId: j['barberId'] as String,
        start: DateTime.parse(j['start'] as String), serviceName: j['serviceName'] as String,
        status: j['status'] as String? ?? 'booked',
      );
}

class Advance {
  final String id;
  final String barberId;
  final DateTime date;
  final int amount;
  final String note;
  Advance({required this.id, required this.barberId, required this.date,
    required this.amount, required this.note});
  Map<String, dynamic> toJson() => {
        'id': id, 'barberId': barberId, 'date': date.toIso8601String(),
        'amount': amount, 'note': note,
      };
  factory Advance.fromJson(Map<String, dynamic> j) => Advance(
        id: j['id'] as String, barberId: j['barberId'] as String,
        date: DateTime.parse(j['date'] as String), amount: j['amount'] as int,
        note: j['note'] as String? ?? '',
      );
}

class Settlement {
  final String id;
  final String barberId;
  final DateTime weekStart;
  final int amount;
  final DateTime paidAt;
  Settlement({required this.id, required this.barberId, required this.weekStart,
    required this.amount, required this.paidAt});
  Map<String, dynamic> toJson() => {
        'id': id, 'barberId': barberId, 'weekStart': weekStart.toIso8601String(),
        'amount': amount, 'paidAt': paidAt.toIso8601String(),
      };
  factory Settlement.fromJson(Map<String, dynamic> j) => Settlement(
        id: j['id'] as String, barberId: j['barberId'] as String,
        weekStart: DateTime.parse(j['weekStart'] as String),
        amount: j['amount'] as int, paidAt: DateTime.parse(j['paidAt'] as String),
      );
}

const expenseCategories = [
  'رواتب', 'إيجار', 'كهرباء ومياه', 'مستلزمات', 'معدات', 'صيانة', 'تسويق', 'أخرى',
];

class Expense {
  final String id;
  final DateTime date;
  final String category;
  final int amount;
  final String note;
  final String by;
  Expense({required this.id, required this.date, required this.category,
    required this.amount, required this.note, required this.by});
  Map<String, dynamic> toJson() => {
        'id': id, 'date': date.toIso8601String(), 'category': category,
        'amount': amount, 'note': note, 'by': by,
      };
  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: j['id'] as String, date: DateTime.parse(j['date'] as String),
        category: j['category'] as String, amount: j['amount'] as int,
        note: j['note'] as String? ?? '', by: j['by'] as String? ?? '',
      );
}

class StockItem {
  final String id;
  String name;
  String unit;
  int qty;
  int minQty;
  StockItem({required this.id, required this.name, this.unit = 'علبة',
    this.qty = 0, this.minQty = 2});
  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'unit': unit, 'qty': qty, 'minQty': minQty,
      };
  factory StockItem.fromJson(Map<String, dynamic> j) => StockItem(
        id: j['id'] as String, name: j['name'] as String,
        unit: j['unit'] as String? ?? 'علبة', qty: j['qty'] as int? ?? 0,
        minQty: j['minQty'] as int? ?? 2,
      );
}

class StockMove {
  final String id;
  final String itemId;
  final String itemName;
  final int qty;
  final DateTime date;
  final String by;
  final String kind; // out | in
  StockMove({required this.id, required this.itemId, required this.itemName,
    required this.qty, required this.date, required this.by, required this.kind});
  Map<String, dynamic> toJson() => {
        'id': id, 'itemId': itemId, 'itemName': itemName, 'qty': qty,
        'date': date.toIso8601String(), 'by': by, 'kind': kind,
      };
  factory StockMove.fromJson(Map<String, dynamic> j) => StockMove(
        id: j['id'] as String, itemId: j['itemId'] as String,
        itemName: j['itemName'] as String, qty: j['qty'] as int,
        date: DateTime.parse(j['date'] as String), by: j['by'] as String? ?? '',
        kind: j['kind'] as String? ?? 'out',
      );
}

class Equipment {
  final String id;
  final String name;
  final DateTime boughtAt;
  final int cost;
  String condition;
  String note;
  Equipment({required this.id, required this.name, required this.boughtAt,
    required this.cost, this.condition = 'شغال', this.note = ''});
  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'boughtAt': boughtAt.toIso8601String(),
        'cost': cost, 'condition': condition, 'note': note,
      };
  factory Equipment.fromJson(Map<String, dynamic> j) => Equipment(
        id: j['id'] as String, name: j['name'] as String,
        boughtAt: DateTime.parse(j['boughtAt'] as String), cost: j['cost'] as int,
        condition: j['condition'] as String? ?? 'شغال', note: j['note'] as String? ?? '',
      );
}

class MessageLog {
  final String id;
  final String customerId;
  final String customerName;
  final String kind; // birthday | occasion | reminder
  final String text;
  final DateTime at;
  String status; // جاهزة | اتبعتت
  MessageLog({required this.id, required this.customerId, required this.customerName,
    required this.kind, required this.text, required this.at, this.status = 'جاهزة'});
  Map<String, dynamic> toJson() => {
        'id': id, 'customerId': customerId, 'customerName': customerName,
        'kind': kind, 'text': text, 'at': at.toIso8601String(), 'status': status,
      };
  factory MessageLog.fromJson(Map<String, dynamic> j) => MessageLog(
        id: j['id'] as String, customerId: j['customerId'] as String,
        customerName: j['customerName'] as String, kind: j['kind'] as String,
        text: j['text'] as String, at: DateTime.parse(j['at'] as String),
        status: j['status'] as String? ?? 'جاهزة',
      );
}
