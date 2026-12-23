import 'package:material_ui/material_ui.dart';
import '../store.dart';
import '../theme.dart';

class WelcomeScreen extends StatelessWidget {
  final AppStore store;
  const WelcomeScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 108,
                  height: 108,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: kSurface,
                    shape: BoxShape.circle,
                    border: Border.all(color: kGold.withValues(alpha: 0.5), width: 1.5),
                  ),
                  child: ClipOval(child: Image.asset('assets/logo.png', fit: BoxFit.cover)),
                ),
              ),
              const SizedBox(height: 18),
              const Text('تخ تخ',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: kGold, height: 1.2)),
              const SizedBox(height: 4),
              const Text('صالون حلاقة — المنزلة',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: kMuted, letterSpacing: 0.4)),
              const SizedBox(height: 22),
              const PoleStripe(height: 6),
              const SizedBox(height: 22),
              const Text('كارتك في جيبك.\nزياراتك، أختامك، وميعادك محجوز من البيت.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: kSilver, height: 1.8, fontWeight: FontWeight.w500)),
              const Spacer(),
              _GoogleButton(onTap: () => store.signInDemo()),
              const SizedBox(height: 14),
              const Text(
                'نسخة تجريبية: الدخول بحساب جاهز على بيانات تجريبية. مفيش حساب جوجل حقيقي ولا بيانات من المحل.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: kMuted, height: 1.6),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  final VoidCallback onTap;
  const _GoogleButton({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: kSilver,
          foregroundColor: kBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 26, height: 26,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Text('G',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))),
            ),
            const SizedBox(width: 10),
            const Text('ادخل بحساب جوجل',
                style: TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.w700, color: kBg)),
          ],
        ),
      ),
    );
  }
}
