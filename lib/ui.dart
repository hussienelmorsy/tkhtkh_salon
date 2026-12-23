import 'package:flutter/material.dart';
import 'models.dart';
import 'store.dart';
import 'accounts.dart';
import 'messages.dart';
import 'services.dart';
import 'team.dart';
import 'backup.dart';
import 'receipt.dart';

const kBg = Color(0xFF0B0B0C);
const kSurface = Color(0xFF161617);
const kSilver = Color(0xFFE6E7E9);
const kMuted = Color(0xFF8A8F8C);
const kGold = Color(0xFFC9A227);

String money(num v) {
  final s = v.toStringAsFixed(v % 1 == 0 ? 0 : 2);
  return '$s ج';
}

String dstr(DateTime d) => '${d.day}/${d.month}/${d.year}';

String hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

class OpenChip extends StatelessWidget {
  final String text;
  const OpenChip(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: kGold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: kGold.withValues(alpha: 0.45)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.help_outline, size: 14, color: kGold),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: const TextStyle(fontSize: 11, color: kGold, height: 1.4))),
        ]),
      );
}

class Card0 extends StatelessWidget {
  final Widget child;
  final EdgeInsets pad;
  const Card0({super.key, required this.child, this.pad = const EdgeInsets.all(16)});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: pad,
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: child,
      );
}

class Section extends StatelessWidget {
  final String title;
  final Widget child;
  const Section({super.key, required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 4),
          child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kSilver)),
        ),
        child,
      ]);
}

/// اختيار من قائمة في شيت من تحت. أسهل من قائمة منسدلة واسعة على الموبايل
/// وبتخلي اللي مكتوب واضح مش مقصوص.
Future<T?> pickFrom<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) label,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: kSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 4),
          child: Row(children: [
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const Spacer(),
            IconButton(
              onPressed: () => Navigator.pop(ctx),
              icon: const Icon(Icons.close, size: 18, color: kMuted)),
          ]),
        ),
        if (items.isEmpty)
          const Padding(padding: EdgeInsets.all(20), child: Text('مفيش حاجة تختارها', style: TextStyle(color: kMuted)))
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 420),
            child: ListView(shrinkWrap: true, children: [
              for (final it in items)
                ListTile(
                  title: Text(label(it), style: const TextStyle(fontSize: 14)),
                  trailing: it == selected ? const Icon(Icons.check, size: 18, color: kGold) : null,
                  onTap: () => Navigator.pop(ctx, it),
                ),
            ]),
          ),
      ]),
    ),
  );
}

/// خانة بتفتح [pickFrom] بدل القائمة المنسدلة.
class FieldButton extends StatelessWidget {
  final String label;
  final String? value;
  final String hint;
  final VoidCallback? onTap;
  const FieldButton({super.key, required this.label, required this.value, required this.hint, this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Row(children: [
            Text('$label: ', style: const TextStyle(fontSize: 12, color: kMuted)),
            Expanded(
              child: Text(
                value ?? hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: value == null ? kMuted : kSilver,
                  fontWeight: value == null ? FontWeight.w400 : FontWeight.w600),
              ),
            ),
            const Icon(Icons.expand_more, size: 18, color: kMuted),
          ]),
        ),
      );
}

class BarberPole extends StatelessWidget {
  const BarberPole({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 6,
        width: double.infinity,
        child: Row(children: [
          for (var i = 0; i < 40; i++)
            Expanded(child: Transform.rotate(
              angle: -0.6,
              child: Container(height: 12, color: i.isEven ? kGold : (i % 4 == 1 ? kSilver : kSurface)),
            )),
        ]),
      );
}

class LockScreen extends StatefulWidget {
  final AppStore store;
  const LockScreen({super.key, required this.store});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String pin = '';
  String? err;

  void _tap(String d) {
    if (pin.length >= 4) return;
    setState(() { pin += d; err = null; });
    if (pin.length == 4) {
      final r = widget.store.login(pin);
      if (r == null) {
        setState(() { err = 'الرقم غلط'; pin = ''; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset('assets/logo.png', width: 112, height: 112, fit: BoxFit.cover),
            ),
            const SizedBox(height: 10),
            const Text('تخ تخ', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 2)),
            const Text('ادخل بالرقم السري', style: TextStyle(color: kMuted, fontSize: 13)),
            const SizedBox(height: 24),
            const BarberPole(),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < 4; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: 16, height: 16,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: i < pin.length ? kGold : Colors.transparent,
                    border: Border.all(color: i < pin.length ? kGold : kMuted.withValues(alpha: 0.6))),
                ),
            ]),
            if (err != null) Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(err!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
            ),
            const SizedBox(height: 20),
            Wrap(alignment: WrapAlignment.center, spacing: 14, runSpacing: 14, children: [
              for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                _key(d, () => _tap(d)),
              _key('C', () => setState(() { pin = ''; err = null; }), muted: true),
              _key('0', () => _tap('0')),
              _key('⌫', () => setState(() { if (pin.isNotEmpty) pin = pin.substring(0, pin.length - 1); }), muted: true),
            ]),
            const SizedBox(height: 24),
            const Text('أرقام الدخول التجريبية: كاشير 1111 · مالك 3333 · حلاقين 1001–1005',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: kMuted, height: 1.6)),
            const Text('بتتغير من شاشة إعدادات المالك.',
                style: TextStyle(fontSize: 11, color: kMuted)),
          ]),
        ),
      ))),
    );
  }

  Widget _key(String label, VoidCallback onTap, {bool muted = false}) => SizedBox(
        width: 76, height: 62,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: muted ? kMuted : kSilver,
            backgroundColor: kSurface,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          onPressed: onTap,
          child: Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        ),
      );
}

/// دخول الأجهزة في وضع السحابة: كود الموظف + رقمه السري.
/// الدور والصلاحيات جايين من قاعدة البيانات، فالجهاز نفسه مش بيعرف يفتح شاشات مش من حقه.
class CloudLoginScreen extends StatefulWidget {
  final AppStore store;
  const CloudLoginScreen({super.key, required this.store});
  @override
  State<CloudLoginScreen> createState() => _CloudLoginScreenState();
}

class _CloudLoginScreenState extends State<CloudLoginScreen> {
  final id = TextEditingController();      // إيميل أو كود
  final pin = TextEditingController();     // باسورد أو رقم سري
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  String? err;
  bool busy = false;
  bool? firstRun; // مفيش إعداد صالون لسه: بنعمل حساب المدير

  @override
  void initState() {
    super.initState();
    widget.store.cloud?.shopExists().then((open) {
      if (mounted) setState(() => firstRun = !open);
    }).catchError((_) {
      if (mounted) setState(() => firstRun = false);
    });
  }

  Future<void> _bootstrap() async {
    setState(() { busy = true; err = null; });
    final mail = email.text.trim().toLowerCase();
    final pwd = pass.text;
    if (name.text.trim().isEmpty || !mail.contains('@') || pwd.length < 6) {
      setState(() { busy = false; err = 'اكتب الاسم وإيميل صحيح وباسورد 6 حروف على الأقل'; });
      return;
    }
    final e = await widget.store.createFirstOwner(
      email: mail, password: pwd, name: name.text.trim());
    if (!mounted) return;
    setState(() { busy = false; err = e; });
  }

  Future<void> _go() async {
    setState(() { busy = true; err = null; });
    final e = await widget.store.loginCloud(id.text, pin.text);
    if (!mounted) return;
    setState(() { busy = false; err = e; pin.text = ''; });
  }

  Future<void> _acceptInvite() async {
    final code = TextEditingController();
    final mail = TextEditingController();
    final p1 = TextEditingController();
    var err2 = '';
    var busy2 = false;
    await showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setS) => AlertDialog(
      backgroundColor: kSurface,
      title: const Text('عندي دعوة من المدير'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('اكتب كود الدعوة اللي المدير بعتهولك، وإيميلك بالظبط، والباسورد اللي تحبه.',
            style: TextStyle(fontSize: 12, color: kMuted, height: 1.6)),
        const SizedBox(height: 10),
        TextField(controller: code, textDirection: TextDirection.ltr,
          decoration: const InputDecoration(labelText: 'كود الدعوة', hintText: 'abc234')),
        const SizedBox(height: 8),
        TextField(controller: mail, textDirection: TextDirection.ltr, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'إيميلك')),
        const SizedBox(height: 8),
        TextField(controller: p1, obscureText: true,
          decoration: const InputDecoration(labelText: 'الباسورد اللي تختاره', helperText: '6 حروف أو أرقام على الأقل')),
        if (err2.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8),
          child: Text(err2, style: const TextStyle(fontSize: 12, color: Colors.redAccent))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: busy2 ? null : () async {
            if (code.text.trim().isEmpty || !mail.text.contains('@') || p1.text.length < 6) {
              setS(() => err2 = 'كمّل الكود والإيميل وباسورد 6 حروف على الأقل'); return;
            }
            setS(() { busy2 = true; err2 = ''; });
            try {
              await widget.store.cloud!.acceptInvite(
                code: code.text, email: mail.text, password: p1.text);
              final e = await widget.store.loginCloud(mail.text, p1.text);
              if (!context.mounted) return;
              Navigator.pop(context);
              if (e != null) setState(() => err = e);
            } catch (e) {
              final msg = '$e';
              setS(() {
                busy2 = false;
                err2 = msg.contains('email-already-in-use')
                    ? 'الإيميل ده عليه حساب بالفعل. ادخل بيه من الشاشة الأولى.'
                    : (msg.contains('weak-password')
                        ? 'الباسورد ضعيف، خليه 6 حروف على الأقل.'
                        : (msg.contains('permission-denied')
                            ? 'مقدرناش نقرا الدعوة. اتأكد إن الإيميل هو نفسه اللي المدير كتبه.'
                            : 'مش اتعمل: $e'));
              });
            }
          },
          child: const Text('افتح حسابي'),
        ),
      ],
    )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset('assets/logo.png', width: 96, height: 96, fit: BoxFit.cover),
            ),
            const SizedBox(height: 10),
            const Text('تخ تخ', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 2)),
            Text(firstRun == true ? 'أول تشغيل: حساب المدير' : 'دخول متصل',
                style: const TextStyle(color: kMuted, fontSize: 13)),
            const SizedBox(height: 20),
            const BarberPole(),
            const SizedBox(height: 20),
            Card0(child: Column(children: [
              if (firstRun == true) ...[
                TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم المدير')),
                const SizedBox(height: 10),
                TextField(controller: email, textDirection: TextDirection.ltr, keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'الإيميل', hintText: 'name@example.com')),
                const SizedBox(height: 10),
                TextField(controller: pass, obscureText: true,
                  decoration: const InputDecoration(labelText: 'الباسورد', helperText: '6 حروف أو أرقام على الأقل')),
              ] else ...[
                TextField(
                  controller: id,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'الإيميل', hintText: 'name@example.com'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pin,
                  obscureText: true,
                  onSubmitted: (_) => _go(),
                  decoration: const InputDecoration(labelText: 'الباسورد'),
                ),
              ],
              if (err != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(err!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
              ),
              const SizedBox(height: 14),
              SizedBox(width: double.infinity, child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kGold, foregroundColor: kBg,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: busy ? null : (firstRun == true ? _bootstrap : _go),
                child: busy
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: kBg))
                    : Text(firstRun == true ? 'أنشئ حساب المدير وادخل' : 'دخول'),
              )),
            ])),
            const SizedBox(height: 12),
            if (firstRun != true)
              TextButton(
                onPressed: _acceptInvite,
                child: const Text('عندي دعوة من المدير', style: TextStyle(fontSize: 12, color: kGold)),
              ),
            if (firstRun != true)
              TextButton(
                onPressed: () => setState(() { firstRun = true; err = null; }),
                child: const Text('أول تشغيل على القاعدة دي؟ إنشاء حساب المدير',
                    style: TextStyle(fontSize: 11, color: kMuted)),
              ),
            TextButton.icon(
              onPressed: () => widget.store.useLocalMode(),
              icon: const Icon(Icons.storage_outlined, size: 16, color: kMuted),
              label: const Text('الدخول محليًا (من غير مزامنة)',
                  style: TextStyle(fontSize: 12, color: kMuted)),
            ),
            const SizedBox(height: 6),
            Text(firstRun == true
                    ? 'دي أول مرة على القاعدة دي. الحساب ده بيبقى حساب المدير، وبعده بيدعو الفريق من شاشة الفريق.'
                    : 'كل واحد بيدخل بإيميله والباسورد اللي اختاره. الحسابات القديمة بالكود والرقم السري لسه شغالة.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: kMuted, height: 1.6)),
          ]),
        ),
      ))),
    );
  }
}

/// اختيار الزبون بالبحث: الكاشير بيكتب جزء من الرقم أو الاسم،
/// والنتايج بتظهر بالاسم والرقم والختمات، ولو مفيش حد بيقدر يضيفه على طول.
class CustomerSearch extends StatefulWidget {
  final AppStore store;
  final String? selectedId;
  final ValueChanged<String?> onPick;
  const CustomerSearch({super.key, required this.store, required this.selectedId, required this.onPick});
  @override
  State<CustomerSearch> createState() => _CustomerSearchState();
}

class _CustomerSearchState extends State<CustomerSearch> {
  final q = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final c = widget.selectedId == null ? null : s.customerOrNull(widget.selectedId!);
    if (c != null) {
      return Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kSilver)),
          const SizedBox(height: 2),
          Text('${c.phone} · ${c.stamps} ختم', style: const TextStyle(fontSize: 12, color: kMuted)),
        ])),
        TextButton(
          onPressed: () { q.clear(); widget.onPick(null); },
          child: const Text('تغيير', style: TextStyle(fontSize: 12, color: kGold)),
        ),
      ]);
    }
    final t = q.text.trim();
    final matches = t.isEmpty
        ? <Customer>[]
        : s.customers.where((x) => x.phone.contains(t) || x.name.contains(t)).take(6).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(
        controller: q,
        onChanged: (_) => setState(() {}),
        keyboardType: TextInputType.text,
        decoration: const InputDecoration(
          labelText: 'دوّر على الزبون',
          hintText: 'اكتب جزء من الرقم أو الاسم',
          prefixIcon: Icon(Icons.search, size: 18, color: kMuted),
        ),
      ),
      if (t.isNotEmpty && matches.isEmpty)
        Padding(padding: const EdgeInsets.only(top: 8), child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: kGold, side: BorderSide(color: kGold.withValues(alpha: 0.4))),
          onPressed: () async {
            final id = await newCustomerDialog(context, s, prefillPhone: t);
            if (id != null) { q.clear(); widget.onPick(id); }
          },
          icon: const Icon(Icons.person_add_alt, size: 16),
          label: Text('مفيش زبون بالرقم ده · ضيف «$t»', style: const TextStyle(fontSize: 12)),
        )),
      for (final m in matches)
        InkWell(
          onTap: () { q.clear(); widget.onPick(m.id); },
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [
            const Icon(Icons.person_outline, size: 16, color: kMuted),
            const SizedBox(width: 8),
            Expanded(child: Text(m.name, style: const TextStyle(fontSize: 13, color: kSilver))),
            Text(m.phone, style: const TextStyle(fontSize: 12, color: kMuted)),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: kGold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
              child: Text('${m.stamps} ختم', style: const TextStyle(fontSize: 10, color: kGold)),
            ),
          ])),
        ),
      if (t.isEmpty)
        const Padding(padding: EdgeInsets.only(top: 6), child: Text(
          'اكتب جزء من رقم الموبايل أو الاسم، واختار الزبون من النتائج.',
          style: TextStyle(fontSize: 11, color: kMuted))),
    ]);
  }
}

class AppShell extends StatefulWidget {
  final AppStore store;
  final int initialTab;
  const AppShell({super.key, required this.store, this.initialTab = 0});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int i = widget.initialTab;
  String? startCustomer;
  bool startReward = false;
  int startToken = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    if (s.locked) return s.isCloud ? CloudLoginScreen(store: s) : LockScreen(store: s);
    if (s.role == Role.barber) return BarberHomeScreen(store: s);
    if (s.role == Role.worker) return WorkerHomeScreen(store: s);

    // الكاشير بيشوف الكاشير والمواعيد والمخزن والعميل بس.
    // كشف اليوم والتسوية والحسابات والنسب شاشات مالك، ومقفولة على الكاشير.
    final pages = <Widget>[
      CashierScreen(store: s, startCustomerId: startCustomer, startReward: startReward, startToken: startToken),
      if (s.canSeeReports) DaySheetScreen(store: s),
      BookingsScreen(store: s),
      if (s.isManager) AccountsScreen(store: s),
      if (s.isManager) BarbersScreen(store: s),
      if (s.isManager) ServicesScreen(store: s),
      if (!s.isManager) CashierStockScreen(store: s),
      CustomerScreen(store: s, onStartReward: (cid) => setState(() {
        startCustomer = cid; startReward = true; startToken++; i = 0;
      })),
    ];
    final dests = <NavigationDestination>[
      const NavigationDestination(icon: Icon(Icons.point_of_sale_outlined), label: 'الكاشير'),
      if (s.canSeeReports) const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'اليوم'),
      const NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'المواعيد'),
      if (s.isManager) const NavigationDestination(icon: Icon(Icons.payments_outlined), label: 'الحسابات'),
      if (s.isManager) const NavigationDestination(icon: Icon(Icons.content_cut), label: 'الحلاقين'),
      if (s.isManager) const NavigationDestination(icon: Icon(Icons.price_change_outlined), label: 'الخدمات'),
      if (!s.isManager) const NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'المخزن'),
      const NavigationDestination(icon: Icon(Icons.person_outline), label: 'العميل'),
    ];
    if (i >= pages.length) i = pages.length - 1;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(6),
          child: BarberPole(),
        ),
        title: Row(children: [
          const Text('تخ تخ', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: kGold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(s.role?.ar ?? '', style: const TextStyle(fontSize: 10, color: kGold)),
          ),
        ]),
        actions: [
          if (s.isOwner)
            IconButton(
              tooltip: 'رسائل',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MessagesScreen(store: s))),
              icon: const Icon(Icons.chat_bubble_outline, size: 18, color: kMuted),
            ),
          if (s.isManager)
            IconButton(
              tooltip: 'الفريق',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TeamScreen(store: s))),
              icon: const Icon(Icons.group_outlined, size: 18, color: kMuted),
            ),
          if (s.isOwner)
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SettingsScreen(store: s))),
              icon: const Icon(Icons.settings_outlined, size: 18, color: kMuted),
              label: const Text('إعدادات', style: TextStyle(color: kMuted, fontSize: 12)),
            ),
          IconButton(
            tooltip: 'خروج',
            onPressed: s.logout,
            icon: const Icon(Icons.lock_outline, size: 18, color: kMuted),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: pages[i],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: kSurface,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        indicatorColor: kGold.withValues(alpha: 0.18),
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => i = v),
        destinations: dests,
      ),
    );
  }
}

class CashierScreen extends StatefulWidget {
  final AppStore store;
  final String? startCustomerId;
  final bool startReward;
  final int startToken;
  const CashierScreen({
    super.key,
    required this.store,
    this.startCustomerId,
    this.startReward = false,
    this.startToken = 0,
  });
  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  String? customerId;
  final List<Map<String, dynamic>> items = [];
  Service? service;
  String? barberId;
  String? barber2Id;
  double share = 0.5;
  bool reward = false;
  int tip = 0;
  String? tipBarberId;
  String payment = 'كاش';
  double discountValue = 0;
  String discountKind = 'percent';
  String? fromTicket; // تذكرة واصلة من الحلاق، بتتقفل لما الفاتورة تتحفظ

  int get servicesTotal => items.fold<int>(0, (a, e) => a + (e['service'] as Service).price);

  @override
  void didUpdateWidget(covariant CashierScreen old) {
    super.didUpdateWidget(old);
    // جاي من زرار «الحلاقة المجانية» في شاشة العميل: نفس الزبون والمكافأة متحددة.
    if (widget.startToken != old.startToken && widget.startCustomerId != null) {
      setState(() {
        customerId = widget.startCustomerId;
        reward = widget.startReward;
      });
    }
  }

  int get discountAmount {
    if (discountValue <= 0) return 0;
    final raw = discountKind == 'percent'
        ? (servicesTotal * discountValue / 100).round()
        : discountValue.round();
    return widget.store.clampDiscount(raw, servicesTotal);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final total = (reward ? 0 : servicesTotal - discountAmount) + tip;
    return Stack(children: [
      ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 120), children: [
      ..._incoming(s),
      Section(title: 'الزبون', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CustomerSearch(
          store: s,
          selectedId: customerId,
          onPick: (v) => setState(() => customerId = v),
        ),
        if (customerId != null) _usualCut(s.customerOrNull(customerId!)),
      ]))),
      const SizedBox(height: 16),
      Section(title: 'الخدمة والحلاق', child: Card0(child: Column(children: [
        FieldButton(
          label: 'الخدمة',
          value: service == null ? null : '${service!.name} · ${money(service!.price)}',
          hint: 'اختار خدمة',
          onTap: () async {
            final v = await pickFrom<Service>(context, title: 'اختار خدمة',
              items: s.services, selected: service,
              label: (x) => '${x.name} · ${money(x.price)}');
            if (v != null && mounted) setState(() => service = v);
          }),
        const Divider(color: Color(0xFF26262A), height: 1),
        FieldButton(
          label: 'الحلاق',
          value: barberId == null ? null : '${s.barber(barberId!).name} · كرسي ${s.barber(barberId!).chair} · ${s.barber(barberId!).pctOn(DateTime.now()).toStringAsFixed(0)}%',
          hint: 'اختار الحلاق',
          onTap: () async {
            final v = await pickFrom<String>(context, title: 'اختار الحلاق',
              items: s.barbers.map((b) => b.id).toList(), selected: barberId,
              label: (id) {
                final b = s.barber(id);
                return '${b.name} · كرسي ${b.chair} · ${b.pctOn(DateTime.now()).toStringAsFixed(0)}%';
              });
            if (v != null && mounted) setState(() { barberId = v; if (barber2Id == v) barber2Id = null; });
          }),
        const Divider(color: Color(0xFF26262A), height: 1),
        FieldButton(
          label: 'حلاق تاني',
          value: barber2Id == null ? null : '${s.barber(barber2Id!).name} · كرسي ${s.barber(barber2Id!).chair}',
          hint: 'اختياري',
          onTap: () async {
            final v = await pickFrom<String>(context, title: 'حلاق تاني (اختياري)',
              items: s.barbers.where((b) => b.id != barberId).map((b) => b.id).toList(),
              selected: barber2Id,
              label: (id) => '${s.barber(id).name} · كرسي ${s.barber(id).chair}');
            if (!mounted) return;
            setState(() => barber2Id = v);
          }),
        if (barber2Id != null) Row(children: [
          Text('${(share * 100).round()}% / ${((1 - share) * 100).round()}%',
              style: const TextStyle(color: kGold, fontSize: 12)),
          Expanded(child: Slider(value: share, min: 0.1, max: 0.9, divisions: 8, activeColor: kGold,
            onChanged: (v) => setState(() => share = v))),
          Text('${s.barber(barberId!).name} / ${s.barber(barber2Id!).name}',
              style: const TextStyle(color: kMuted, fontSize: 10)),
        ]),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: (service == null || barberId == null) ? null : () {
            setState(() {
              items.add({'service': service, 'b1': barberId, 'b2': barber2Id, 'share': share});
              service = null; barberId = null; barber2Id = null;
            });
          },
          child: const Text('أضف للفاتورة'),
        )),
      ]))),
      const SizedBox(height: 16),
      Section(title: 'الفاتورة', child: Card0(child: Column(children: [
        if (fromTicket != null)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
            const Icon(Icons.content_paste_go, size: 14, color: kGold),
            const SizedBox(width: 6),
            const Expanded(child: Text('بنود جاهزة من الحلاق، راجعها وبس', style: TextStyle(fontSize: 11, color: kGold))),
            TextButton(
              onPressed: () => setState(() { fromTicket = null; }),
              child: const Text('افصلها', style: TextStyle(fontSize: 11, color: kMuted)),
            ),
          ])),
        if (items.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('مفيش بنود لسه', style: TextStyle(color: kMuted))),
        for (var i = 0; i < items.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text((items[i]['service'] as Service).name, style: const TextStyle(color: kSilver)),
            subtitle: Text(_barberNames(s, items[i]), style: const TextStyle(color: kMuted, fontSize: 12)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(money((items[i]['service'] as Service).price)),
              IconButton(icon: const Icon(Icons.close, size: 16, color: kMuted), onPressed: () => setState(() => items.removeAt(i))),
            ]),
          ),
        const Divider(color: Color(0xFF26262A)),
        Row(children: [
          const Text('إكرامية', style: TextStyle(color: kMuted)),
          const SizedBox(width: 12),
          Expanded(child: Slider(value: tip.toDouble(), max: 100, divisions: 20, activeColor: kGold,
            label: money(tip), onChanged: (v) => setState(() => tip = v.round()))),
          Text(money(tip)),
        ]),
        if (tip > 0)
          FieldButton(
            label: 'الإكرامية',
            value: tipBarberId == null ? null : s.barber(tipBarberId!).name,
            hint: 'الإكرامية لمين؟',
            onTap: () async {
              final v = await pickFrom<String>(context, title: 'الإكرامية لمين؟',
                items: s.barbers.map((b) => b.id).toList(), selected: tipBarberId,
                label: (id) => s.barber(id).name);
              if (v != null && mounted) setState(() => tipBarberId = v);
            }),
        const Padding(padding: EdgeInsets.only(top: 6), child: Text(
          'الإكرامية للحلاق صاحبها، ومش داخلة في أساس العمولة.',
          style: TextStyle(fontSize: 11, color: kMuted))),
        const Divider(color: Color(0xFF26262A)),
        Row(children: [
          const Text('خصم', style: TextStyle(color: kMuted)),
          const SizedBox(width: 10),
          Expanded(child: Text(
            s.canDiscount
                ? (discountAmount > 0
                    ? (discountKind == 'percent'
                        ? 'خصم ${discountValue.round()}% = ${money(discountAmount)}'
                            '${discountValue > s.maxDiscountPct ? ' (السقف ${s.maxDiscountPct}%)' : ''}'
                        : 'خصم ${money(discountAmount)}')
                    : 'مفيش خصم · أقصى ${s.maxDiscountPct}%')
                : 'الخصم متاح للكاشير والمالك في حدود سقف المالك',
            style: TextStyle(fontSize: 12, color: s.canDiscount ? kSilver : kMuted),
          )),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: s.canDiscount ? kGold : kMuted,
              side: BorderSide(color: (s.canDiscount ? kGold : kMuted).withValues(alpha: 0.4)),
            ),
            onPressed: s.canDiscount ? _discountDialog : null,
            child: const Text('خصم', style: TextStyle(fontSize: 12)),
          ),
          if (discountAmount > 0)
            IconButton(
              icon: const Icon(Icons.close, size: 16, color: kMuted),
              onPressed: () => setState(() { discountValue = 0; }),
            ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          const Text('الدفع', style: TextStyle(color: kMuted)),
          const SizedBox(width: 12),
          for (final p in paymentMethods)
            Padding(padding: const EdgeInsets.only(left: 6), child: ChoiceChip(
              label: Text(p, style: const TextStyle(fontSize: 11)),
              selected: payment == p,
              selectedColor: kGold.withValues(alpha: 0.25),
              backgroundColor: kSurface,
              onSelected: (_) => setState(() => payment = p),
            )),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('الإجمالي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(money(total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kGold)),
        ]),
        if (customerId != null && (s.customerOrNull(customerId!)?.stamps ?? 0) >= s.loyaltyTarget)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: reward,
            activeColor: kGold,
            title: const Text('دي زيارة الحلاقة المجانية', style: TextStyle(fontSize: 13)),
            subtitle: const Text('الكارت بيرجع صفر، والفاتورة بتبقى ببلاش، ومش بتاخد ختم',
                style: TextStyle(fontSize: 11, color: kMuted)),
            onChanged: (v) => setState(() => reward = v),
          ),
      ]))),
      ]),
      Positioned(left: 0, right: 0, bottom: 0, child: _saveBar(total)),
    ]);
  }

  /// شريط الحفظ ثابت تحت الشاشة، فمش محتاج تنزل لآخر الصفحة عشان تلاقيه.
  Widget _saveBar(int total) {
    final ready = items.isNotEmpty && customerId != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: const BoxDecoration(
        color: kSurface,
        border: Border(top: BorderSide(color: Color(0xFF26262A))),
      ),
      child: SafeArea(top: false, child: Row(children: [
        Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('الإجمالي', style: TextStyle(fontSize: 11, color: kMuted)),
          Text(money(total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kGold)),
        ]),
        const SizedBox(width: 14),
        Expanded(child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: kGold, foregroundColor: kBg,
            padding: const EdgeInsets.symmetric(vertical: 14)),
          onPressed: ready ? _save : null,
          child: Text(ready ? 'احفظ الفاتورة' : 'اختار زبون وخدمة الأول',
              style: const TextStyle(fontSize: 13)),
        )),
      ])),
    );
  }

  /// التذاكر اللي الحلاقين سجلوها ولسه محتاجة تحصيل.
  List<Widget> _incoming(AppStore s) {
    final open = s.openTickets;
    if (open.isEmpty) return const [];
    return [
      Section(title: 'واصل من الحلاق (${open.length})', child: Column(children: [
        for (final t in open)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: Card0(pad: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: kGold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
                child: Text(hhmm(t.at), style: const TextStyle(fontSize: 10, color: kGold)),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(s.customerOrNull(t.customerId)?.name ?? 'زبون',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kSilver))),
              Text(money(s.ticketTotal(t)), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kGold)),
            ]),
            const SizedBox(height: 4),
            Text('${s.ticketServices(t)} · ${s.ticketMinutes(t)} دقيقة', style: const TextStyle(fontSize: 12, color: kMuted)),
            Text('عمله: ${s.barber(t.barberId).name} · كرسي ${s.barber(t.barberId).chair}',
                style: const TextStyle(fontSize: 11, color: kMuted)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
                onPressed: () => _loadTicket(s, t),
                child: Text(fromTicket == t.id ? 'مفتوحة في الفاتورة' : 'حصّل عليها'),
              )),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: kMuted, side: BorderSide(color: kMuted.withValues(alpha: 0.4))),
                onPressed: () => s.dropTicket(t.id),
                child: const Text('شيلها', style: TextStyle(fontSize: 12)),
              ),
            ]),
          ]))),
      ])),
      const SizedBox(height: 16),
    ];
  }

  void _loadTicket(AppStore s, Ticket t) {
    setState(() {
      fromTicket = t.id;
      customerId = t.customerId;
      items.clear();
      for (final id in t.serviceIds) {
        final sv = s.serviceById(id);
        if (sv != null) items.add({'service': sv, 'b1': t.barberId, 'b2': null, 'share': 1.0});
      }
      discountValue = 0;
      tip = 0;
      tipBarberId = null;
    });
  }

  Widget _usualCut(Customer? c) {
    if (c == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(children: [
        const Icon(Icons.content_cut, size: 14, color: kGold),
        const SizedBox(width: 8),
        Expanded(child: Text('قصته المعتادة: ماكينة ${c.machine} · ${c.cutNote}', style: const TextStyle(fontSize: 12, color: kMuted))),
      ]),
    );
  }

  String _barberNames(AppStore s, Map<String, dynamic> it) {
    final b1 = s.barber(it['b1'] as String).name;
    final b2 = it['b2'] == null ? null : s.barber(it['b2'] as String).name;
    if (b2 == null) return b1;
    final sh = ((it['share'] as double) * 100).round();
    return '$b1 $sh% · $b2 ${100 - sh}%';
  }

  void _discountDialog() {
    final ctrl = TextEditingController(text: discountValue.round().toString());
    var kind = discountKind;
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setS) => AlertDialog(
      backgroundColor: kSurface,
      title: const Text('خصم على الفاتورة'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          for (final k in ['percent', 'amount'])
            Padding(padding: const EdgeInsets.only(left: 6), child: ChoiceChip(
              label: Text(k == 'percent' ? 'نسبة %' : 'مبلغ ج', style: const TextStyle(fontSize: 12)),
              selected: kind == k,
              selectedColor: kGold.withValues(alpha: 0.25),
              backgroundColor: kBg,
              onSelected: (_) => setS(() => kind = k),
            )),
        ]),
        TextField(controller: ctrl, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'القيمة')),
        const SizedBox(height: 8),
        Text('أقصى خصم مسموح: ${widget.store.maxDiscountPct}% من الفاتورة (بيحدده المالك)',
            style: const TextStyle(fontSize: 11, color: kMuted)),
        Text('اللي بيعمل الخصم: ${widget.store.role?.ar ?? ''}',
            style: const TextStyle(fontSize: 11, color: kMuted)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () {
            final v = double.tryParse(ctrl.text.trim()) ?? 0;
            setState(() { discountValue = v < 0 ? 0 : v; discountKind = kind; });
            Navigator.pop(context);
          }, child: const Text('احفظ')),
      ],
    )));
  }

  Future<void> _save() async {
    // حارس التحصيل المزدوج: التذكرة بتتقفل في القاعدة بترانزاكشن،
    // فلو جهازين فتحوا نفس التذكرة واحد بس اللي بيحصّل.
    if (fromTicket != null && widget.store.cloud != null) {
      final ticketId = fromTicket!;
      final ok = await widget.store.cloud!.claimTicket(ticketId, '');
      if (!ok) {
        await widget.store.markTicketCharged(ticketId);
        if (!mounted) return;
        setState(() { fromTicket = null; items.clear(); });
        showDialog(context: context, builder: (_) => AlertDialog(
          backgroundColor: kSurface,
          title: const Text('التذكرة دي اتحصّلت خلاص'),
          content: const Text('جهاز تاني حصّل نفس التذكرة قبل كده، فمش هتتحسب مرتين.',
              style: TextStyle(fontSize: 13)),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تمام'))],
        ));
        return;
      }
    }
    final payload = items.map((e) {
      final sv = e['service'] as Service;
      final b1 = e['b1'] as String;
      final b2 = e['b2'] as String?;
      final sh = (e['share'] as double?) ?? 1.0;
      final parts = b2 == null
          ? [{'id': b1, 'share': 1.0}]
          : [{'id': b1, 'share': sh}, {'id': b2, 'share': 1 - sh}];
      return {'service': sv, 'parts': parts};
    }).toList();
    final inv = await widget.store.addInvoice(
      customerId: customerId!, items: payload, tip: tip,
      tipBarberId: tip > 0 ? (tipBarberId ?? (items.first['b1'] as String)) : null,
      payment: payment, at: DateTime.now(), isReward: reward,
      discount: discountAmount, discountKind: discountKind, discountValue: discountValue,
    );
    if (fromTicket != null) {
      await widget.store.markTicketCharged(fromTicket!);
      fromTicket = null;
    }
    if (!mounted) return;
    setState(() { items.clear(); tip = 0; tipBarberId = null; reward = false; discountValue = 0; });
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: kSurface,
      title: const Text('اتحفظت'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('الفاتورة ${inv.id.substring(inv.id.length - 6)} · ${money(inv.total)} · ${inv.payment}'),
        if (inv.discount > 0)
          Text('خصم ${money(inv.discount)} · عمله ${inv.discountBy}',
              style: const TextStyle(fontSize: 12, color: kGold)),
        const SizedBox(height: 8),
        for (final l in inv.lines)
          for (final part in l.parts)
            Text('${l.serviceName} — ${part.barberName} — عمولة ${money(part.commission)} (${part.pct.toStringAsFixed(0)}%)',
                style: const TextStyle(fontSize: 12, color: kMuted)),
        if (inv.isReward) const Text('زيارة مكافأة: الكارت اتصفر', style: TextStyle(fontSize: 12, color: kGold)),
      ]),
      actions: [
        TextButton(
          onPressed: () async {
            Navigator.pop(context);
            final how = await printInvoice(widget.store, inv);
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(how == 'download'
                  ? 'الفاتورة نزلت PDF على الجهاز. افتحها من التنزيلات واطبع منها.'
                  : 'شاشة الطباعة اتفتحت.'),
            ));
          },
          child: const Text('اطبع الفاتورة', style: TextStyle(color: kGold)),
        ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('تمام')),
      ],
    ));
  }
}

class DaySheetScreen extends StatefulWidget {
  final AppStore store;
  const DaySheetScreen({super.key, required this.store});
  @override
  State<DaySheetScreen> createState() => _DaySheetScreenState();
}

class _DaySheetScreenState extends State<DaySheetScreen> {
  DateTime day = DateTime.now();
  bool weekly = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final step = weekly ? const Duration(days: 7) : const Duration(days: 1);
    final title = weekly
        ? '${dstr(s.weekStartOf(day))} — ${dstr(s.weekEndOf(day).subtract(const Duration(days: 1)))}'
        : dstr(day);
    return ListView(padding: const EdgeInsets.all(16), children: [
      SegmentedButton<bool>(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: kGold.withValues(alpha: 0.22),
          selectedForegroundColor: kGold,
          foregroundColor: kMuted,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        segments: const [
          ButtonSegment(value: false, label: Text('كشف اليوم', style: TextStyle(fontSize: 12))),
          ButtonSegment(value: true, label: Text('التسوية الأسبوعية', style: TextStyle(fontSize: 12))),
        ],
        selected: {weekly},
        onSelectionChanged: (v) => setState(() => weekly = v.first),
      ),
      const SizedBox(height: 12),
      Row(children: [
        IconButton(onPressed: () => setState(() => day = day.subtract(step)), icon: const Icon(Icons.chevron_right)),
        Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
        IconButton(onPressed: () => setState(() => day = day.add(step)), icon: const Icon(Icons.chevron_left)),
        Text(weekly ? '${s.invoicesIn(s.weekStartOf(day), s.weekEndOf(day)).length} فاتورة'
                    : '${s.invoicesOn(day).length} فاتورة',
            style: const TextStyle(color: kMuted, fontSize: 12)),
      ]),
      const SizedBox(height: 8),
      if (weekly)
        for (final b in s.barbers) _weekCard(b, s.weekSheet(b, day))
      else ...[
        for (final b in s.barbers) _dayCard(b, s.daySheet(b, day)),
        const SizedBox(height: 4),
        Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('الخزنة', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 10),
          for (final e in s.paymentsOn(day).entries)
            Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
              Text(e.key, style: const TextStyle(fontSize: 12, color: kMuted)),
              const Spacer(),
              Text(money(e.value), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ])),
          const Divider(color: Color(0xFF26262A)),
          Row(children: [
            const Text('إجمالي اليوم', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            const Spacer(),
            Text(money(s.invoicesOn(day).fold<int>(0, (a, i) => a + i.total)),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kGold)),
          ]),
        ])),
        const OpenChip('طباعة الفاتورة الحرارية لسه محتاجة قرار من صاحب الصالون.'),
      ],
      if (weekly)
        const OpenChip('التسوية بتتسجل كمصروف ولا لأ؟ (لسه محتاج قرار)'),
    ]);
  }

  Widget _dayCard(Barber b, Map<String, dynamic> d) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(backgroundColor: kGold.withValues(alpha: 0.2), child: Text('${b.chair}', style: const TextStyle(color: kGold, fontSize: 13))),
            const SizedBox(width: 10),
            Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const Spacer(),
            Text('${b.pctOn(day).toStringAsFixed(0)}%', style: const TextStyle(color: kGold, fontSize: 12)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _stat('زبون', '${d['visits']}'),
            _stat('إيراد', money(d['revenue'] as int)),
            _stat('عمولة', money(d['commission'] as double)),
            _stat('إكرامية', money(d['tips'] as int)),
            _stat('صافي', money(d['net'] as double), gold: true),
          ]),
        ])),
      );

  Widget _weekCard(Barber b, Map<String, dynamic> w) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(backgroundColor: kGold.withValues(alpha: 0.2), child: Text('${b.chair}', style: const TextStyle(color: kGold, fontSize: 13))),
            const SizedBox(width: 10),
            Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const Spacer(),
            Text('${w['visits']} زيارة', style: const TextStyle(color: kMuted, fontSize: 12)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _stat('عمولة', money(w['commission'] as double)),
            _stat('إكرامية', money(w['tips'] as int)),
            _stat('سلف', '- ${money(w['advances'] as int)}'),
            if (((w['carry'] as double?) ?? 0) != 0)
              _stat('رصيد سابق', money(w['carry'] as double)),
            _stat('المستحق', money(w['due'] as double), gold: (w['due'] as double) >= 0),
          ]),
          Padding(padding: const EdgeInsets.only(top: 10), child: Builder(builder: (_) {
            final paid = widget.store.settlementFor(b.id, day);
            final due = w['due'] as double;
            if (paid != null) {
              return Row(children: [
                const Icon(Icons.check_circle, size: 16, color: kGold),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  'اتدفعت يوم ${dstr(paid.paidAt)} · ${money(paid.amount)}',
                  style: const TextStyle(fontSize: 12, color: kGold))),
                if ((due.round()) != paid.amount)
                  Text('المستحق دلوقتي ${money(due)}', style: const TextStyle(fontSize: 10, color: kMuted)),
              ]);
            }
            if (!widget.store.isOwner) return const SizedBox.shrink();
            return Row(children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: kGold,
                  side: BorderSide(color: kGold.withValues(alpha: 0.4)),
                ),
                onPressed: () => _advanceDialog(b),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('سلفة جديدة', style: TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Expanded(child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: due > 0 ? kGold : kSurface,
                  foregroundColor: due > 0 ? kBg : kMuted,
                ),
                onPressed: due > 0 ? () => _payDialog(b, due.round()) : null,
                child: Text(due > 0 ? 'سجّل الصرف · ${money(due)}' : 'عليه ${money(-due)} · الرصيد بيتكمل الأسبوع الجاي',
                    style: const TextStyle(fontSize: 11)),
              )),
            ]);
          })),
        ])),
      );

  void _payDialog(Barber b, int amount) {
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: kSurface,
      title: Text('تسجيل صرف تسوية ${b.name}'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('المبلغ: ${money(amount)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text('الأسبوع ${dstr(widget.store.weekStartOf(day))} — ${dstr(widget.store.weekEndOf(day).subtract(const Duration(days: 1)))}',
            style: const TextStyle(fontSize: 12, color: kMuted)),
        const SizedBox(height: 8),
        const Text('بعد ما تتسجل، الأسبوع ده مايتدفعش تاني، والسجل بيفضل في حساب الحلاق.',
            style: TextStyle(fontSize: 11, color: kMuted, height: 1.6)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () async {
            await widget.store.paySettlement(b.id, day, amount);
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('اتدفعت')),
      ],
    ));
  }

  void _advanceDialog(Barber b) {
    final ctrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final week = widget.store.weekStartOf(day);
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: kSurface,
      title: Text('سلفة لـ ${b.name}'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(controller: ctrl, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'المبلغ بالجنيه')),
        TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'ملاحظة')),
        const SizedBox(height: 8),
        Text('بتتخصم من تسوية الأسبوع ${dstr(week)} — ${dstr(widget.store.weekEndOf(day).subtract(const Duration(days: 1)))}',
            style: const TextStyle(fontSize: 11, color: kMuted)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () {
            final v = int.tryParse(ctrl.text.trim()) ?? 0;
            if (v > 0) widget.store.addAdvance(b.id, v, DateTime.now(), noteCtrl.text.trim());
            Navigator.pop(context);
          }, child: const Text('احفظ')),
      ],
    ));
  }

  Widget _stat(String l, String v, {bool gold = false}) => Expanded(
        child: Column(children: [
          Text(v, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: gold ? kGold : kSilver)),
          const SizedBox(height: 2),
          Text(l, style: const TextStyle(fontSize: 11, color: kMuted)),
        ]),
      );
}

class BookingsScreen extends StatefulWidget {
  final AppStore store;
  const BookingsScreen({super.key, required this.store});
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  DateTime day = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final list = s.bookingsOn(day);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        IconButton(onPressed: () => setState(() => day = day.subtract(const Duration(days: 1))), icon: const Icon(Icons.chevron_right)),
        Text(dstr(day), style: const TextStyle(fontWeight: FontWeight.w700)),
        IconButton(onPressed: () => setState(() => day = day.add(const Duration(days: 1))), icon: const Icon(Icons.chevron_left)),
        const Spacer(),
        Text('${list.length} حجز', style: const TextStyle(color: kMuted, fontSize: 12)),
      ]),
      const SizedBox(height: 8),
      if (list.isEmpty)
        const Card0(child: Text('مفيش حجوزات في اليوم ده', style: TextStyle(color: kMuted, fontSize: 13))),
      for (final b in list) _bookingCard(s, b),
      OpenChip('الكرسي بيتفتح تاني تلقائي بعد ${s.graceMinutes} دقيقة من ميعاد الحجز لو العميل ماوصلش. مفيش غرامة، والغياب بيتسجل على كارت العميل.'),
    ]);
  }

  Widget _bookingCard(AppStore s, Booking b) {
    final st = s.effectiveStatus(b);
    final (label, color) = switch (st) {
      'attended' => ('حضر', kSilver),
      'noshow' => ('ماوصلش', Colors.redAccent),
      'cancelled' => ('ملغي', kMuted),
      'expired' => ('فات وقته · الكرسي اتفتح', kMuted),
      _ => ('محجوز', kGold),
    };
    final c = s.customerOrNull(b.customerId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card0(pad: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(hhmm(b.start), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: kGold)),
          const SizedBox(width: 10),
          Expanded(child: Text('${b.customerName} · ${b.serviceName}', style: const TextStyle(fontSize: 13))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
            child: Text(label, style: TextStyle(fontSize: 10, color: color)),
          ),
        ]),
        const SizedBox(height: 4),
        Text('${s.barber(b.barberId).name} · كرسي ${s.barber(b.barberId).chair}'
            '${(c?.noShows ?? 0) > 0 ? ' · غياب سابق ${c!.noShows}' : ''}',
            style: const TextStyle(fontSize: 11, color: kMuted)),
        if (st == 'booked' || st == 'expired')
          Padding(padding: const EdgeInsets.only(top: 6), child: Row(children: [
            TextButton(onPressed: () => s.markAttended(b.id), child: const Text('حضر', style: TextStyle(fontSize: 12, color: kGold))),
            TextButton(onPressed: () => s.markNoShow(b.id), child: const Text('ماوصلش', style: TextStyle(fontSize: 12, color: Colors.redAccent))),
            TextButton(onPressed: () => s.cancelBooking(b.id), child: const Text('إلغاء', style: TextStyle(fontSize: 12, color: kMuted))),
          ])),
      ])),
    );
  }
}

class BarbersScreen extends StatelessWidget {
  final AppStore store;
  const BarbersScreen({super.key, required this.store});
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('نسبة كل حلاق', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      const Text('كل نسبة ليها تاريخ بداية، والتعديل الجديد ما بيغيّرش أي تسوية قديمة.',
          style: TextStyle(fontSize: 12, color: kMuted)),
      const OpenChip('النسب اللي تحت قيم تجريبية. عدّلها بنسب الصالون الحقيقية.'),
      const SizedBox(height: 12),
      Card0(child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: store.commissionAfterDiscount,
        activeColor: kGold,
        title: const Text('العمولة على السعر بعد الخصم', style: TextStyle(fontSize: 13)),
        subtitle: const Text('لو اتقفلت، العمولة بتتحسب على السعر قبل الخصم',
            style: TextStyle(fontSize: 11, color: kMuted)),
        onChanged: (v) { store.commissionAfterDiscount = v; store.save(); },
      )),
      const SizedBox(height: 12),
      for (final b in store.barbers)
        Padding(padding: const EdgeInsets.only(bottom: 12), child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(width: 8),
            Text('كرسي ${b.chair}', style: const TextStyle(color: kMuted, fontSize: 12)),
            const Spacer(),
            Text('${b.pctOn(DateTime.now()).toStringAsFixed(0)}%', style: const TextStyle(color: kGold, fontSize: 18, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.flag_outlined, size: 14, color: kMuted),
            const SizedBox(width: 6),
            Text('هدف القصات في اليوم: ${b.dailyTarget}', style: const TextStyle(fontSize: 12, color: kMuted)),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => store.setDailyTarget(b.id, b.dailyTarget - 1),
              icon: const Icon(Icons.remove, size: 16),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => store.setDailyTarget(b.id, b.dailyTarget + 1),
              icon: const Icon(Icons.add, size: 16),
            ),
          ]),
          Row(children: [
            const Icon(Icons.shopping_bag_outlined, size: 14, color: kMuted),
            const SizedBox(width: 6),
            Text('عمولة المنتجات: ${b.productPct.toStringAsFixed(0)}%',
                style: const TextStyle(fontSize: 12, color: kMuted)),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => store.setProductPct(b.id, b.productPct - 1),
              icon: const Icon(Icons.remove, size: 16),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => store.setProductPct(b.id, b.productPct + 1),
              icon: const Icon(Icons.add, size: 16),
            ),
          ]),
          const Padding(padding: EdgeInsets.only(top: 2, bottom: 2), child: Text(
            'افتراضي 0% لأن الحلاق مش بيبيع منتجات. لو قرر يبيع، حط النسبة هنا.',
            style: TextStyle(fontSize: 10, color: kMuted))),
          const SizedBox(height: 6),
          for (final r in ([...b.rules]..sort((a, c) => c.from.compareTo(a.from))))
            Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [
              const Icon(Icons.history, size: 12, color: kMuted),
              const SizedBox(width: 6),
              Text('${r.pct.toStringAsFixed(0)}% من ${dstr(r.from)}', style: const TextStyle(fontSize: 12, color: kMuted)),
            ])),
          const SizedBox(height: 6),
          Align(alignment: AlignmentDirectional.centerStart, child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: kGold, side: BorderSide(color: kGold.withValues(alpha: 0.4))),
            onPressed: () => _addRule(context, b),
            icon: const Icon(Icons.add, size: 16), label: const Text('نسبة جديدة بتاريخ')),
          ),
        ]))),
    ]);
  }

  void _addRule(BuildContext context, Barber b) {
    final ctrl = TextEditingController(text: b.pctOn(DateTime.now()).toStringAsFixed(0));
    DateTime from = DateTime.now();
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setS) => AlertDialog(
      backgroundColor: kSurface,
      title: Text('نسبة جديدة لـ ${b.name}'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: ctrl, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'النسبة %')),
        const SizedBox(height: 12),
        Row(children: [
          const Text('تبدأ من'),
          const Spacer(),
          Text(dstr(from)),
          IconButton(onPressed: () => setS(() => from = from.add(const Duration(days: 1))), icon: const Icon(Icons.add, size: 16)),
          IconButton(onPressed: () => setS(() => from = from.subtract(const Duration(days: 1))), icon: const Icon(Icons.remove, size: 16)),
        ]),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () {
            final v = double.tryParse(ctrl.text.trim());
            if (v != null) store.addPayRule(b.id, v, from);
            Navigator.pop(context);
          }, child: const Text('احفظ')),
      ],
    )));
  }
}

class CustomerScreen extends StatefulWidget {
  final AppStore store;
  /// بيتبعت لما الكاشير يدوس «الحلاقة المجانية»: الشل بيفتح شاشة الكاشير
  /// بنفس الزبون والمكافأة متحددة، عشان الزيارة تتحسب فاتورة مش تتصفر لوحدها.
  final void Function(String customerId)? onStartReward;
  const CustomerScreen({super.key, required this.store, this.onStartReward});
  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  String? id;
  @override
  void initState() {
    super.initState();
    if (widget.store.customers.isNotEmpty) id = widget.store.customers.first.id;
  }
  String? barberId;
  DateTime day = DateTime.now();
  DateTime? slot;

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final c = id == null ? null : s.customerOrNull(id!);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card0(child: CustomerSearch(
        store: s,
        selectedId: id,
        onPick: (v) => setState(() { id = v; slot = null; }),
      )),
      if (c != null) ...[
        const SizedBox(height: 16),
        Section(title: 'كارت الولاء', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < s.loyaltyTarget; i++)
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  color: i < c.stamps ? kGold : Colors.transparent,
                  border: Border.all(color: i < c.stamps ? kGold : kMuted.withValues(alpha: 0.5))),
                child: i < c.stamps ? const Icon(Icons.content_cut, size: 14, color: kBg) : null,
              ),
          ]),
          const SizedBox(height: 12),
          Text('${c.stamps} من ${s.loyaltyTarget}', style: const TextStyle(color: kMuted, fontSize: 12)),
          if (c.stamps >= s.loyaltyTarget)
            Padding(padding: const EdgeInsets.only(top: 10), child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
              onPressed: () async {
                final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
                  backgroundColor: kSurface,
                  title: const Text('الحلاقة المجانية'),
                  content: const Text(
                      'هتفتح فاتورة للزبون بزيارة مكافأة. الكارت يرجع صفر بعد ما تحفظ الفاتورة، '
                      'والزيارة دي مش بتاخد ختم جديد.',
                      style: TextStyle(fontSize: 13, height: 1.6)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('افتح الفاتورة'),
                    ),
                  ],
                ));
                if (ok == true) widget.onStartReward?.call(c.id);
              },
              child: const Text('استخدم الحلاقة المجانية'),
            )),
          const Padding(padding: EdgeInsets.only(top: 6), child: Text(
            'المكافأة حلاقة مجانية، وزيارة المكافأة مش بتاخد ختم.',
            style: TextStyle(fontSize: 11, color: kMuted))),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'سجل الزبون', child: Card0(child: Column(children: [
          Row(children: [
            const Icon(Icons.event_busy, size: 14, color: kMuted),
            const SizedBox(width: 8),
            Expanded(child: Text(
              c.noShows == 0 ? 'مفيش غياب مسجل' : 'غياب من غير إلغاء: ${c.noShows} مرة',
              style: TextStyle(fontSize: 12, color: c.noShows == 0 ? kMuted : Colors.redAccent))),
          ]),
          const Padding(padding: EdgeInsets.only(top: 4), child: Text(
            'الغياب بيتسجل لما يعدي ميعاد الحجز بفترة السماح من غير حضور. مفيش غرامة على الزبون.',
            style: TextStyle(fontSize: 11, color: kMuted))),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'قصته المعتادة', child: Card0(child: Column(children: [
          TextFormField(
            initialValue: 'ماكينة ${c.machine} · ${c.cutNote}',
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(labelText: 'رقم الماكينة وملاحظات'),
            onFieldSubmitted: (v) => s.setCustomerCut(c.id, c.machine, v),
          ),
          const SizedBox(height: 8),
          Align(alignment: AlignmentDirectional.centerStart, child: TextButton(
            onPressed: () => s.setCustomerCut(c.id, c.machine, c.cutNote),
            child: const Text('احفظ الملاحظة', style: TextStyle(color: kGold)),
          )),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'احجز موعد', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconButton(onPressed: () => setState(() { day = day.subtract(const Duration(days: 1)); slot = null; }), icon: const Icon(Icons.chevron_right)),
            Text(dstr(day), style: const TextStyle(fontWeight: FontWeight.w700)),
            IconButton(onPressed: () => setState(() { day = day.add(const Duration(days: 1)); slot = null; }), icon: const Icon(Icons.chevron_left)),
          ]),
          Wrap(spacing: 8, children: [
            for (final b in s.barbers)
              ChoiceChip(
                label: Text('${b.name} · كرسي ${b.chair}', style: const TextStyle(fontSize: 11)),
                selected: barberId == b.id,
                selectedColor: kGold.withValues(alpha: 0.25),
                backgroundColor: kSurface,
                onSelected: (_) => setState(() { barberId = b.id; slot = null; }),
              ),
          ]),
          const SizedBox(height: 12),
          if (barberId == null) const Text('اختار حلاق الأول', style: TextStyle(color: kMuted, fontSize: 12)),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in s.slotsFor(day))
              if (s.isSlotFree(barberId ?? '', t))
                ChoiceChip(
                  label: Text(hhmm(t), style: const TextStyle(fontSize: 11)),
                  selected: slot == t,
                  selectedColor: kGold.withValues(alpha: 0.25),
                  backgroundColor: kSurface,
                  onSelected: barberId == null ? null : (_) => setState(() => slot = t),
                ),
          ]),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
            onPressed: (barberId == null || slot == null) ? null : () async {
              await s.addBooking(c, s.barber(barberId!), s.services.first, slot!);
              setState(() => slot = null);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اتحجز')));
              }
            },
            child: const Text('أكد الحجز'),
          )),
        ]))),
      ],
    ]);
  }
}

class SettingsScreen extends StatelessWidget {
  final AppStore store;
  const SettingsScreen({super.key, required this.store});
  @override
  Widget build(BuildContext context) {
    final s = store;
    const weekNames = {6: 'السبت', 0: 'الأحد', 1: 'الاثنين', 5: 'الجمعة'};
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kBg, title: const Text('إعدادات المالك')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (s.isCloud)
          Section(title: 'الحسابات والدخول', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.cloud_done_outlined, size: 16, color: kGold),
              const SizedBox(width: 8),
              const Expanded(child: Text('متصل: البيانات بتتزامن بين الأجهزة',
                  style: TextStyle(fontSize: 13, color: kSilver))),
            ]),
            const SizedBox(height: 6),
            Text('الدخول بقواعد السيرفر: الحلاق مابيشوفش التقارير ولا الأسعار من أي جهاز، '
                'والكاشير مابيشوفش الحسابات، مهما كان الجهاز اللي داخل منه.',
                style: const TextStyle(fontSize: 11, color: kMuted, height: 1.6)),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TeamScreen(store: s))),
              icon: const Icon(Icons.group_add_outlined, size: 18),
              label: const Text('حسابات الفريق'),
            )),
          ]))),
        if (!s.isCloud)
          Section(title: 'الصلاحيات والدخول', child: Card0(child: Column(children: [
          for (final r in [Role.cashier, Role.owner])
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(r.ar, style: const TextStyle(fontSize: 13)),
              subtitle: Text('الرقم السري: ${s.pins[r.k]}', style: const TextStyle(fontSize: 11, color: kMuted)),
              trailing: TextButton(
                onPressed: () => _pinDialog(context, r, false),
                child: const Text('تغيير', style: TextStyle(fontSize: 12, color: kGold)),
              ),
            ),
          const Divider(color: Color(0xFF26262A)),
          for (final b in s.barbers)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text('${b.name} · كرسي ${b.chair}', style: const TextStyle(fontSize: 13)),
              subtitle: Text('رقم الحلاق: ${s.barberPins[b.id] ?? ''}', style: const TextStyle(fontSize: 11, color: kMuted)),
              trailing: TextButton(
                onPressed: () => _pinDialog(context, Role.barber, true, barber: b),
                child: const Text('تغيير', style: TextStyle(fontSize: 12, color: kGold)),
              ),
            ),
          const Padding(padding: EdgeInsets.only(top: 4), child: Text(
            'الكاشير بيعمل خصم في حدود السقف، ومايشوفش شاشة النسب ولا كشف اليوم ولا التسوية. الحلاق بيشوف شغله وفلوسه بس.',
            style: TextStyle(fontSize: 11, color: kMuted, height: 1.6))),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'النسخة الاحتياطية', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ملف Excel فيه تلات شيتات: الزباين، الفواتير، وملخص الشهر. '
              'بيتفتح على أي جهاز، وتقدر تحفظه على Drive أو تبعته لنفسك على واتساب.',
              style: TextStyle(fontSize: 12, color: kMuted, height: 1.6)),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg, padding: const EdgeInsets.symmetric(vertical: 12)),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await shareBackup(s);
              } catch (e) {
                messenger.showSnackBar(SnackBar(content: Text('مش اتعملت: $e')));
              }
            },
            icon: const Icon(Icons.table_view_outlined, size: 18),
            label: const Text('تصدير نسخة احتياطية'),
          )),
          const Padding(padding: EdgeInsets.only(top: 8), child: Text(
            'التواريخ والأرقام في الملف قيم حقيقية، فتقدر تجمع وتفلتر في Excel.',
            style: TextStyle(fontSize: 11, color: kMuted))),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'الخصم', child: Card0(child: Column(children: [
          _stepRow('أقصى نسبة خصم', '${s.maxDiscountPct}%', () async {
            s.maxDiscountPct = (s.maxDiscountPct + 5).clamp(0, 50);
            await s.save();
          }, () async {
            s.maxDiscountPct = (s.maxDiscountPct - 5).clamp(0, 50);
            await s.save();
          }),
          const Padding(padding: EdgeInsets.only(top: 4), child: Text(
            'الكاشير والمالك بيعملوا خصم، والسقف ده بيتطبق على كل فاتورة.',
            style: TextStyle(fontSize: 11, color: kMuted, height: 1.6))),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'المواعيد والغياب', child: Card0(child: Column(children: [
          _stepRow('فترة السماح قبل ما الكرسي يتفتح', '${s.graceMinutes} دقيقة', () async {
            s.graceMinutes = (s.graceMinutes + 5).clamp(5, 60);
            await s.save();
          }, () async {
            s.graceMinutes = (s.graceMinutes - 5).clamp(5, 60);
            await s.save();
          }),
          Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
            const Text('بداية الأسبوع', style: TextStyle(color: kMuted, fontSize: 13)),
            const Spacer(),
            DropdownButtonHideUnderline(child: DropdownButton<int>(
              value: weekNames.containsKey(s.weekStart) ? s.weekStart : 6,
              dropdownColor: kSurface,
              items: [for (final e in weekNames.entries) DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(fontSize: 13)))],
              onChanged: (v) async { if (v != null) { s.weekStart = v; await s.save(); } },
            )),
          ])),
          const Padding(padding: EdgeInsets.only(top: 4), child: Text(
            'التسوية مع الحلاقين أسبوعية، والسلف بتتخصم من تسوية الأسبوع اللي اتسجلت فيه.',
            style: TextStyle(fontSize: 11, color: kMuted, height: 1.6))),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'الرسائل', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('خصم الميلاد ثابت: 50% وصلاحيته 3 أيام.', style: TextStyle(fontSize: 12, color: kSilver, height: 1.8)),
          Text('عروض المناسبات: النسبة بتتحدد كل مرة وقت إنشاء العرض.',
              style: TextStyle(fontSize: 11, color: kMuted, height: 1.6)),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'الدفع', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('الكاشير بيقبل: كاش · فودافون كاش · إنستاباي', style: TextStyle(fontSize: 12, color: kSilver, height: 1.8)),
          Text('الخزنة في كشف اليوم بتفصل كل طريقة دفع لوحدها.',
              style: TextStyle(fontSize: 11, color: kMuted, height: 1.6)),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'قيم مؤقتة', child: Card0(child: Column(children: [
          _row('يفتح', '${s.openHour}:00'),
          _row('يقفل', '${s.closeHour}:00 بعد نص الليل'),
          _row('مدة الموعد', '${s.slotMinutes} دقيقة'),
          _row('أختام الولاء', '${s.loyaltyTarget}'),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'قرارات لسه محتاجة صاحب الصالون', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('١. طباعة الفاتورة: حرارية ولا عادي؟', style: TextStyle(fontSize: 12, color: kMuted, height: 1.7)),
          Text('٢. عمولة المنتجات اللي بتتباع في الصالون؟', style: TextStyle(fontSize: 12, color: kMuted, height: 1.7)),
        ]))),
      ]),
    );
  }

  void _pinDialog(BuildContext context, Role r, bool isBarber, {Barber? barber}) {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: kSurface,
      title: Text(isBarber ? 'رقم جديد لـ ${barber!.name}' : 'رقم سري جديد لـ ${r.ar}'),
      content: TextField(controller: ctrl, keyboardType: TextInputType.number,
        maxLength: 4, decoration: const InputDecoration(labelText: '4 أرقام')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () {
            final v = ctrl.text.trim();
            if (v.length == 4) {
              if (isBarber) {
                store.setBarberPin(barber!.id, v);
              } else {
                store.setPin(r, v);
              }
            }
            Navigator.pop(context);
          }, child: const Text('احفظ')),
      ],
    ));
  }

  Widget _stepRow(String l, String v, VoidCallback up, VoidCallback down) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Text(l, style: const TextStyle(color: kMuted, fontSize: 13))),
          IconButton(onPressed: down, icon: const Icon(Icons.remove, size: 16)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          IconButton(onPressed: up, icon: const Icon(Icons.add, size: 16)),
        ]),
      );

  Widget _row(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [Text(l, style: const TextStyle(color: kMuted, fontSize: 13)), const Spacer(),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))]),
      );
}

/// شاشة العامل: بيشوف الخدمات والمخزن بس. مفيش فواتير ولا حسابات ولا زباين.
class WorkerHomeScreen extends StatelessWidget {
  final AppStore store;
  const WorkerHomeScreen({super.key, required this.store});
  @override
  Widget build(BuildContext context) {
    final s = store;
    final name = s.meStaff?['name'] as String? ?? '';
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        bottom: const PreferredSize(preferredSize: Size.fromHeight(6), child: BarberPole()),
        title: Row(children: [
          const Text('تخ تخ', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: kGold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
            child: Text(s.role?.ar ?? '', style: const TextStyle(fontSize: 10, color: kGold)),
          ),
        ]),
        actions: [
          IconButton(tooltip: 'خروج', onPressed: s.logout,
              icon: const Icon(Icons.lock_outline, size: 18, color: kMuted)),
        ],
      ),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Section(title: name.isEmpty ? 'أهلاً' : 'أهلاً $name', child: const Card0(child: Text(
              'شغلك هنا المخزن والخدمات. الفواتير والحسابات والزباين مع المدير والكاشير.',
              style: TextStyle(fontSize: 12, color: kMuted, height: 1.6)))),
          const SizedBox(height: 16),
          Section(title: 'المخزن', child: Card0(child: Column(children: [
            if (s.stock.isEmpty)
              const Text('المخزن فاضي', style: TextStyle(fontSize: 12, color: kMuted))
            else
              for (final x in s.stock)
                Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [
                  Expanded(child: Text(x.name, style: const TextStyle(fontSize: 13, color: kSilver))),
                  Text('${x.qty} ${x.unit}',
                      style: TextStyle(fontSize: 13,
                          color: x.qty <= x.minQty ? Colors.redAccent : kGold,
                          fontWeight: FontWeight.w700)),
                ])),
          ]))),
          const SizedBox(height: 16),
          Section(title: 'الخدمات', child: Card0(child: Column(children: [
            for (final x in s.services)
              Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [
                Expanded(child: Text(x.name, style: const TextStyle(fontSize: 13, color: kSilver))),
                Text(money(x.price), style: const TextStyle(fontSize: 13, color: kMuted)),
              ])),
          ]))),
        ]),
      ))),
    );
  }
}

class BarberHomeScreen extends StatelessWidget {
  final AppStore store;
  const BarberHomeScreen({super.key, required this.store});
  @override
  Widget build(BuildContext context) {
    final s = store;
    final b = s.me;
    if (b == null) return _NoBarberScreen(store: s);
    final day = DateTime.now();
    final d = s.daySheet(b, day);
    final w = s.weekSheet(b, day);
    final mine = s.bookingsOn(day).where((x) => x.barberId == b.id).toList();
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        bottom: const PreferredSize(preferredSize: Size.fromHeight(6), child: BarberPole()),
        title: Row(children: [
          Text(b.name, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: kGold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
            child: const Text('حلاق · كرسي', style: TextStyle(fontSize: 10, color: kGold)),
          ),
          const SizedBox(width: 6),
          Text('${b.chair}', style: const TextStyle(fontSize: 11, color: kMuted)),
        ]),
        actions: [IconButton(tooltip: 'خروج', onPressed: s.logout, icon: const Icon(Icons.lock_outline, size: 18, color: kMuted))],
      ),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          SizedBox(width: double.infinity, child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg, padding: const EdgeInsets.symmetric(vertical: 16)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BarberServicePicker(store: s))),
            icon: const Icon(Icons.add_task, size: 20),
            label: const Text('سجّل خدمة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          )),
          const SizedBox(height: 8),
          const Text('اختار الزبون والخدمات من قائمة الصالون، والتذكرة تروح للكاشير على طول.',
              style: TextStyle(fontSize: 11, color: kMuted)),
          if (s.openTickets.where((t) => t.barberId == b.id).isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('مرسلة للكاشير', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final t in s.openTickets.where((t) => t.barberId == b.id))
              Padding(padding: const EdgeInsets.only(bottom: 10), child: Card0(pad: const EdgeInsets.all(14), child: Row(children: [
                Text(hhmm(t.at), style: const TextStyle(fontSize: 12, color: kGold, fontWeight: FontWeight.w700)),
                const SizedBox(width: 10),
                Expanded(child: Text('${s.customerOrNull(t.customerId)?.name ?? 'زبون'} · ${s.ticketServices(t)}',
                    style: const TextStyle(fontSize: 12, color: kSilver))),
                Text('مستنية الحساب', style: const TextStyle(fontSize: 10, color: kMuted)),
                IconButton(
                  tooltip: 'إلغاء',
                  icon: const Icon(Icons.close, size: 16, color: kMuted),
                  onPressed: () => s.cancelTicket(t.id),
                ),
              ]))),
          ],
          const SizedBox(height: 16),
          const Text('هدف النهاردة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Builder(builder: (_) {
            final cuts = d['visits'] as int;
            final target = b.dailyTarget;
            final pct = (cuts / target).clamp(0.0, 1.0);
            final yest = s.cutsOn(b.id, day.subtract(const Duration(days: 1)));
            final rec = s.recordOf(b.id);
            return Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('$cuts', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: kGold)),
                Text(' من $target قصة', style: const TextStyle(fontSize: 13, color: kMuted)),
                const Spacer(),
                Text(cuts >= target ? 'وصلت الهدف' : 'فاضل ${target - cuts}',
                    style: TextStyle(fontSize: 11, color: cuts >= target ? kGold : kMuted)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: pct, minHeight: 10,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  valueColor: const AlwaysStoppedAnimation(kGold),
                ),
              ),
              const SizedBox(height: 10),
              Row(children: [
                _stat('أمس', '$yest'),
                _stat('أحسن يوم', '${rec['best']}'),
                _stat('أيام شغلك', '${rec['days']}'),
              ]),
            ]));
          }),
          const SizedBox(height: 16),
          const Text('شغلك النهاردة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _stat('زبون', '${d['visits']}'),
              _stat('إيراد', money(d['revenue'] as int)),
              _stat('عمولة', money(d['commission'] as double)),
              _stat('إكرامية', money(d['tips'] as int)),
              _stat('صافي', money(d['net'] as double), gold: true),
            ]),
            const SizedBox(height: 8),
            Text('نسبتك ${b.pctOn(day).toStringAsFixed(0)}% · ${dstr(day)}',
                style: const TextStyle(fontSize: 11, color: kMuted)),
          ])),
          const SizedBox(height: 16),
          const Text('تسوية الأسبوع', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${dstr(w['from'] as DateTime)} — ${dstr((w['to'] as DateTime).subtract(const Duration(days: 1)))}',
                style: const TextStyle(fontSize: 11, color: kMuted)),
            const SizedBox(height: 10),
            Row(children: [
              _stat('عمولة', money(w['commission'] as double)),
              _stat('إكرامية', money(w['tips'] as int)),
              _stat('سلف', '- ${money(w['advances'] as int)}'),
              _stat('المستحق', money(w['due'] as double), gold: true),
            ]),
          ])),
          const SizedBox(height: 16),
          const Text('السلف اللي عليك', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card0(child: Builder(builder: (_) {
            final adv = s.advancesOfWeek(b.id, day);
            if (adv.isEmpty) {
              return const Text('مفيش سلف مسجلة عليك الأسبوع ده', style: TextStyle(color: kMuted, fontSize: 13));
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final a in adv)
                Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
                  Text(dstr(a.date), style: const TextStyle(fontSize: 12, color: kMuted)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(a.note.isEmpty ? 'سلفة' : a.note, style: const TextStyle(fontSize: 12))),
                  Text('- ${money(a.amount)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.redAccent)),
                ])),
              const Text('بتتخصم من تسوية الأسبوع', style: TextStyle(fontSize: 11, color: kMuted)),
            ]);
          })),
          const SizedBox(height: 16),
          const Text('التسويات اللي استلمتها', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card0(child: Builder(builder: (_) {
            final paid = s.settlementsOf(b.id);
            if (paid.isEmpty) {
              return const Text('مفيش تسويات مستلمة لسه', style: TextStyle(color: kMuted, fontSize: 13));
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final x in paid.take(6))
                Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
                  Text(dstr(x.weekStart), style: const TextStyle(fontSize: 12, color: kMuted)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('استلمتها ${dstr(x.paidAt)}', style: const TextStyle(fontSize: 12))),
                  Text(money(x.amount), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kGold)),
                ])),
            ]);
          })),
          const SizedBox(height: 16),
          const Text('مواعيدك النهاردة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (mine.isEmpty)
            const Card0(child: Text('مفيش مواعيد محجوزة لك النهاردة', style: TextStyle(color: kMuted, fontSize: 13)))
          else
            for (final x in mine)
              Padding(padding: const EdgeInsets.only(bottom: 10), child: Card0(pad: const EdgeInsets.all(14), child: Row(children: [
                Text(hhmm(x.start), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: kGold)),
                const SizedBox(width: 10),
                Expanded(child: Text('${x.customerName} · ${x.serviceName}', style: const TextStyle(fontSize: 13))),
                Text(
                  switch (s.effectiveStatus(x)) {
                    'attended' => 'حضر',
                    'noshow' => 'ماوصلش',
                    'cancelled' => 'ملغي',
                    'expired' => 'فات وقته',
                    _ => 'محجوز',
                  },
                  style: const TextStyle(fontSize: 11, color: kMuted),
                ),
              ]))),
          const OpenChip('الحلاق بيشوف شغله وفلوسه بس. مفيش أسعار خدمات ولا أسماء زباين تانية ولا حسابات الصالون.'),
        ]),
      ))),
    );
  }

  Widget _stat(String l, String v, {bool gold = false}) => Expanded(
        child: Column(children: [
          Text(v, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: gold ? kGold : kSilver)),
          const SizedBox(height: 2),
          Text(l, style: const TextStyle(fontSize: 11, color: kMuted)),
        ]),
      );
}

/// بتظهر لما حساب الموظف يكون حلاق لكن مفيش حلاق بالكود ده على الجهاز
/// (جهاز لسه مفيهوش قائمة حلاقين، أو الحلاق اتشال). بدل ما الشاشة تقع.
class _NoBarberScreen extends StatelessWidget {
  final AppStore store;
  const _NoBarberScreen({required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        bottom: const PreferredSize(preferredSize: Size.fromHeight(6), child: BarberPole()),
        title: const Text('تخ تخ', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
        actions: [
          IconButton(tooltip: 'خروج', onPressed: store.logout,
              icon: const Icon(Icons.lock_outline, size: 18, color: kMuted)),
        ],
      ),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Card0(pad: const EdgeInsets.all(22), child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.person_off_outlined, color: kGold, size: 34),
              const SizedBox(height: 14),
              const Text('الحساب ده مش مربوط بحلاق على الجهاز ده',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kSilver)),
              const SizedBox(height: 10),
              const Text(
                'دخلت بكود حلاق، بس مفيش حلاق بالكود ده مسجل على الجهاز ده. '
                'خلي المالك يضيف حسابك من شاشة الحلاقين، وبعد كده ادخل تاني.',
                style: TextStyle(fontSize: 13, color: kMuted, height: 1.6),
              ),
              const SizedBox(height: 18),
              SizedBox(width: double.infinity, child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
                onPressed: store.logout,
                child: const Text('خروج', style: TextStyle(fontWeight: FontWeight.w800)),
              )),
            ],
          )),
        ),
      ))),
    );
  }
}
