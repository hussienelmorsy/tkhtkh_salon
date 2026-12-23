import 'package:flutter/material.dart';
import 'cloud.dart';
import 'services.dart';
import 'store.dart';
import 'ui.dart';

// لقطات الشاشة بس: بيتفعّل بـ --dart-define=SHOTS=true، ومش موجود في البيلد العادي.
const _shots = bool.fromEnvironment('SHOTS');

void main() {
  runApp(const App());
}

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final store = AppStore();
  @override
  void initState() {
    super.initState();
    final done = _boot();
    if (_shots) {
      done.then((_) async {
        final q = Uri.base.queryParameters;
        if (q['pin'] != null) store.login(q['pin']!);
        if (q['demo'] == 'ticket') {
          await store.addTicket(customerId: 'c1', barberId: 'b2', serviceIds: ['s1', 's2']);
        }
      });
    }
  }

  Future<void> _boot() async {
    // بيلد العرض (SHOTS) محلي بالكامل: مفيش Firebase خالص، فالصفحة المنشورة
    // ما تقدرش تقرا ولا تكتب في مشروع صاحب الصالون. _shots ثابت وقت الترميز،
    // ففي بيلد الأندرويد/السحابة الشرط بيرجع زي ما كان بالظبط.
    if (!_shots && Cloud.configured) {
      AppStore.cloudFirst = true;
      try {
        final c = await Cloud.init();
        if (c != null) store.cloud = c;
      } catch (_) {
        // مشكلة في السحابة: البرنامج بيكمل محلي بدل ما يقف.
      }
    }
    await store.load();
    // بيلد العرض بس: بيانات تجريبية عشان لينكات ?pin= تبان مليانة.
    // _shots ثابت وقت الترميز، فالسطر ده كله (والعلامة اللي جواه) بيتشال من
    // بيلد الأندرويد وبيلد السحابة. العلامة موجودة عشان نتأكد بالفحص.
    if (_shots) {
      debugPrint('DEMO_SEED_ONLY_SHOTS_BUILD');
      await store.seedDemoData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تخ تخ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.dark(
          primary: kGold, secondary: kGold, surface: kSurface, onSurface: kSilver,
        ),
        appBarTheme: const AppBarTheme(backgroundColor: kBg, foregroundColor: kSilver, elevation: 0),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: kSilver, fontSize: 14, height: 1.6),
          bodySmall: TextStyle(color: kMuted, fontSize: 12),
        ),
      ),
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          if (!store.loaded) {
            return const Scaffold(
              backgroundColor: kBg,
              body: Center(child: CircularProgressIndicator(color: kGold)),
            );
          }
          if (_shots && Uri.base.queryParameters['screen'] == 'picker') {
            final sel = Uri.base.queryParameters['sel']?.split(',').where((x) => x.isNotEmpty).toList() ?? const <String>[];
            return BarberServicePicker(
              store: store,
              initialCustomerId: Uri.base.queryParameters['cust'],
              initialServiceIds: sel,
            );
          }
          final t = int.tryParse(Uri.base.queryParameters['tab'] ?? '') ?? 0;
          return AppShell(store: store, initialTab: t);
        },
      ),
    );
  }
}
