import 'package:material_ui/material_ui.dart';
import '../store.dart';
import '../theme.dart';
import '../models.dart';

class VisitsScreen extends StatelessWidget {
  final AppStore store;
  const VisitsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final visits = store.visits;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('زياراتي')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            BrandCard(
              child: Row(children: [
                Expanded(child: _cell('${visits.length}', 'زيارة')),
                Container(width: 1, height: 34, color: kLine),
                Expanded(child: _cell('${store.totalSpent} ج', 'إجمالي')),
                Container(width: 1, height: 34, color: kLine),
                Expanded(child: _cell(store.lastVisit == null ? '—' : '${DateTime.now().difference(store.lastVisit!).inDays} يوم', 'آخر زيارة')),
              ]),
            ),
            const SizedBox(height: 18),
            const SectionTitle('كل الزيارات'),
            ...visits.map((v) => _VisitTile(v: v)),
            const SizedBox(height: 12),
            const Text('الزيارات دي جاية من فواتير المحل. لو في زيارة ناقصة، قول للكاشير يتأكد من رقمك.',
                style: TextStyle(fontSize: 10.5, color: kMuted, height: 1.7)),
          ],
        ),
      ),
    );
  }

  Widget _cell(String v, String l) => Column(children: [
    Text(v, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kSilver)),
    const SizedBox(height: 2),
    Text(l, style: const TextStyle(fontSize: 10, color: kMuted)),
  ]);
}

class _VisitTile extends StatelessWidget {
  final Visit v;
  const _VisitTile({required this.v});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BrandCard(
        onTap: () => _sheet(context),
        padding: const EdgeInsets.all(13),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: kGold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kGold.withValues(alpha: 0.3)),
            ),
            child: Text('${v.at.day}',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kGold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.services.join(' + '),
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: kSilver)),
              const SizedBox(height: 2),
              Text('${v.barberName} · ${shortDate(v.at)} · ${timeLabel(v.at)}',
                  style: const TextStyle(fontSize: 10.5, color: kMuted)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${v.paid} ج', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: kGold)),
            const SizedBox(height: 2),
            Text('+1 ختم', style: const TextStyle(fontSize: 10, color: kMuted)),
          ]),
        ]),
      ),
    );
  }

  void _sheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(color: kLine, borderRadius: BorderRadius.circular(4))),
          Text(shortDate(v.at), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kSilver)),
          const SizedBox(height: 12),
          _row('الحلاق', v.barberName),
          _row('الخدمات', v.services.join(' + ')),
          _row('المدفوع', '${v.paid} ج'),
          _row('الختم', '+1 ختم على الكارت'),
          const SizedBox(height: 14),
          GhostButton(label: 'اقفل', onTap: () => Navigator.pop(context)),
        ]),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Text(k, style: const TextStyle(fontSize: 12, color: kMuted)),
      const Spacer(),
      Flexible(child: Text(v, textAlign: TextAlign.left,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: kSilver))),
    ]),
  );
}
