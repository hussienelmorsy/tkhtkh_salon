import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'models.dart';
import 'store.dart';
import 'ui.dart';

/// رقم مصري 010xxxxxxxx → 2010xxxxxxxx لواتساب
String waPhone(String raw) {
  var p = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (p.startsWith('00')) p = p.substring(2);
  if (p.startsWith('0')) p = '2$p';
  else if (!p.startsWith('20')) p = '20$p';
  return p;
}

class MessagesScreen extends StatefulWidget {
  final AppStore store;
  const MessagesScreen({super.key, required this.store});
  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final occasion = TextEditingController(text: 'عرض العيد');
  final body = TextEditingController(
      text: 'يا {الاسم}، كل سنة وانت طيب من تخ تخ 💈 عرض خاص لك، خصم {الخصم}% لحد {المدة} يوم.');
  int discountPct = 10;
  int validDays = 7;
  String audience = 'كل الزباين';

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final now = DateTime.now();
    final bdays = s.birthdaysIn(now.month);
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kBg, title: const Text('رسائل الزباين')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Section(title: 'ميلاد الشهر', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('خصم الميلاد ${s.birthdayDiscountPct}% وصلاحيته ${s.birthdayValidDays} أيام، وثابت لكل الزباين.',
              style: const TextStyle(fontSize: 12, color: kGold)),
          const SizedBox(height: 10),
          if (bdays.isEmpty)
            const Text('مفيش زباين ميلادهم الشهر ده', style: TextStyle(fontSize: 12, color: kMuted))
          else
            for (final c in bdays)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
                const Icon(Icons.cake_outlined, size: 16, color: kGold),
                const SizedBox(width: 8),
                Expanded(child: Text('${c.name} · ${c.birthDay}/${c.birthMonth}',
                    style: const TextStyle(fontSize: 13))),
                TextButton(
                  onPressed: () => _prepareBirthday(s, c),
                  child: const Text('جهّز رسالة', style: TextStyle(fontSize: 12, color: kGold)),
                ),
              ])),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'رسالة مناسبة أو عرض', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(controller: occasion,
              decoration: const InputDecoration(labelText: 'المناسبة (مثال: العيد، رمضان)')),
          const SizedBox(height: 8),
          TextField(controller: body, maxLines: 4,
              decoration: const InputDecoration(labelText: 'نص الرسالة')),
          const SizedBox(height: 4),
          const Text('{الاسم} و{الخصم} و{المدة} بيتغيروا لكل زبون لوحده.',
              style: TextStyle(fontSize: 11, color: kMuted)),
          const SizedBox(height: 8),
          Row(children: [
            const Text('الخصم', style: TextStyle(fontSize: 12, color: kMuted)),
            IconButton(onPressed: () => setState(() => discountPct = (discountPct + 5).clamp(0, 50)),
                icon: const Icon(Icons.add, size: 16)),
            Text('$discountPct%', style: const TextStyle(fontWeight: FontWeight.w700)),
            IconButton(onPressed: () => setState(() => discountPct = (discountPct - 5).clamp(0, 50)),
                icon: const Icon(Icons.remove, size: 16)),
            const SizedBox(width: 8),
            const Text('صلاحية', style: TextStyle(fontSize: 12, color: kMuted)),
            IconButton(onPressed: () => setState(() => validDays = (validDays + 1).clamp(1, 60)),
                icon: const Icon(Icons.add, size: 16)),
            Text('$validDays يوم', style: const TextStyle(fontWeight: FontWeight.w700)),
            IconButton(onPressed: () => setState(() => validDays = (validDays - 1).clamp(1, 60)),
                icon: const Icon(Icons.remove, size: 16)),
          ]),
          const SizedBox(height: 8),
          DropdownButtonHideUnderline(child: DropdownButton<String>(
            value: audience, isExpanded: true, dropdownColor: kSurface,
            items: const [
              DropdownMenuItem(value: 'كل الزباين', child: Text('كل الزباين')),
              DropdownMenuItem(value: 'أصحاب كارت كامل', child: Text('أصحاب كارت الولاء الكامل')),
              DropdownMenuItem(value: 'ميلاد الشهر', child: Text('ميلاد الشهر')),
            ],
            onChanged: (v) => setState(() => audience = v ?? audience),
          )),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
            onPressed: () => _prepareOccasion(s),
            child: const Text('جهّز الرسائل'),
          )),
        ]))),
        const SizedBox(height: 16),
        Section(title: 'الرسائل المجهزة', child: Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (s.messages.isEmpty)
            const Text('مفيش رسائل لسه', style: TextStyle(fontSize: 12, color: kMuted))
          else
            for (final m in s.messages.reversed.take(12))
              Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(m.customerName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                  Text(m.kind == 'birthday' ? 'ميلاد' : 'مناسبة', style: const TextStyle(fontSize: 10, color: kGold)),
                  const Spacer(),
                  Text(m.status, style: const TextStyle(fontSize: 10, color: kMuted)),
                ]),
                Text(m.text, style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6)),
                Row(children: [
                  TextButton(
                    onPressed: () async {
                      final c = s.customerOrNull(m.customerId);
                      if (c == null) return;
                      final url = Uri.parse('https://wa.me/${waPhone(c.phone)}?text=${Uri.encodeComponent(m.text)}');
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                      await s.markMessageSent(m.id);
                    },
                    child: const Text('افتح واتساب', style: TextStyle(fontSize: 11, color: kGold)),
                  ),
                  TextButton(
                    onPressed: () => s.markMessageSent(m.id),
                    child: const Text('اتعلم اتبعتت', style: TextStyle(fontSize: 11, color: kMuted)),
                  ),
                ]),
              ])),
        ]))),
        const OpenChip('الإرسال بيتم من واتساب على الموبايل. الإرسال التلقائي في الخلفية محتاج واتساب بيزنس API.'),
      ]),
    );
  }

  String _fill(String template, Customer c, int pct, int days) => template
      .replaceAll('{الاسم}', c.name)
      .replaceAll('{الخصم}', '$pct')
      .replaceAll('{المدة}', '$days');

  Future<void> _prepareBirthday(AppStore s, Customer c) async {
    final text = 'كل سنة وانت طيب يا ${c.name} 🎂 خصم ${s.birthdayDiscountPct}% على حلاقتك، ساري ${s.birthdayValidDays} يوم. تخ تخ 💈';
    await s.prepareMessage(c, 'birthday', text);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرسالة اتجهزت')));
  }

  Future<void> _prepareOccasion(AppStore s) async {
    var list = s.customers;
    if (audience == 'أصحاب كارت كامل') {
      list = s.customers.where((c) => c.stamps >= s.loyaltyTarget).toList();
    } else if (audience == 'ميلاد الشهر') {
      list = s.birthdaysIn(DateTime.now().month);
    }
    for (final c in list) {
      await s.prepareMessage(c, 'occasion', _fill(body.text, c, discountPct, validDays));
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('اتجهزت ${list.length} رسالة')));
    }
  }
}
