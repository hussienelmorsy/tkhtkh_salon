import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tkhtkh/store.dart';
import 'package:tkhtkh/receipt.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('receipt pdf builds with arabic', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    final inv = store.invoices.first;
    final doc = await buildReceipt(store, inv);
    final bytes = await doc.save();
    File('/tmp/receipt.pdf').writeAsBytesSync(bytes);
    expect(bytes.length, greaterThan(1000));
  });
}
