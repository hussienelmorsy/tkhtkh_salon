import 'package:flutter/material.dart';
import 'store.dart';
import 'ui.dart';

/// إدارة حسابات الفريق (مالك بس، وفي وضع السحابة).
/// كل موظف ليه كود ورقم سري، والدور بيحدده المالك هنا.
class TeamScreen extends StatelessWidget {
  final AppStore store;
  const TeamScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final s = store;
    final cloud = s.cloud;
    if (cloud == null) {
      return Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(backgroundColor: kBg, title: const Text('الفريق')),
        body: const Center(child: Text('إدارة الحسابات بتشتغل في النسخة المتصلة بس.',
            style: TextStyle(color: kMuted))),
      );
    }
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        bottom: const PreferredSize(preferredSize: Size.fromHeight(6), child: BarberPole()),
        title: const Text('حسابات الفريق', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: cloud.watchStaff(),
          builder: (context, snap) {
            final staff = snap.data ?? const <Map<String, dynamic>>[];
            return ListView(padding: const EdgeInsets.all(16), children: [
              Section(title: 'الحسابات (${staff.length})', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('كل موظف بيدخل بكوده ورقمه السري على جهازه. الدور هنا هو اللي بيحدد '
                    'هو بيشوف إيه: المالك كل حاجة، الكاشير الكاشير والمخزن، الحلاق شغله هو بس.',
                    style: TextStyle(fontSize: 12, color: kMuted, height: 1.6)),
                const SizedBox(height: 12),
                if (staff.isEmpty)
                  const Text('مفيش حسابات لسه.', style: TextStyle(fontSize: 13, color: kMuted))
                else
                  for (final m in staff)
                    Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: kGold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
                        child: Text(_roleAr(m['role'] as String? ?? ''), style: const TextStyle(fontSize: 10, color: kGold)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text('${m['name'] ?? ''} · ${m['code'] ?? ''}',
                          style: const TextStyle(fontSize: 13, color: kSilver))),
                      if (m['barberId'] != null)
                        Text('كرسي ${_chairOf(m['barberId'] as String)}', style: const TextStyle(fontSize: 11, color: kMuted)),
                    ])),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg, padding: const EdgeInsets.symmetric(vertical: 12)),
                  onPressed: () => _add(context, s),
                  icon: const Icon(Icons.person_add_alt, size: 18),
                  label: const Text('حساب جديد'),
                )),
              ]))),
              const SizedBox(height: 12),
              const OpenChip('بعد إضافة حساب، البرنامج بيقفل الجلسة عشان الحساب الجديد. ادخل بكودك ورقمك السري تاني.'),
            ]);
          },
        ),
      ))),
    );
  }

  String _roleAr(String r) => switch (r) {
        'owner' => 'مالك',
        'cashier' => 'كاشير',
        'barber' => 'حلاق',
        _ => r,
      };

  String _chairOf(String barberId) {
    for (final b in store.barbers) {
      if (b.id == barberId) return '${b.chair}';
    }
    return '-';
  }

  Future<void> _add(BuildContext context, AppStore s) async {
    final name = TextEditingController();
    final code = TextEditingController();
    final pin = TextEditingController();
    var role = 'barber';
    String? barberId = s.barbers.isEmpty ? null : s.barbers.first.id;
    var err = '';
    var busy = false;

    await showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setS) => AlertDialog(
      backgroundColor: kSurface,
      title: const Text('حساب جديد'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
        const SizedBox(height: 8),
        TextField(controller: code, textDirection: TextDirection.ltr,
          decoration: const InputDecoration(labelText: 'الكود', hintText: 'cashier / b6 ...')),
        const SizedBox(height: 8),
        TextField(controller: pin, keyboardType: TextInputType.number, obscureText: true,
          decoration: const InputDecoration(labelText: 'الرقم السري', helperText: '4 أرقام على الأقل')),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          for (final r in ['owner', 'cashier', 'barber'])
            ChoiceChip(
              label: Text(_roleAr(r), style: const TextStyle(fontSize: 12)),
              selected: role == r,
              selectedColor: kGold.withValues(alpha: 0.25),
              backgroundColor: kBg,
              onSelected: (_) => setS(() => role = r),
            ),
        ]),
        if (role == 'barber') ...[
          const SizedBox(height: 8),
          DropdownButtonHideUnderline(child: DropdownButton<String>(
            value: barberId, isExpanded: true, dropdownColor: kSurface,
            hint: const Text('الحلاق'),
            items: s.barbers.map((b) => DropdownMenuItem(value: b.id, child: Text('${b.name} · كرسي ${b.chair}'))).toList(),
            onChanged: (v) => setS(() => barberId = v),
          )),
        ],
        if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8),
          child: Text(err, style: const TextStyle(fontSize: 12, color: Colors.redAccent))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: busy ? null : () async {
            final c = code.text.trim().toLowerCase();
            if (name.text.trim().isEmpty) { setS(() => err = 'اكتب الاسم'); return; }
            if (!RegExp(r'^[a-z0-9]{2,20}$').hasMatch(c)) { setS(() => err = 'الكود حروف إنجليزي أو أرقام، من غير مسافات'); return; }
            if (pin.text.trim().length < 4) { setS(() => err = 'الرقم السري 4 أرقام على الأقل'); return; }
            setS(() { busy = true; err = ''; });
            try {
              await s.cloud!.createStaffAccount(
                code: c, pin: pin.text.trim(), name: name.text.trim(),
                role: role, barberId: role == 'barber' ? barberId : null,
              );
              if (context.mounted) Navigator.pop(context);
              s.logout();
            } catch (e) {
              setS(() { busy = false; err = 'مش اتعمل: $e'; });
            }
          },
          child: const Text('أنشئ'),
        ),
      ],
    )));
  }
}
