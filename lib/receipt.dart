import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'models.dart';
import 'store.dart';

const shopPhone = '01281010770';
const shopAddress = 'شارع الامين والبلديه، بجوار الاسكندراني';

String _two(int v) => v.toString().padLeft(2, '0');

String _stamp(DateTime d) =>
    '${_two(d.day)}/${_two(d.month)}/${d.year} · ${_two(d.hour)}:${_two(d.minute)}';

/// فاتورة 80 مم للطابعة الحرارية. الطباعة اختيارية، والفاتورة بتتحفظ في النظام
/// سواء اطُبعت أو لأ.
Future<pw.Document> buildReceipt(AppStore store, Invoice inv) async {
  final reg = pw.Font.ttf(await rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Amiri-Bold.ttf'));
  final logoBytes = await rootBundle.load('assets/logo_black.png');
  final logo = pw.MemoryImage(logoBytes.buffer.asUint8List());
  final doc = pw.Document();
  final row = (String a, String b, {bool strong = false}) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(a, style: pw.TextStyle(font: strong ? bold : reg, fontSize: strong ? 11 : 9)),
          pw.Text(b, style: pw.TextStyle(font: strong ? bold : reg, fontSize: strong ? 11 : 9)),
        ],
      );

  doc.addPage(pw.Page(
    pageFormat: const PdfPageFormat(80 * PdfPageFormat.mm, double.infinity, marginAll: 8),
    build: (ctx) => pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        pw.Center(child: pw.Image(logo, width: 58, height: 58)),
        pw.SizedBox(height: 3),
        pw.Center(child: pw.Text('TKHTKH',
            style: pw.TextStyle(font: bold, fontSize: 13, letterSpacing: 2.2))),
        pw.SizedBox(height: 4),
        pw.Divider(height: 8),
        row('فاتورة رقم', inv.id.substring(inv.id.length > 6 ? inv.id.length - 6 : 0)),
        row('التاريخ', _stamp(inv.at)),
        row('الزبون', inv.customerName),
        pw.Divider(height: 8),
        for (final l in inv.lines) ...[
          row(l.serviceName, '${l.price} ج', strong: true),
          for (final p in l.parts)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Text(
                '${p.barberName}${l.parts.length > 1 ? ' (${(p.share * 100).round()}%)' : ''}',
                style: pw.TextStyle(font: reg, fontSize: 8),
              ),
            ),
        ],
        pw.Divider(height: 8),
        if (inv.discount > 0) row('خصم', '- ${inv.discount} ج'),
        if (inv.tip > 0) row('إكرامية', '${inv.tip} ج'),
        row('الإجمالي', '${inv.total} ج', strong: true),
        pw.SizedBox(height: 4),
        row('الدفع', inv.payment),
        if (inv.isReward) row('زيارة مكافأة', 'الكارت اتصفر'),
        pw.Divider(height: 8),
        pw.Center(child: pw.Text('نورتنا', style: pw.TextStyle(font: bold, fontSize: 10))),
        pw.SizedBox(height: 2),
        pw.Center(child: pw.Text(shopPhone, style: pw.TextStyle(font: reg, fontSize: 8))),
        pw.Center(child: pw.Text(shopAddress, style: pw.TextStyle(font: reg, fontSize: 7))),
      ]),
    ),
  ));
  return doc;
}

/// الطباعة: على الديسكتوب بتفتح شاشة الطباعة بتاعة النظام، وعلى الموبايل
/// (Chrome / Samsung Internet) المتصفح بيمنع نافذة طباعة بتتفتح بعد انتظار
/// وبتطلع صفحة فاضية، فبننزل الـ PDF والمستخدم يفتحه ويطبع منه.
/// الفاتورة محفوظة في النظام في الحالتين.
Future<String> printInvoice(AppStore store, Invoice inv) async {
  final doc = await buildReceipt(store, inv);
  final bytes = await doc.save();
  final name = 'tkhtkh-${inv.id.substring(inv.id.length > 6 ? inv.id.length - 6 : 0)}';
  final mobile = kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (mobile) {
    await Printing.sharePdf(bytes: bytes, filename: '$name.pdf');
    return 'download';
  }
  await Printing.layoutPdf(name: name, onLayout: (format) async => bytes);
  return 'print';
}
