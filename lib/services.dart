import 'package:flutter/material.dart';
import 'models.dart';
import 'store.dart';
import 'ui.dart';

// شاشة المالك: الخدمات والتسعيرة.
// القائمة دي هي المصدر الوحيد: الحلاق بيختار منها، والكاشير بيحصّل بنفس السعر والمدة.
class ServicesScreen extends StatelessWidget {
  final AppStore store;
  const ServicesScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final s = store;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Section(title: 'الخدمات والتسعيرة', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('دي قائمة خدمات الصالون وأسعارها ومدتها. الحلاق بيسجل اللي عمله من القائمة دي، '
            'والكاشير بيحصّل بنفس السعر اللي هنا. لو غيّرت سعر أو مدة، التغيير بيمشي على الجديد.',
            style: TextStyle(fontSize: 12, color: kMuted, height: 1.6)),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg, padding: const EdgeInsets.symmetric(vertical: 12)),
          onPressed: () => serviceDialog(context, s),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('خدمة جديدة'),
        )),
      ]))),
      const SizedBox(height: 16),
      Section(title: 'الخدمات (${s.services.length})', child: s.services.isEmpty
          ? const Card0(child: Text('مفيش خدمات. ضيف أول خدمة عشان الحلاق يقدر يسجل شغله.', style: TextStyle(color: kMuted, fontSize: 13)))
          : Column(children: [
              for (final sv in s.services)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card0(pad: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: Row(children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: kGold.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.content_cut, size: 18, color: kGold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(sv.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kSilver)),
                      const SizedBox(height: 3),
                      Text('${money(sv.price)} · ${sv.minutes} دقيقة', style: const TextStyle(fontSize: 12, color: kMuted)),
                    ])),
                    IconButton(
                      tooltip: 'تعديل',
                      icon: const Icon(Icons.edit_outlined, size: 18, color: kGold),
                      onPressed: () => serviceDialog(context, s, existing: sv),
                    ),
                    IconButton(
                      tooltip: 'حذف',
                      icon: const Icon(Icons.delete_outline, size: 18, color: kMuted),
                      onPressed: () => _confirmDelete(context, s, sv),
                    ),
                  ])),
                ),
            ])),
      const SizedBox(height: 8),
      const OpenChip('الأسعار والمدد بتتحدد هنا بس. مفيش قائمة ثابتة في البرنامج.'),
    ]);
  }

  void _confirmDelete(BuildContext context, AppStore s, Service sv) {
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: kSurface,
      title: Text('حذف «${sv.name}»؟'),
      content: const Text('الخدمة هتتشال من قائمة الحلاق، وأي تذكرة لسه عند الكاشير فيها الخدمة دي هتتشال منها.',
          style: TextStyle(fontSize: 13)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () { s.deleteService(sv.id); Navigator.pop(context); },
          child: const Text('احذف'),
        ),
      ],
    ));
  }
}

/// نافذة إضافة/تعديل خدمة: اسم، سعر، مدة بالدقايق.
Future<void> serviceDialog(BuildContext context, AppStore s, {Service? existing}) async {
  final name = TextEditingController(text: existing?.name ?? '');
  final price = TextEditingController(text: existing == null ? '' : '${existing.price}');
  final minutes = TextEditingController(text: existing == null ? '30' : '${existing.minutes}');
  var err = '';
  await showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setS) => AlertDialog(
    backgroundColor: kSurface,
    title: Text(existing == null ? 'خدمة جديدة' : 'تعديل خدمة'),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: name, autofocus: true,
        decoration: const InputDecoration(labelText: 'اسم الخدمة', hintText: 'قص شعر، استشوار، ماسك...')),
      const SizedBox(height: 8),
      TextField(controller: price, keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'السعر (جنيه)')),
      const SizedBox(height: 8),
      TextField(controller: minutes, keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'المدة (دقيقة)')),
      const SizedBox(height: 8),
      const Text('المدة بتظهر في المواعيد، والسعر هو اللي الكاشير بيحصّل بيه.',
          style: TextStyle(fontSize: 11, color: kMuted)),
      if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8),
        child: Text(err, style: const TextStyle(fontSize: 12, color: Colors.redAccent))),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
        onPressed: () async {
          final n = name.text.trim();
          final p = int.tryParse(price.text.trim());
          final m = int.tryParse(minutes.text.trim());
          if (n.isEmpty) { setS(() => err = 'اكتب اسم الخدمة'); return; }
          if (p == null || p < 0) { setS(() => err = 'اكتب سعر صحيح بالجنيه'); return; }
          if (m == null || m < 1) { setS(() => err = 'اكتب مدة صحيحة بالدقايق'); return; }
          if (existing == null) {
            await s.addService(n, p, m);
          } else {
            await s.updateService(existing.id, name: n, price: p, minutes: m);
          }
          if (context.mounted) Navigator.pop(context);
        },
        child: const Text('احفظ'),
      ),
    ],
  )));
}

// شاشة الحلاق: يسجل اللي عمله باختيار الخدمات من قائمة المالك.
class BarberServicePicker extends StatefulWidget {
  final AppStore store;
  final String? initialCustomerId;
  final List<String> initialServiceIds;
  const BarberServicePicker({super.key, required this.store,
      this.initialCustomerId, this.initialServiceIds = const []});
  @override
  State<BarberServicePicker> createState() => _BarberServicePickerState();
}

class _BarberServicePickerState extends State<BarberServicePicker> {
  String? customerId;
  late final Set<String> picked = {...widget.initialServiceIds};

  @override
  void initState() {
    super.initState();
    customerId = widget.initialCustomerId;
  }

  int get total => picked.fold<int>(0, (a, id) => a + (widget.store.serviceById(id)?.price ?? 0));
  int get mins => picked.fold<int>(0, (a, id) => a + (widget.store.serviceById(id)?.minutes ?? 0));

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        bottom: const PreferredSize(preferredSize: Size.fromHeight(6), child: BarberPole()),
        leading: const BackButton(color: kSilver),
        title: const Text('سجّل خدمة', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Section(title: 'الزبون', child: Card0(child: CustomerSearch(
            store: s,
            selectedId: customerId,
            onPick: (v) => setState(() => customerId = v),
          ))),
          const SizedBox(height: 16),
          Section(title: 'الخدمات اللي عملتها', child: s.services.isEmpty
              ? const Card0(child: Text('قائمة الخدمات فاضية. المالك لسه مضافش خدمات.', style: TextStyle(color: kMuted, fontSize: 13)))
              : Wrap(spacing: 10, runSpacing: 10, children: [
                  for (final sv in s.services)
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => setState(() {
                        if (!picked.remove(sv.id)) picked.add(sv.id);
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: picked.contains(sv.id) ? kGold.withValues(alpha: 0.22) : kSurface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: picked.contains(sv.id) ? kGold : Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(picked.contains(sv.id) ? Icons.check_circle : Icons.circle_outlined,
                              size: 16, color: picked.contains(sv.id) ? kGold : kMuted),
                          const SizedBox(width: 8),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(sv.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                                color: picked.contains(sv.id) ? kGold : kSilver)),
                            const SizedBox(height: 2),
                            Text('${sv.minutes} دقيقة · ${money(sv.price)}', style: const TextStyle(fontSize: 11, color: kMuted)),
                          ]),
                        ]),
                      ),
                    ),
                ])),
          const SizedBox(height: 16),
          Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('${picked.length} خدمة', style: const TextStyle(fontSize: 13, color: kMuted)),
              const Spacer(),
              Text('$mins دقيقة', style: const TextStyle(fontSize: 13, color: kMuted)),
              const SizedBox(width: 12),
              Text(money(total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kGold)),
            ]),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg, padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: (customerId == null || picked.isEmpty) ? null : () async {
                await s.addTicket(
                  customerId: customerId!,
                  barberId: s.barberId!,
                  serviceIds: picked.toList(),
                );
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('الخدمة وصلت للكاشير، مستنية الحساب')));
              },
              child: const Text('سلّم للكاشير'),
            )),
            const SizedBox(height: 8),
            const Text('الكاشير بيشوف الخدمات دي جاهزة ويحصّل عليها. مفيش كتابة ولا تسعير من عندك.',
                style: TextStyle(fontSize: 11, color: kMuted)),
          ])),
        ]),
      ))),
    );
  }
}

/// إضافة زبون جديد بسرعة من شاشة الحلاق.
Future<String?> newCustomerDialog(BuildContext context, AppStore s, {String? prefillPhone}) async {
  final digits = (prefillPhone ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  final looksPhone = digits.length >= 4;
  final name = TextEditingController(text: looksPhone ? '' : (prefillPhone ?? ''));
  final phone = TextEditingController(text: looksPhone ? digits : '');
  var err = '';
  return showDialog<String>(context: context, builder: (_) => StatefulBuilder(builder: (context, setS) => AlertDialog(
    backgroundColor: kSurface,
    title: const Text('زبون جديد'),
    content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: 'الاسم')),
      const SizedBox(height: 8),
      TextField(controller: phone, keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'الموبايل (اختياري)')),
      if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8),
        child: Text(err, style: const TextStyle(fontSize: 12, color: Colors.redAccent))),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
        onPressed: () async {
          if (name.text.trim().isEmpty) { setS(() => err = 'اكتب اسم الزبون'); return; }
          final c = await s.addCustomer(name.text, phone.text);
          if (context.mounted) Navigator.pop(context, c.id);
        },
        child: const Text('ضيف'),
      ),
    ],
  )));
}
