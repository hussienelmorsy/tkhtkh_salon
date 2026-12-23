import 'package:material_ui/material_ui.dart';
import '../store.dart';
import '../theme.dart';

class OffersScreen extends StatelessWidget {
  final AppStore store;
  const OffersScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('العروض')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Text('عروض المحل', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kSilver)),
            const SizedBox(height: 4),
            const Text('كل اللي شغال في تخ تخ دلوقتي.', style: TextStyle(fontSize: 12, color: kMuted)),
            const SizedBox(height: 16),
            ...store.offers.map((o) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(kRadius),
                  border: Border.all(color: kGold.withValues(alpha: 0.25)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Chip3(o.badge, color: kGold),
                    const Spacer(),
                    const Icon(Icons.local_offer, size: 16, color: kGold),
                  ]),
                  const SizedBox(height: 10),
                  Text(o.title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: kSilver)),
                  const SizedBox(height: 6),
                  Text(o.body, style: const TextStyle(fontSize: 12, color: kMuted, height: 1.7)),
                ]),
              ),
            )),
            const SizedBox(height: 8),
            const PoleStripe(height: 5),
            const SizedBox(height: 10),
            const Center(child: Text('العروض بتتظبط من إدارة المحل.', style: TextStyle(fontSize: 10.5, color: kMuted))),
          ],
        ),
      ),
    );
  }
}
