import 'package:material_ui/material_ui.dart';
import '../store.dart';
import '../theme.dart';
import '../models.dart';

class StampsGrid extends StatelessWidget {
  final int count;
  final double size;
  const StampsGrid({super.key, required this.count, this.size = 30});

  Widget _stamp(int i) {
    final filled = i < count;
    final isReward = i == 9;
    return Container(
      width: size, height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? kGold : Colors.transparent,
        border: Border.all(
          color: filled ? kGold : (isReward ? kCopper.withValues(alpha: 0.8) : kLine),
          width: 1.4,
        ),
      ),
      child: Icon(
        isReward ? Icons.card_giftcard : (filled ? Icons.check : Icons.content_cut),
        size: size * 0.45,
        color: filled ? kBg : (isReward ? kCopper : kMuted.withValues(alpha: 0.5)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < 5; i++) ...[
              _stamp(i),
              if (i < 4) const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 5; i < 10; i++) ...[
              _stamp(i),
              if (i < 9) const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );
  }
}

class LoyaltyScreen extends StatelessWidget {
  final AppStore store;
  final bool embedded;
  const LoyaltyScreen({super.key, required this.store, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (!embedded) const SizedBox(height: 4),
        const Text('كارت الأختام',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kSilver)),
        const SizedBox(height: 4),
        const Text('كل زيارة بتتختم. عاشر ختم = حلاقة شعر علينا.',
            style: TextStyle(fontSize: 12, color: kMuted)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF221D0F), Color(0xFF161513)],
                begin: Alignment.topRight, end: Alignment.bottomLeft),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: kGold.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.style, size: 18, color: kGold),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text('تخ تخ — كارت الزبون', maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: kGold, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('${store.stamps} / 10',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kSilver)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              StampsGrid(count: store.stamps, size: 32),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: kBg.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(store.rewardReady ? Icons.card_giftcard : Icons.hourglass_bottom,
                        size: 15, color: kCopper),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        store.stamps >= 10
                            ? 'الكارت كامل — اطلب مكافأتك من الكاشير في الزيارة الجاية.'
                            : 'فاضل ${store.stampsToNext} ${store.stampsToNext == 1 ? "ختم" : "أختام"} على الحلاقة المجانية.',
                        style: const TextStyle(fontSize: 12, color: kCream, height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: _Box(value: '${store.visitCount}', label: 'زيارة')),
            const SizedBox(width: 10),
            Expanded(child: _Box(value: '${store.totalSpent} ج', label: 'إجمالي')),
            const SizedBox(width: 10),
            Expanded(child: _Box(value: store.rewardReady ? 'قريب' : '—', label: 'المكافأة')),
          ],
        ),
        const SizedBox(height: 22),
        const SectionTitle('سجل الأختام'),
        ...store.visits.map((v) => _VisitRow(v: v)),
        const SizedBox(height: 16),
        BrandCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(Icons.info_outline, size: 15, color: kMuted),
                SizedBox(width: 6),
                Text('شروط الكارت', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kSilver)),
              ]),
              const SizedBox(height: 8),
              Text(
                'الختم بيتحسب على الزيارة المدفوعة. الحلاقة المجانية مش بتتحسب ختم جديد. '
                'الكارت بيشتغل على رقم الموبايل بتاعك، ولو غيّرت الرقم قول للكاشير.',
                style: TextStyle(fontSize: 11.5, color: kMuted.withValues(alpha: 0.95), height: 1.8),
              ),
            ],
          ),
        ),
      ],
    );

    if (embedded) return body;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('كارت الأختام')),
      body: SafeArea(child: body),
    );
  }
}

class _Box extends StatelessWidget {
  final String value;
  final String label;
  const _Box({required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    return BrandCard(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(children: [
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kSilver)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: kMuted)),
      ]),
    );
  }
}

class _VisitRow extends StatelessWidget {
  final Visit v;
  const _VisitRow({required this.v});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BrandCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 30, height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: kGold.withValues(alpha: 0.14), shape: BoxShape.circle),
              child: const Icon(Icons.check, size: 15, color: kGold),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.services.join(' + '),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kSilver)),
                  Text('${shortDate(v.at)} · ${v.barberName}',
                      style: const TextStyle(fontSize: 11, color: kMuted)),
                ],
              ),
            ),
            Text('+1', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: kGold)),
          ],
        ),
      ),
    );
  }
}
