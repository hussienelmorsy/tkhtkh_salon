import 'package:material_ui/material_ui.dart';
import 'store.dart';
import 'theme.dart';
import 'screens/welcome.dart';
import 'screens/home.dart';
import 'screens/loyalty.dart';
import 'screens/book.dart';
import 'screens/bookings.dart';
import 'screens/visits.dart';
import 'screens/profile.dart';
import 'screens/offers.dart';

// لقطات الشاشة بس: بيتفعّل بـ --dart-define=SHOTS=true، ومش موجود في البيلد العادي.
const _shots = bool.fromEnvironment('SHOTS');

void main() {
  runApp(const CustomerApp());
}

class CustomerApp extends StatefulWidget {
  const CustomerApp({super.key});
  @override
  State<CustomerApp> createState() => _CustomerAppState();
}

class _CustomerAppState extends State<CustomerApp> {
  final store = AppStore();

  @override
  void initState() {
    super.initState();
    final done = store.load();
    if (_shots) {
      done.then((_) {
        final q = Uri.base.queryParameters;
        if (q['in'] == '1') store.signInDemo();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تخ تخ',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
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
          if (_shots && Uri.base.queryParameters['screen'] != null) {
            return _ShotHost(store: store, screen: Uri.base.queryParameters['screen']!);
          }
          if (!store.signedIn) return WelcomeScreen(store: store);
          return RootShell(store: store);
        },
      ),
    );
  }
}

class _ShotHost extends StatelessWidget {
  final AppStore store;
  final String screen;
  const _ShotHost({required this.store, required this.screen});
  @override
  Widget build(BuildContext context) {
    final q = Uri.base.queryParameters;
    if (!store.signedIn) store.signedIn = true;
    switch (screen) {
      case 'welcome':
        return WelcomeScreen(store: store);
      case 'loyalty':
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(child: LoyaltyScreen(store: store, embedded: true)),
        );
      case 'book':
        return BookScreen(store: store, initialStep: int.tryParse(q['step'] ?? '1') ?? 1,
            onGoBookings: () {});
      case 'booked':
        return BookedScreen(
          store: store,
          booking: store.myBookings.firstWhere((b) => b.status == 'upcoming',
              orElse: () => store.myBookings.first),
        );
      case 'bookings':
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(child: BookingsScreen(store: store, embedded: true, onBook: () {})),
        );
      case 'visits':
        return VisitsScreen(store: store);
      case 'profile':
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(child: ProfileScreen(store: store, embedded: true)),
        );
      case 'offers':
        return OffersScreen(store: store);
      default:
        return RootShell(store: store, initialTab: int.tryParse(q['tab'] ?? '0') ?? 0);
    }
  }
}

class RootShell extends StatefulWidget {
  final AppStore store;
  final int initialTab;
  const RootShell({super.key, required this.store, this.initialTab = 0});
  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  late int tab = widget.initialTab;

  void _openBook({String? barberId}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BookScreen(
        store: widget.store,
        initialBarberId: barberId,
        onGoBookings: () => setState(() => tab = 2),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        store: widget.store,
        onBook: () => _openBook(),
        onBookWithBarber: (id) => _openBook(barberId: id),
        onTab: (i) => setState(() => tab = i),
      ),
      LoyaltyScreen(store: widget.store, embedded: true),
      BookingsScreen(store: widget.store, embedded: true, onBook: () => _openBook()),
      ProfileScreen(store: widget.store, embedded: true),
    ];
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: kSurface,
          border: Border(top: BorderSide(color: kLine)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: kSurface,
            indicatorColor: kGold.withValues(alpha: 0.14),
            height: 62,
            labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
              color: states.contains(WidgetState.selected) ? kGold : kMuted,
            )),
            iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              size: 22, color: states.contains(WidgetState.selected) ? kGold : kMuted,
            )),
          ),
          child: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
              NavigationDestination(icon: Icon(Icons.style_outlined), selectedIcon: Icon(Icons.style), label: 'كارتك'),
              NavigationDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: 'مواعيدي'),
              NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
            ],
          ),
        ),
      ),
    );
  }
}
