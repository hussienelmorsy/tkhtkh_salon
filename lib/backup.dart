// نسخة احتياطية بصيغة Excel: تلات شيتات، هيدر عريض، اتجاه من اليمين،
// والتواريخ والأرقام متخزنة كقيم حقيقية مش نص.
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'models.dart';
import 'store.dart';
import 'xlsx.dart';

XSheet _customersSheet(AppStore s) {
  final rows = <List<XCell>>[
    [
      XCell.head('الاسم'), XCell.head('الموبايل'), XCell.head('الأختام'),
      XCell.head('مرات الغياب'), XCell.head('الميلاد'), XCell.head('الحلاق المفضل'),
      XCell.head('آخر زيارة'),
    ],
  ];
  final lastVisit = <String, DateTime>{};
  for (final inv in s.invoices) {
    final prev = lastVisit[inv.customerId];
    if (prev == null || inv.at.isAfter(prev)) lastVisit[inv.customerId] = inv.at;
  }
  for (final c in s.customers) {
    final birth = (c.birthMonth == 0 || c.birthDay == 0)
        ? ''
        : '${c.birthDay.toString().padLeft(2, '0')}/${c.birthMonth.toString().padLeft(2, '0')}';
    final barber = s.barbers.where((b) => b.id == c.barberId).map((b) => b.name).firstOrNull ?? '';
    final lv = lastVisit[c.id];
    rows.add([
      XCell.text(c.name), XCell.text(c.phone), XCell.num(c.stamps),
      XCell.num(c.noShows), XCell.text(birth), XCell.text(barber),
      lv == null ? const XCell.text('') : XCell.day(lv),
    ]);
  }
  return XSheet(name: 'الزباين', widths: [26, 16, 10, 12, 12, 16, 14], rows: rows);
}

XSheet _invoicesSheet(AppStore s) {
  final rows = <List<XCell>>[
    [
      XCell.head('التاريخ'), XCell.head('الزبون'), XCell.head('الحلاق'),
      XCell.head('الخدمات'), XCell.head('الإجمالي'), XCell.head('العمولة'),
      XCell.head('طريقة الدفع'),
    ],
  ];
  final list = [...s.invoices]..sort((a, b) => b.at.compareTo(a.at));
  for (final inv in list) {
    final barbers = inv.lines
        .expand((l) => l.parts)
        .map((p) => p.barberName)
        .toSet()
        .join(' + ');
    final services = inv.lines.map((l) => l.serviceName).join(' + ');
    final commission = inv.lines
        .expand((l) => l.parts)
        .fold<double>(0, (a, p) => a + p.commission);
    rows.add([
      XCell.day(inv.at), XCell.text(inv.customerName), XCell.text(barbers),
      XCell.text(services), XCell.num(inv.total), XCell.num(double.parse(commission.toStringAsFixed(2))),
      XCell.text(inv.payment),
    ]);
  }
  return XSheet(name: 'الفواتير', widths: [14, 22, 18, 34, 12, 12, 14], rows: rows);
}

XSheet _summarySheet(AppStore s) {
  final month = DateTime.now();
  final report = s.monthReport(month);
  final from = DateTime(month.year, month.month, 1);
  final to = DateTime(month.year, month.month + 1, 1);

  // الزبون الجديد: أول فاتورة ليه وقعت في الشهر ده.
  final firstInvoice = <String, DateTime>{};
  for (final inv in s.invoices) {
    final prev = firstInvoice[inv.customerId];
    if (prev == null || inv.at.isBefore(prev)) firstInvoice[inv.customerId] = inv.at;
  }
  final newCustomers = firstInvoice.values
      .where((d) => !d.isBefore(from) && d.isBefore(to))
      .length;

  // أكتر خدمة مطلوبة الشهر ده.
  final counts = <String, int>{};
  for (final inv in s.invoices) {
    if (inv.at.isBefore(from) || !inv.at.isBefore(to)) continue;
    for (final l in inv.lines) {
      counts[l.serviceName] = (counts[l.serviceName] ?? 0) + 1;
    }
  }
  var top = '';
  var topCount = 0;
  for (final e in counts.entries) {
    if (e.value > topCount) { top = e.key; topCount = e.value; }
  }

  final rows = <List<XCell>>[
    [XCell.head('البند'), XCell.head('القيمة')],
    [const XCell.text('الشهر'), XCell.text('${month.month}/${month.year}')],
    [const XCell.text('إجمالي الشهر'), XCell.num(report['revenue'] as int)],
    [const XCell.text('عمولات الحلاقين'), XCell.num((report['commissions'] as double).round())],
    [const XCell.text('المصروفات'), XCell.num(report['expensesTotal'] as int)],
    [const XCell.text('الصافي'), XCell.num((report['net'] as double).round())],
    [const XCell.text('عدد الفواتير'), XCell.num(report['invoices'] as int)],
    [const XCell.text('عدد الزباين الجدد'), XCell.num(newCustomers)],
    [const XCell.text('أكتر خدمة مطلوبة'), XCell.text(top.isEmpty ? '—' : '$top ($topCount)')],
  ];
  return XSheet(name: 'ملخص', widths: [26, 22], rows: rows);
}

Uint8List buildBackup(AppStore s) =>
    buildXlsx([_customersSheet(s), _invoicesSheet(s), _summarySheet(s)]);

/// بيكتب الملف في مجلد مؤقت ويرجّع مساره، وبعده بيتفتح شيت المشاركة.
Future<String> writeBackupFile(AppStore s) async {
  final dir = await getTemporaryDirectory();
  final now = DateTime.now();
  final name = 'tkhtkh-backup-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.xlsx';
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(buildBackup(s), flush: true);
  return file.path;
}

Future<void> shareBackup(AppStore s) async {
  final path = await writeBackupFile(s);
  await Share.shareXFiles(
    [XFile(path, mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')],
    subject: 'نسخة احتياطية · تخ تخ',
    text: 'نسخة احتياطية من بيانات صالون تخ تخ',
  );
}
