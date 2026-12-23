import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'store.dart';
import 'ui.dart';

/// إدارة الفريق (مدير ومساعد مدير، وفي وضع السحابة).
/// المدير بيدعو بالإيميل، والموظف بيعمل حسابه بنفسه بكود الدعوة.
class TeamScreen extends StatelessWidget {
  final AppStore store;
  const TeamScreen({super.key, required this.store});

  static String roleAr(String r) => switch (r) {
        'owner' => 'مدير',
        'assistant' => 'مساعد مدير',
        'cashier' => 'كاشير',
        'barber' => 'حلاق',
        'worker' => 'عامل',
        _ => r,
      };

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
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Section(title: 'الحسابات', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('كل واحد بيدخل بإيميله والباسورد اللي اختاره بنفسه. الدور هنا هو اللي '
                'بيحدد هو بيشوف إيه: المدير ومساعده كل حاجة، الكاشير الكاشير والمخزن، '
                'الحلاق شغله هو بس، والعامل المخزن والخدمات.',
                style: TextStyle(fontSize: 12, color: kMuted, height: 1.6)),
            const SizedBox(height: 12),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: cloud.watchStaff(),
              builder: (context, snap) {
                final staff = snap.data ?? const <Map<String, dynamic>>[];
                if (staff.isEmpty) {
                  return const Text('مفيش حسابات لسه.', style: TextStyle(fontSize: 13, color: kMuted));
                }
                return Column(children: [for (final m in staff) _memberRow(s, m)]);
              },
            ),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg, padding: const EdgeInsets.symmetric(vertical: 12)),
              onPressed: () => _invite(context, s),
              icon: const Icon(Icons.person_add_alt, size: 18),
              label: const Text('دعوة موظف جديد'),
            )),
          ]))),
          const SizedBox(height: 12),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: cloud.watchInvites(),
            builder: (context, snap) {
              final all = snap.data ?? const <Map<String, dynamic>>[];
              final open = all.where((i) => i['used'] != true).toList();
              if (open.isEmpty) return const SizedBox.shrink();
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Section(title: 'دعوات مستنية (${open.length})', child: Card0(child: Column(children: [
                  for (final i in open) _inviteRow(context, i),
                ]))),
                const SizedBox(height: 12),
              ]);
            },
          ),
          const OpenChip('الموظف الجديد بيفتح البرنامج، يدوس «عندي دعوة من المدير»، ويكتب كود الدعوة '
              'وإيميله هو والباسورد اللي يعجبه. الدعوة مربوطة بالإيميل، فمحدش غير صاحبها يقدر يستخدمها.'),
        ]),
      ))),
    );
  }

  Widget _memberRow(AppStore s, Map<String, dynamic> m) {
    final role = m['role'] as String? ?? '';
    final active = m['active'] != false;
    final sub = [
      if ((m['email'] as String? ?? '').isNotEmpty) m['email'] as String,
      if ((m['code'] as String? ?? '').isNotEmpty) m['code'] as String,
      if (m['barberId'] != null) 'كرسي ${_chairOf(s, m['barberId'] as String)}',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: (active ? kGold : kMuted).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999)),
          child: Text(roleAr(role), style: TextStyle(fontSize: 10, color: active ? kGold : kMuted)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m['name'] as String? ?? '', style: const TextStyle(fontSize: 13, color: kSilver)),
          if (sub.isNotEmpty)
            Text(sub, style: const TextStyle(fontSize: 11, color: kMuted)),
        ])),
        if (!active) const Text('موقوف', style: TextStyle(fontSize: 11, color: Colors.redAccent)),
      ]),
    );
  }

  Widget _inviteRow(BuildContext context, Map<String, dynamic> i) {
    final code = i['id'] as String? ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: kGold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
          child: Text(roleAr(i['role'] as String? ?? ''), style: const TextStyle(fontSize: 10, color: kGold)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(i['email'] as String? ?? '', style: const TextStyle(fontSize: 12, color: kSilver)),
          Text('الكود: $code', style: const TextStyle(fontSize: 11, color: kMuted, letterSpacing: 1)),
        ])),
        IconButton(
          tooltip: 'انسخ الكود',
          icon: const Icon(Icons.copy, size: 16, color: kMuted),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: code));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('الكود اتنسخ. ابعته للموظف.')));
          },
        ),
      ]),
    );
  }

  String _chairOf(AppStore s, String barberId) {
    for (final b in s.barbers) {
      if (b.id == barberId) return '${b.chair}';
    }
    return '-';
  }

  Future<void> _invite(BuildContext context, AppStore s) async {
    final name = TextEditingController();
    final email = TextEditingController();
    var role = 'barber';
    String? barberId = s.barbers.isEmpty ? null : s.barbers.first.id;
    var err = '';
    var busy = false;
    // مساعد المدير بيضيف كاشير/حلاق/عامل. المدير بس هو اللي بيضيف مدير أو مساعد.
    final roles = <String>[
      if (s.isOwner) 'owner',
      if (s.isOwner) 'assistant',
      'cashier', 'barber', 'worker',
    ];

    await showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setS) => AlertDialog(
      backgroundColor: kSurface,
      title: const Text('دعوة موظف جديد'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
        const SizedBox(height: 8),
        TextField(controller: email, textDirection: TextDirection.ltr, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'إيميله', hintText: 'name@example.com')),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 6, children: [
          for (final r in roles)
            ChoiceChip(
              label: Text(roleAr(r), style: const TextStyle(fontSize: 12)),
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
            final mail = email.text.trim().toLowerCase();
            if (name.text.trim().isEmpty) { setS(() => err = 'اكتب الاسم'); return; }
            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(mail)) {
              setS(() => err = 'اكتب إيميل صحيح'); return;
            }
            if (role == 'barber' && barberId == null) { setS(() => err = 'اختار الحلاق'); return; }
            setS(() { busy = true; err = ''; });
            try {
              final code = await s.cloud!.createInvite(
                email: mail, name: name.text.trim(), role: role,
                barberId: role == 'barber' ? barberId : null,
              );
              if (!context.mounted) return;
              Navigator.pop(context);
              await _showCode(context, mail, role, code);
            } catch (e) {
              setS(() { busy = false; err = 'مش اتعملت: $e'; });
            }
          },
          child: const Text('اعمل الدعوة'),
        ),
      ],
    )));
  }

  Future<void> _showCode(BuildContext context, String email, String role, String code) {
    return showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: kSurface,
      title: const Text('الدعوة جاهزة'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${roleAr(role)} · $email', style: const TextStyle(fontSize: 12, color: kMuted)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(code,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 6, color: kGold))),
        ),
        const SizedBox(height: 12),
        const Text('ابعت الكود ده للموظف. هو بيفتح البرنامج، يدوس «عندي دعوة من المدير»، '
            'ويكتب الكود ده وإيميله بالظبط والباسورد اللي يعجبه.',
            style: TextStyle(fontSize: 12, color: kSilver, height: 1.6)),
      ]),
      actions: [
        TextButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: code));
            Navigator.pop(ctx);
          },
          child: const Text('انسخ الكود', style: TextStyle(color: kGold)),
        ),
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('تمام')),
      ],
    ));
  }
}
