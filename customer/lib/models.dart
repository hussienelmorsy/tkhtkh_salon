class Service {
  final String id;
  final String name;
  final int price;
  final int minutes;
  const Service({required this.id, required this.name, required this.price, required this.minutes});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'price': price, 'minutes': minutes};
  factory Service.fromJson(Map<String, dynamic> j) => Service(
      id: j['id'] as String, name: j['name'] as String,
      price: j['price'] as int, minutes: j['minutes'] as int);
}

class Barber {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int chair;
  const Barber({required this.id, required this.name, required this.specialty,
      required this.rating, required this.chair});

  String get initial => name.trim().isEmpty ? '؟' : name.trim().substring(0, 1);
}

class Customer {
  final String id;
  String name;
  String phone;
  int stamps;
  int birthMonth;
  int birthDay;
  String? barberId;
  String cutNote;
  final String since;
  Customer({required this.id, required this.name, required this.phone,
    required this.stamps, required this.birthMonth, required this.birthDay,
    this.barberId, this.cutNote = '', this.since = ''});

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'phone': phone, 'stamps': stamps,
    'birthMonth': birthMonth, 'birthDay': birthDay, 'barberId': barberId,
    'cutNote': cutNote, 'since': since,
  };
  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
    id: j['id'] as String, name: j['name'] as String, phone: j['phone'] as String,
    stamps: j['stamps'] as int? ?? 0, birthMonth: j['birthMonth'] as int? ?? 0,
    birthDay: j['birthDay'] as int? ?? 0, barberId: j['barberId'] as String?,
    cutNote: j['cutNote'] as String? ?? '', since: j['since'] as String? ?? '',
  );
}

/// زيارة قديمة = فاتورة اتحصّلت في المحل.
class Visit {
  final String id;
  final DateTime at;
  final String barberName;
  final List<String> services;
  final int paid;
  final bool isReward;
  const Visit({required this.id, required this.at, required this.barberName,
      required this.services, required this.paid, this.isReward = false});
}

class Booking {
  final String id;
  final String customerId;
  final String barberId;
  final String barberName;
  final String serviceId;
  final String serviceName;
  final DateTime start;
  final int minutes;
  final int price;
  String status; // upcoming | attended | cancelled | noShow

  Booking({required this.id, required this.customerId, required this.barberId, required this.barberName,
    required this.serviceId, required this.serviceName, required this.start,
    required this.minutes, required this.price, this.status = 'upcoming'});

  DateTime get end => start.add(Duration(minutes: minutes));

  /// رقم مرجعي قصير، بيتقال للكاشير عشان يلاقي الحجز بسرعة.
  String get ref {
    final n = id.codeUnits.fold<int>(0, (a, c) => (a * 31 + c) % 9000) + 1000;
    return 'TK-$n';
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'customerId': customerId, 'barberId': barberId, 'barberName': barberName,
    'serviceId': serviceId, 'serviceName': serviceName,
    'start': start.toIso8601String(), 'minutes': minutes, 'price': price, 'status': status,
  };
  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
    id: j['id'] as String, customerId: j['customerId'] as String? ?? '',
    barberId: j['barberId'] as String,
    barberName: j['barberName'] as String, serviceId: j['serviceId'] as String,
    serviceName: j['serviceName'] as String, start: DateTime.parse(j['start'] as String),
    minutes: j['minutes'] as int, price: j['price'] as int,
    status: j['status'] as String? ?? 'upcoming',
  );
}

class Offer {
  final String id;
  final String title;
  final String body;
  final String badge;
  const Offer({required this.id, required this.title, required this.body, required this.badge});
}
