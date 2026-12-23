import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tkhtkh_customer/store.dart';
import 'package:tkhtkh_customer/theme.dart';
import 'package:tkhtkh_customer/screens/home.dart';
import 'package:tkhtkh_customer/screens/loyalty.dart';
import 'package:tkhtkh_customer/screens/book.dart';
import 'package:tkhtkh_customer/screens/bookings.dart';
import 'package:tkhtkh_customer/screens/visits.dart';
import 'package:tkhtkh_customer/screens/profile.dart';
import 'package:tkhtkh_customer/screens/offers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final size in const [Size(320, 640), Size(360, 800), Size(393, 733)]) {
    testWidgets('كل الشاشات من غير كسر على ${size.width.toInt()}', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = AppStore();
      await store.load();
      store.signedIn = true;

      final screens = <String, Widget>{
        'home': HomeScreen(store: store, onBook: () {}, onBookWithBarber: (_) {}, onTab: (_) {}),
        'loyalty': LoyaltyScreen(store: store, embedded: true),
        'bookings': BookingsScreen(store: store, embedded: true, onBook: () {}),
        'profile': ProfileScreen(store: store, embedded: true),
        'visits': VisitsScreen(store: store),
        'offers': OffersScreen(store: store),
        'book1': BookScreen(store: store, initialStep: 1),
        'book2': BookScreen(store: store, initialStep: 2),
        'book3': BookScreen(store: store, initialStep: 3),
      };

      for (final e in screens.entries) {
        await tester.pumpWidget(MaterialApp(
          theme: buildTheme(),
          builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
          home: Scaffold(backgroundColor: kBg, body: SafeArea(child: e.value)),
        ));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'شاشة ${e.key}');
      }
    });
  }
}
