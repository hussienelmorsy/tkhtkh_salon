import 'package:flutter/material.dart';
import 'models.dart';
import 'store.dart';
import 'ui.dart';

class AccountsScreen extends StatefulWidget {
  final AppStore store;
  const AccountsScreen({super.key, required this.store});
  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  int seg = 0;
  DateTime month = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    return ListView(padding: const EdgeInsets.all(16), children: [
      SegmentedButton<int>(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: kGold.withValues(alpha: 0.22),
          selectedForegroundColor: kGold,
          foregroundColor: kMuted,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          textStyle: const TextStyle(fontSize: 12),
        ),
        segments: const [
          ButtonSegment(value: 0, label: Text('الشهر')),
          ButtonSegment(value: 1, label: Text('المصروفات')),
          ButtonSegment(value: 2, label: Text('المخزن')),
          ButtonSegment(value: 3, label: Text('المعدات')),
        ],
        selected: {seg},
        onSelectionChanged: (v) => setState(() => seg = v.first),
      ),
      const SizedBox(height: 14),
      if (seg == 0) ..._monthView(s),
      if (seg == 1) ..._expensesView(s),
      if (seg == 2) ..._stockView(s),
      if (seg == 3) ..._equipmentView(s),
    ]);
  }

  // ---------- الشهر ----------

  List<Widget> _monthView(AppStore s) {
    final r = s.monthReport(month);
    final net = r['net'] as double;
    return [
      Row(children: [
        IconButton(onPressed: () => setState(() => month = DateTime(month.year, month.month - 1, 1)), icon: const Icon(Icons.chevron_right)),
        Expanded(child: Text('شهر ${month.month} / ${month.year}',
            textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
        IconButton(onPressed: () => setState(() => month = DateTime(month.year, month.month + 1, 1)), icon: const Icon(Icons.chevron_left)),
      ]),
      const SizedBox(height: 8),
      Card0(child: Column(children: [
        _bigRow('الإيراد', money(r['revenue'] as int)),
        _bigRow('عمولات الحلاقين', '- ${money(r['commissions'] as double)}'),
        _bigRow('المصروفات', '- ${money(r['expensesTotal'] as int)}'),
        const Divider(color: Color(0xFF26262A)),
        Row(children: [
          const Text('صافي الشهر', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const Spacer(),
          Text(money(net), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
              color: net >= 0 ? kGold : Colors.redAccent)),
        ]),
        const SizedBox(height: 8),
        Text('الإكراميات (${money(r['tips'] as int)}) بتتسلم للحلاقين، ومش داخلة في الحساب ده.',
            style: const TextStyle(fontSize: 11, color: kMuted)),
      ])),
      const SizedBox(height: 12),
      Card0(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('المصروفات بالفئة', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 10),
        for (final e in (r['byCat'] as Map<String, int>).entries)
          if (e.value > 0)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
              Text(e.key, style: const TextStyle(fontSize: 12, color: kMuted)),
              const Spacer(),
              Text(money(e.value), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ])),
        if ((r['expensesTotal'] as int) == 0)
          const Text('مفيش مصروفات مسجلة الشهر ده', style: TextStyle(fontSize: 12, color: kMuted)),
      ])),
      const SizedBox(height: 12),
      Text('${r['invoices']} فاتورة الشهر', style: const TextStyle(fontSize: 11, color: kMuted)),
      const Text('الصافي = الإيراد ناقص عمولات الحلاقين ناقص المصروفات، من غير أي خصم تاني.',
          style: TextStyle(fontSize: 11, color: kMuted)),
    ];
  }

  Widget _bigRow(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Text(l, style: const TextStyle(fontSize: 13, color: kMuted)),
          const Spacer(),
          Text(v, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
      );

  // ---------- المصروفات ----------

  List<Widget> _expensesView(AppStore s) {
    final list = s.expensesIn(month);
    return [
      Row(children: [
        const Text('مصروفات الشهر', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const Spacer(),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () => _expenseDialog(s),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('أضف مصروف', style: TextStyle(fontSize: 12)),
        ),
      ]),
      const SizedBox(height: 10),
      if (list.isEmpty)
        const Card0(child: Text('مفيش مصروفات الشهر ده', style: TextStyle(color: kMuted, fontSize: 13))),
      for (final e in list)
        Padding(padding: const EdgeInsets.only(bottom: 10), child: Card0(pad: const EdgeInsets.all(14), child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.category, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            Text(dstr(e.date), style: const TextStyle(fontSize: 11, color: kMuted)),
          ]),
          const SizedBox(width: 10),
          Expanded(child: Text(e.note, style: const TextStyle(fontSize: 12, color: kMuted))),
          Text(money(e.amount), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: kSilver)),
          IconButton(
            icon: const Icon(Icons.close, size: 16, color: kMuted),
            onPressed: () => s.removeExpense(e.id),
          ),
        ]))),
    ];
  }

  void _expenseDialog(AppStore s) {
    final amount = TextEditingController();
    final note = TextEditingController();
    var cat = expenseCategories.first;
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setS) => AlertDialog(
      backgroundColor: kSurface,
      title: const Text('مصروف جديد'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: amount, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'المبلغ')),
        const SizedBox(height: 10),
        DropdownButtonHideUnderline(child: DropdownButton<String>(
          value: cat, isExpanded: true, dropdownColor: kSurface,
          items: expenseCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) => setS(() => cat = v ?? cat),
        )),
        const SizedBox(height: 10),
        TextField(controller: note, decoration: const InputDecoration(labelText: 'ملاحظة')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () async {
            final v = int.tryParse(amount.text.trim()) ?? 0;
            if (v > 0) await s.addExpense(DateTime.now(), cat, v, note.text.trim());
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('احفظ')),
      ],
    )));
  }

  // ---------- المخزن ----------

  List<Widget> _stockView(AppStore s) {
    return [
      Row(children: [
        const Text('المخزن', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const Spacer(),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () => _stockItemDialog(s),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('صنف جديد', style: TextStyle(fontSize: 12)),
        ),
      ]),
      const SizedBox(height: 10),
      for (final it in s.stock)
        Padding(padding: const EdgeInsets.only(bottom: 10), child: Card0(pad: const EdgeInsets.all(14), child: Column(children: [
          InkWell(
            onTap: () => stockLogSheet(context, s, it),
            child: Row(children: [
            Expanded(child: Text(it.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
            Text('${it.qty} ${it.unit}',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800,
                    color: it.qty <= it.minQty ? Colors.redAccent : kGold)),
            const SizedBox(width: 6),
            const Icon(Icons.history, size: 14, color: kMuted),
          ])),
          if (it.qty <= it.minQty)
            const Padding(padding: EdgeInsets.only(top: 4), child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('قرب يخلص — اطلب تاني', style: TextStyle(fontSize: 11, color: Colors.redAccent)))),
          const SizedBox(height: 6),
          Row(children: [
            TextButton.icon(
              onPressed: () => _moveDialog(s, it, 'out'),
              icon: const Icon(Icons.remove_circle_outline, size: 16, color: kMuted),
              label: const Text('صرف', style: TextStyle(fontSize: 12, color: kMuted)),
            ),
            TextButton.icon(
              onPressed: () => _moveDialog(s, it, 'in'),
              icon: const Icon(Icons.add_circle_outline, size: 16, color: kGold),
              label: const Text('وارد', style: TextStyle(fontSize: 12, color: kGold)),
            ),
          ]),
        ]))),
      const SizedBox(height: 6),
      const Text('آخر حركة', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      const SizedBox(height: 8),
      for (final m in s.stockMoves.reversed.take(8))
        Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
          Icon(m.kind == 'out' ? Icons.arrow_upward : Icons.arrow_downward,
              size: 14, color: m.kind == 'out' ? kMuted : kGold),
          const SizedBox(width: 6),
          Expanded(child: Text('${m.itemName} · ${m.qty}', style: const TextStyle(fontSize: 12))),
          Text('${dstr(m.date)} · ${m.by}', style: const TextStyle(fontSize: 11, color: kMuted)),
        ])),
    ];
  }

  void _stockItemDialog(AppStore s) => stockItemDialog(context, s);

  void _moveDialog(AppStore s, StockItem it, String kind) {
    final qty = TextEditingController(text: '1');
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: kSurface,
      title: Text(kind == 'out' ? 'صرف ${it.name}' : 'وارد ${it.name}'),
      content: TextField(controller: qty, keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: 'الكمية (متاح ${it.qty} ${it.unit})')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () async {
            final v = int.tryParse(qty.text.trim()) ?? 0;
            if (kind == 'out') {
              await s.stockOut(it.id, v);
            } else {
              await s.stockIn(it.id, v);
            }
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('احفظ')),
      ],
    ));
  }

  // ---------- المعدات ----------

  List<Widget> _equipmentView(AppStore s) {
    return [
      Row(children: [
        const Text('المعدات', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const Spacer(),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () => _equipmentDialog(s),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('أضف معدة', style: TextStyle(fontSize: 12)),
        ),
      ]),
      const SizedBox(height: 10),
      for (final e in s.equipment)
        Padding(padding: const EdgeInsets.only(bottom: 10), child: Card0(pad: const EdgeInsets.all(14), child: Row(children: [
          const Icon(Icons.chair_outlined, size: 18, color: kMuted),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            Text('${dstr(e.boughtAt)}${e.note.isEmpty ? '' : ' · ${e.note}'}',
                style: const TextStyle(fontSize: 11, color: kMuted)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(money(e.cost), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            Text(e.condition, style: const TextStyle(fontSize: 11, color: kGold)),
          ]),
        ]))),
    ];
  }

  void _equipmentDialog(AppStore s) {
    final name = TextEditingController();
    final cost = TextEditingController();
    final note = TextEditingController();
    var cond = 'شغال';
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setS) => AlertDialog(
      backgroundColor: kSurface,
      title: const Text('معدة جديدة'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم المعدة')),
        TextField(controller: cost, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعر')),
        TextField(controller: note, decoration: const InputDecoration(labelText: 'ملاحظة')),
        const SizedBox(height: 8),
        Row(children: [
          for (final c in ['شغال', 'محتاجة صيانة', 'خارج الخدمة'])
            Padding(padding: const EdgeInsets.only(left: 6), child: ChoiceChip(
              label: Text(c, style: const TextStyle(fontSize: 11)),
              selected: cond == c,
              selectedColor: kGold.withValues(alpha: 0.25),
              backgroundColor: kBg,
              onSelected: (_) => setS(() => cond = c),
            )),
        ]),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () async {
            if (name.text.trim().isNotEmpty) {
              await s.addEquipment(name.text.trim(), DateTime.now(),
                  int.tryParse(cost.text.trim()) ?? 0, cond, note.text.trim());
            }
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('احفظ')),
      ],
    )));
  }
}

class CashierStockScreen extends StatelessWidget {
  final AppStore store;
  const CashierStockScreen({super.key, required this.store});
  @override
  Widget build(BuildContext context) {
    final s = store;
    final moves = s.movesOn(DateTime.now());
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        const Text('المخزن', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const Spacer(),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () => stockItemDialog(context, s),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('صنف جديد', style: TextStyle(fontSize: 12)),
        ),
      ]),
      const Text('اختار الصنف والكمية اللي اتاخدت، والسجل بيتحفظ بالوقت.',
          style: TextStyle(fontSize: 12, color: kMuted)),
      const SizedBox(height: 12),
      for (final it in s.stock)
        Padding(padding: const EdgeInsets.only(bottom: 10), child: Card0(pad: const EdgeInsets.all(14), child: Column(children: [
          InkWell(
            onTap: () => stockLogSheet(context, s, it),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(it.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text('متاح ${it.qty} ${it.unit}',
                    style: TextStyle(fontSize: 11, color: it.qty <= it.minQty ? Colors.redAccent : kMuted)),
              ])),
              const Icon(Icons.history, size: 14, color: kMuted),
            ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: it.qty > 0 ? kGold : kSurface,
                foregroundColor: it.qty > 0 ? kBg : kMuted,
              ),
              onPressed: it.qty > 0 ? () => _move(context, it, 'out') : null,
              child: const Text('صرف', style: TextStyle(fontSize: 12)),
            )),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: kGold,
                side: BorderSide(color: kGold.withValues(alpha: 0.4)),
              ),
              onPressed: () => _move(context, it, 'in'),
              child: const Text('وارد', style: TextStyle(fontSize: 12)),
            )),
          ]),
        ]))),
      const SizedBox(height: 8),
      const Text('اللي اتصرف النهاردة', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      const SizedBox(height: 8),
      if (moves.isEmpty)
        const Card0(child: Text('مفيش صرف النهاردة', style: TextStyle(color: kMuted, fontSize: 13)))
      else
        for (final m in moves)
          Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
            const Icon(Icons.arrow_upward, size: 14, color: kMuted),
            const SizedBox(width: 6),
            Expanded(child: Text(m.itemName, style: const TextStyle(fontSize: 12))),
            Text('${m.qty} · ${hhmm(m.date)} · ${m.by}', style: const TextStyle(fontSize: 11, color: kMuted)),
          ])),
    ]);
  }

  void _move(BuildContext context, StockItem it, String kind) {
    final qty = TextEditingController(text: '1');
    final note = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: kSurface,
      title: Text(kind == 'out' ? 'صرف ${it.name}' : 'وارد ${it.name}'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: qty, keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'الكمية (متاح ${it.qty} ${it.unit})')),
        TextField(controller: note, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)')),
        const SizedBox(height: 6),
        Text('التاريخ: ${dstr(DateTime.now())}', style: const TextStyle(fontSize: 11, color: kMuted)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
          onPressed: () async {
            final v = int.tryParse(qty.text.trim()) ?? 0;
            var ok = true;
            if (kind == 'out') {
              ok = await store.stockOut(it.id, v);
            } else {
              await store.stockIn(it.id, v, note: note.text.trim());
            }
            if (context.mounted) {
              Navigator.pop(context);
              if (kind == 'out' && !ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('الكمية أكبر من المتاح')));
              }
            }
          }, child: const Text('احفظ')),
      ],
    ));
  }
}

/// سجل حركة صنف واحد: اللي دخل واللي اتصرف، بالتاريخ واللي عمله.
void stockLogSheet(BuildContext context, AppStore store, StockItem item) {
  final moves = store.movesOf(item.id);
  final inQty = moves.where((m) => m.kind == 'in').fold<int>(0, (a, m) => a + m.qty);
  final outQty = moves.where((m) => m.kind == 'out').fold<int>(0, (a, m) => a + m.qty);
  showModalBottomSheet(
    context: context,
    backgroundColor: kSurface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('دخل ${inQty} ${item.unit} · اتصرف ${outQty} ${item.unit} · متاح ${item.qty}',
            style: const TextStyle(fontSize: 12, color: kMuted)),
        const SizedBox(height: 12),
        if (moves.isEmpty)
          const Text('مفيش حركة لسه', style: TextStyle(fontSize: 12, color: kMuted))
        else
          for (final m in moves.take(10))
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
              Icon(m.kind == 'out' ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 14, color: m.kind == 'out' ? kMuted : kGold),
              const SizedBox(width: 6),
              Text(m.kind == 'out' ? 'صرف' : 'وارد', style: const TextStyle(fontSize: 12)),
              const SizedBox(width: 8),
              Expanded(child: Text('${m.qty} ${item.unit}', style: const TextStyle(fontSize: 12, color: kSilver))),
              Text('${dstr(m.date)} · ${m.by}', style: const TextStyle(fontSize: 11, color: kMuted)),
            ])),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('تمام', style: TextStyle(color: kGold)),
        )),
      ]),
    ),
  );
}

/// إضافة صنف جديد للمخزن. المالك والكاشير بيستخدموا نفس الشاشة.
void stockItemDialog(BuildContext context, AppStore s) {
  final name = TextEditingController();
  final unit = TextEditingController(text: 'علبة');
  final qty = TextEditingController();
  final minQty = TextEditingController(text: '2');
  showDialog(context: context, builder: (_) => AlertDialog(
    backgroundColor: kSurface,
    title: const Text('صنف جديد'),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الصنف')),
      TextField(controller: unit, decoration: const InputDecoration(labelText: 'الوحدة (علبة/زجاجة/باكو)')),
      TextField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية')),
      TextField(controller: minQty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'أقل كمية قبل التنبيه')),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
      FilledButton(style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kBg),
        onPressed: () async {
          if (name.text.trim().isNotEmpty) {
            await s.addStockItem(name.text.trim(), unit.text.trim(),
                int.tryParse(qty.text.trim()) ?? 0, int.tryParse(minQty.text.trim()) ?? 2);
          }
          if (context.mounted) Navigator.pop(context);
        }, child: const Text('احفظ')),
    ],
  ));
}
