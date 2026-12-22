import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tkhtkh/backup.dart';
import 'package:tkhtkh/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('النسخة الاحتياطية فيها تلات شيتات واتجاه من اليمين وقيم حقيقية', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppStore();
    await s.load();
    s.login('3333');
    await s.addInvoice(
      customerId: 'c1',
      items: [
        {'service': s.serviceById('s1'), 'parts': [{'id': 'b1', 'share': 1.0}]},
      ],
      tip: 0, tipBarberId: null, payment: 'كاش', at: DateTime(2026, 12, 20),
    );

    final bytes = buildBackup(s);
    File('/tmp/backup.xlsx').writeAsBytesSync(bytes);
    expect(bytes.length, greaterThan(2000));

    final archive = ZipDecoder().decodeBytes(bytes);
    final names = archive.files.map((f) => f.name).toList();
    expect(names, contains('xl/workbook.xml'));
    expect(names.where((n) => n.startsWith('xl/worksheets/sheet')).length, 3);

    final wb = utf8.decode(archive.findFile('xl/workbook.xml')!.content as List<int>);
    expect(wb.contains('الزباين'), isTrue);
    expect(wb.contains('الفواتير'), isTrue);
    expect(wb.contains('ملخص'), isTrue);

    final sheet1 = utf8.decode(archive.findFile('xl/worksheets/sheet1.xml')!.content as List<int>);
    expect(sheet1.contains('rightToLeft="1"'), isTrue);
    expect(sheet1.contains('state="frozen"'), isTrue);
    expect(sheet1.contains('customWidth="1"'), isTrue);

    final sheet2 = utf8.decode(archive.findFile('xl/worksheets/sheet2.xml')!.content as List<int>);
    // التاريخ كرقم Excel مش نص، والإجمالي كرقم
    expect(RegExp(r'<c r="A2" s="2"><v>\d+</v></c>').hasMatch(sheet2), isTrue);
    expect(sheet2.contains('<v>100</v>'), isTrue);
  });
}
