import 'package:material_ui/material_ui.dart';
import '../store.dart';
import '../theme.dart';
import '../models.dart';

class BookingsScreen extends StatelessWidget {
  final AppStore store;
  final bool embedded;
  final VoidCallback? onBook;
  const BookingsScreen({super.key, required this.store, this.embedded = false, this.onBook});

  @override
  Widget build(BuildContext context) {
    final up = store.upcoming;
    final past = store.pastBookings;
    final body = ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const Text('مواعيدي', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kSilver)),
        const SizedBox(height: 4),
        const Text('كل اللي محجوز جاي، واللي فات.',
            style: TextStyle(fontSize: 12, color: kMuted)),
        const SizedBox(height: 16),
        if (up.isEmpty)
          BrandCard(
            child: Column(children: [
              const Icon(Icons.event_busy, size: 30, color: kMuted),
              const SizedBox(height: 8),
              const Text('مفيش ميعاد جاي', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kSilver)),
              const SizedBox(height: 4),
              const Text('اختار حلاق ووقت، والكرسي يبقى باسمك.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: kMuted, height: 1.6)),
              const SizedBox(height: 12),
              GhostButton(label: 'احجز كرسي', icon: Icons.event_available, onTap: onBook),
            ]),
          )
        else ...[
          const SectionTitle('الجاي'),
          ...up.map((b) => _UpcomingCard(store: store, booking: b)),
        ],
        if (past.isNotEmpty) ...[
          const SizedBox(height: 18),
          const SectionTitle('فوات'),
          ...past.map((b) => _PastRow(b: b)),
        ],
        if (up.isNotEmpty) ...[
          const SizedBox(height: 16),
          GoldButton(label: 'احجز ميعاد تاني', icon: Icons.add, onTap: onBook),
        ],
      ],
    );
    if (embedded) return body;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('مواعيدي')),
      body: SafeArea(child: body),
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  final AppStore store;
  final Booking booking;
  const _UpcomingCard({required this.store, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kGreenCard, kGreen],
              begin: Alignment.topRight, end: Alignment.bottomLeft),
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: kCopper.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.event_available, size: 15, color: kCopper),
              const SizedBox(width: 6),
              Flexible(
                child: Text(dateLabel(booking.start),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: kCream)),
              ),
              const SizedBox(width: 8),
              Text(timeLabel(booking.start),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kCream)),
            ]),
            const SizedBox(height: 8),
            Text('${booking.serviceName} · ${booking.minutes} دقيقة · ${booking.price} ج',
                style: const TextStyle(fontSize: 12, color: kCream, height: 1.6)),
            Row(children: [
              Flexible(
                child: Text('مع ${booking.barberName}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: kCream.withValues(alpha: 0.8))),
              ),
              const SizedBox(width: 8),
              Text('رقم الحجز ${booking.ref}',
                  style: TextStyle(fontSize: 11, color: kCream.withValues(alpha: 0.65))),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmCancel(context),
                  icon: const Icon(Icons.close, size: 15),
                  label: const Text('إلغاء', style: TextStyle(fontSize: 12.5, fontFamily: 'Tajawal')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kCream,
                    side: BorderSide(color: kCream.withValues(alpha: 0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kSurface2,
        title: const Text('إلغاء الميعاد؟', style: TextStyle(color: kSilver, fontSize: 16)),
        content: const Text('الكرسي هيتفضى لحد تاني. تقدر تحجز في أي وقت تاني.',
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
    );
  }
}

class _PastRow extends StatelessWidget {
  final Booking b;
  const _PastRow({required this.b});
  @override
  Widget build(BuildContext context) {
    final cancelled = b.status == 'cancelled';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BrandCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(children: [
          Icon(cancelled ? Icons.event_busy : Icons.check_circle_outline,
              size: 16, color: cancelled ? kRed : kMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${b.serviceName} · ${b.barberName}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kSilver)),
              Text('${shortDate(b.start)} · ${timeLabel(b.start)}',
                  style: const TextStyle(fontSize: 11, color: kMuted)),
            ]),
          ),
          if (cancelled) const Chip3('ملغي', color: kRed),
        ]),
      ),
    );
  }
}
