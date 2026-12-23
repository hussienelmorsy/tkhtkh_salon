import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../store.dart';
import '../theme.dart';

class ProfileScreen extends StatelessWidget {
  final AppStore store;
  final bool embedded;
  const ProfileScreen({super.key, required this.store, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final me = store.me;
    final barber = store.barbers.firstWhere((b) => b.id == me.barberId, orElse: () => store.barbers.first);
    final body = ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const Text('حسابي', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kSilver)),
        const SizedBox(height: 16),
        BrandCard(
          child: Row(children: [
            Container(
              width: 54, height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: kGold.withValues(alpha: 0.14), shape: BoxShape.circle,
                border: Border.all(color: kGold.withValues(alpha: 0.45)),
              ),
              child: Text(me.name.substring(0, 1),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kGold)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(me.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kSilver)),
                const SizedBox(height: 2),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(me.phone, style: const TextStyle(fontSize: 12, color: kMuted)),
                ),
                const SizedBox(height: 6),
                Chip3(me.since.isEmpty ? 'زبون' : me.since, color: kCopper, icon: Icons.verified_outlined),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        BrandCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            _row(Icons.content_cut, 'حلاقك المفضل', barber.name),
            _divider(),
            _row(Icons.notes, 'ملاحظة القص', me.cutNote),
            _divider(),
            _row(Icons.cake_outlined, 'عيد ميلادك', me.birthMonth == 0 ? 'مش مسجل' : '${me.birthDay} ${kMonthNames[me.birthMonth - 1]}'),
            _divider(),
            _row(Icons.style_outlined, 'أختامك', '${store.stamps} من 10'),
          ]),
        ),
        const SizedBox(height: 14),
        BrandCard(
          onTap: () => _openShopPage(context),
          child: Row(children: [
            const Icon(Icons.storefront_outlined, size: 17, color: kGold),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('صفحة المحل', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kSilver)),
                Text('العروض والصور وأوقات العمل على إنستجرام',
                    style: TextStyle(fontSize: 10.5, color: kMuted, height: 1.6)),
              ]),
            ),
            const Icon(Icons.open_in_new, size: 15, color: kMuted),
          ]),
        ),
        const SizedBox(height: 14),
        BrandCard(
          color: kSurface,
          child: Row(children: [
            const Icon(Icons.notifications_active_outlined, size: 17, color: kGold),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('تذكير الميعاد', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kSilver)),
                Text('هنبعتلك رسالة قبل ميعادك. في النسخة الحقيقية بتتظبط من هنا.',
                    style: TextStyle(fontSize: 10.5, color: kMuted, height: 1.6)),
              ]),
            ),
            const Chip3('قريبًا', color: kMuted, icon: Icons.schedule),
          ]),
        ),
        const SizedBox(height: 14),
        BrandCard(
          color: const Color(0xFF151311),
          border: kCopper.withValues(alpha: 0.3),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.science_outlined, size: 15, color: kCopper),
              const SizedBox(width: 6),
              const Text('نسخة تجريبية', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: kCopper)),
            ]),
            const SizedBox(height: 6),
            const Text('البيانات هنا تجريبية وبتتخزن على الجهاز بس. مفيش اتصال بحساب جوجل ولا بقاعدة بيانات المحل، ومفيش زبون حقيقي بيقدر يدخل لسه.',
                style: TextStyle(fontSize: 11, color: kMuted, height: 1.7)),
          ]),
        ),
        const SizedBox(height: 18),
        GhostButton(
          label: 'تسجيل الخروج',
          icon: Icons.logout,
          onTap: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: kSurface2,
              title: const Text('خروج؟', style: TextStyle(color: kSilver, fontSize: 16)),
              content: const Text('هترجع لشاشة الدخول.', style: TextStyle(color: kMuted, fontSize: 13)),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('رجوع')),
                TextButton(
                  onPressed: () { Navigator.pop(context); store.signOut(); },
                  child: const Text('خروج', style: TextStyle(color: kRed)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Center(child: Text('تخ تخ · تطبيق الزبون · نسخة 0.1',
            style: TextStyle(fontSize: 10, color: kMuted))),
      ],
    );
    if (embedded) return body;
    return Scaffold(backgroundColor: kBg, appBar: AppBar(title: const Text('حسابي')), body: SafeArea(child: body));
  }

  Future<void> _openShopPage(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(
      Uri.parse('https://www.instagram.com/tkhtkh.salon'),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) {
      messenger.showSnackBar(const SnackBar(content: Text('مش قادر يفتح الصفحة على الجهاز ده.')));
    }
  }

  Widget _row(IconData icon, String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    child: Row(children: [
      Icon(icon, size: 16, color: kMuted),
      const SizedBox(width: 10),
      Text(k, style: const TextStyle(fontSize: 12.5, color: kMuted)),
      const Spacer(),
      Flexible(child: Text(v, textAlign: TextAlign.left,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: kSilver))),
    ]),
  );

  Widget _divider() => Container(height: 1, color: kLine);
}
