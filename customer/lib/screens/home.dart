import 'package:material_ui/material_ui.dart';
import '../store.dart';
import '../theme.dart';
import '../models.dart';
import 'loyalty.dart';
import 'visits.dart';
import 'offers.dart';

class HomeScreen extends StatelessWidget {
  final AppStore store;
  final VoidCallback onBook;
  final void Function(String barberId) onBookWithBarber;
  final void Function(int) onTab;
  const HomeScreen({super.key, required this.store, required this.onBook,
      required this.onBookWithBarber, required this.onTab});

  @override
  Widget build(BuildContext context) {
    final next = store.nextBooking;
    final barber = store.barbers.firstWhere((b) => b.id == store.me.barberId,
        orElse: () => store.barbers.first);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: kGold.withValues(alpha: 0.45)),
              ),
              child: ClipOval(child: Image.asset('assets/logo.png', fit: BoxFit.cover)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('أهلاً، ${store.me.name.split(' ').first}',
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: kSilver)),
                  const Text('صالون تخ تخ — المنزلة',
                      style: TextStyle(fontSize: 12, color: kMuted)),
                ],
              ),
            ),
            const Chip3('بيانات تجريبية', color: kCopper, icon: Icons.science_outlined),
          ],
        ),
        const SizedBox(height: 18),
        if (next != null) _NextCard(booking: next, store: store) else _NoBookingCard(onBook: onBook),
        const SizedBox(height: 14),
        BrandCard(
          onTap: () => onTab(1),
          border: kGold.withValues(alpha: 0.35),
          color: const Color(0xFF1A1710),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.style, size: 18, color: kGold),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text('كارت الأختام', maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kGold)),
                  ),
                  const SizedBox(width: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('${store.stamps} / 10',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kSilver)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              StampsGrid(count: store.stamps, size: 24),
              const SizedBox(height: 10),
              Text(
                store.stamps >= 9
                    ? 'فاضل ختم واحد وتحلقت علينا في الزيارة الجاية.'
                    : 'فاضل ${store.stampsToNext} أختام وتاخد حلاقة ببلاش.',
                style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GoldButton(label: 'احجز كرسي', icon: Icons.event_available, onTap: onBook),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _Stat(value: '${store.visitCount}', label: 'زيارة')),
            const SizedBox(width: 10),
            Expanded(child: _Stat(value: '${store.totalSpent} ج', label: 'إجمالي دفعته')),
            const SizedBox(width: 10),
            Expanded(child: _Stat(value: _ago(store.lastVisit), label: 'آخر زيارة')),
          ],
        ),
        const SizedBox(height: 22),
        const SectionTitle('على السريع'),
        Row(
          children: [
            Expanded(child: _Tile(key: const ValueKey('tile-bookings'), icon: Icons.event_note, label: 'مواعيدي', onTap: () => onTab(2))),
            const SizedBox(width: 10),
            Expanded(child: _Tile(key: const ValueKey('tile-visits'), icon: Icons.history, label: 'زياراتي', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VisitsScreen(store: store))))),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _Tile(key: const ValueKey('tile-offers'), icon: Icons.local_offer, label: 'العروض', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OffersScreen(store: store))))),
            const SizedBox(width: 10),
            Expanded(child: _Tile(key: const ValueKey('tile-barber'), icon: Icons.content_cut, label: 'حلاقك', onTap: () => _barberSheet(context, barber))),
          ],
        ),
        const SizedBox(height: 22),
        const SectionTitle('حلاقك المفضل'),
        BrandCard(
          child: Row(
            children: [
              _Avatar(text: barber.initial),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(barber.name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kSilver)),
                    const SizedBox(height: 2),
                    Text(barber.specialty, style: const TextStyle(fontSize: 12, color: kMuted)),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.star, size: 14, color: kGold),
                      const SizedBox(width: 4),
                      Text('${barber.rating}', style: const TextStyle(fontSize: 12, color: kSilver)),
                    ]),
                    const SizedBox(height: 4),
                    Text('ملاحظتك: ${store.me.cutNote}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: kMuted, height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const PoleStripe(height: 5),
        const SizedBox(height: 10),
        const Center(
          child: Text('تخ تخ · كل خميس وجمعة من 12 الضهر',
              style: TextStyle(fontSize: 11, color: kMuted)),
        ),
      ],
    );
  }

  void _barberSheet(BuildContext context, Barber barber) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: kLine, borderRadius: BorderRadius.circular(4))),
            ),
            const SizedBox(height: 18),
            Row(children: [
              Container(
                width: 52, height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.14), shape: BoxShape.circle,
                  border: Border.all(color: kGold.withValues(alpha: 0.5)),
                ),
                child: Text(barber.initial,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kGold)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(barber.name,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kSilver)),
                  const SizedBox(height: 2),
                  Text(barber.specialty, style: const TextStyle(fontSize: 12, color: kMuted)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.star, size: 13, color: kGold),
                    const SizedBox(width: 4),
                    Text('${barber.rating}', style: const TextStyle(fontSize: 12, color: kSilver)),
                    const SizedBox(width: 10),
                    Text('كرسي ${barber.chair}', style: const TextStyle(fontSize: 11, color: kMuted)),
                  ]),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: kSurface2, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Icon(Icons.notes, size: 15, color: kMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('ملاحظتك عنده: ${store.me.cutNote}',
                      style: const TextStyle(fontSize: 12, color: kSilver, height: 1.6)),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            GoldButton(
              label: 'احجز مع ${barber.name.split(' ').first}',
              icon: Icons.event_available,
              onTap: () {
                Navigator.pop(sheetContext);
                onBookWithBarber(barber.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  static String _ago(DateTime? d) {
    if (d == null) return '—';
    final days = DateTime.now().difference(d).inDays;
    if (days <= 0) return 'النهاردة';
    if (days == 1) return 'امبارح';
    return '$days يوم';
  }
}

class _NextCard extends StatelessWidget {
  final Booking booking;
  final AppStore store;
  const _NextCard({required this.booking, required this.store});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kGreenCard, kGreen],
          begin: Alignment.topRight, end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kCopper.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.event_available, size: 16, color: kCopper),
              const SizedBox(width: 6),
              const Flexible(
                child: Text('ميعادك الجاي', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: kCopper, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Chip3(booking.status == 'upcoming' ? 'محجوز' : booking.status, color: kCream),
            ],
          ),
          const SizedBox(height: 10),
          Text('${dateLabel(booking.start)} — ${timeLabel(booking.start)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kCream)),
          const SizedBox(height: 4),
          Text('${booking.serviceName} · ${booking.barberName} · ${booking.price} ج',
              style: const TextStyle(fontSize: 13, color: kCream, height: 1.6)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: kSurface2,
                      title: const Text('إلغاء الميعاد؟', style: TextStyle(color: kSilver, fontSize: 16)),
                      content: const Text('هيتشال من مواعيدك، وتقدر تحجز تاني في أي وقت.',
                          style: TextStyle(color: kMuted, fontSize: 13, height: 1.6)),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('رجوع')),
                        TextButton(
                          onPressed: () {
                            store.cancelBooking(booking.id);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text('اتلغى الميعاد، والكرسي رجع فاضي.'),
                            ));
                          },
                          child: const Text('إلغاء الميعاد', style: TextStyle(color: kRed)),
                        ),
                      ],
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kCream,
                    side: BorderSide(color: kCream.withValues(alpha: 0.35)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('إلغاء', style: TextStyle(fontSize: 13, fontFamily: 'Tajawal')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoBookingCard extends StatelessWidget {
  final VoidCallback onBook;
  const _NoBookingCard({required this.onBook});
  @override
  Widget build(BuildContext context) {
    return BrandCard(
      border: kLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('مفيش ميعاد محجوز',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kSilver)),
          const SizedBox(height: 4),
          const Text('اختار حلاق والوقت اللي يناسبك، والكرسي يبقى باسمك.',
              style: TextStyle(fontSize: 12, color: kMuted, height: 1.6)),
          const SizedBox(height: 12),
          GhostButton(label: 'شوف الأوقات الفاضية', icon: Icons.schedule, onTap: onBook),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    return BrandCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kSilver)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, color: kMuted)),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Tile({super.key, required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return BrandCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: kGold),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kSilver)),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String text;
  const _Avatar({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46, height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: kGold.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(color: kGold.withValues(alpha: 0.5)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kGold)),
    );
  }
}
