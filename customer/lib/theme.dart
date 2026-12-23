import 'package:material_ui/material_ui.dart';

// نفس توكنز تطبيق الصالون: البراند واحد في النسختين.
const kBg = Color(0xFF0B0B0C);
const kSurface = Color(0xFF161617);
const kSurface2 = Color(0xFF1F1F21);
const kSilver = Color(0xFFE6E7E9);
const kMuted = Color(0xFF8A8F8C);
const kGold = Color(0xFFC9A227);
const kGoldSoft = Color(0xFFE3BE4A);
const kGreen = Color(0xFF14342C);
const kGreenCard = Color(0xFF184438);
const kCopper = Color(0xFFD48844);
const kCream = Color(0xFFF0ECD4);
const kLine = Color(0xFF2B2B2E);
const kRed = Color(0xFFD9614C);

const kRadius = 18.0;

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: kGold,
    onPrimary: kBg,
    secondary: kCopper,
    onSecondary: kBg,
    surface: kSurface,
    onSurface: kSilver,
    error: kRed,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBg,
    colorScheme: scheme,
    fontFamily: 'Tajawal',
    appBarTheme: const AppBarTheme(
      backgroundColor: kBg,
      foregroundColor: kSilver,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: 'Tajawal', fontSize: 17, fontWeight: FontWeight.w700, color: kSilver),
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: kSilver, fontSize: 14, height: 1.6),
      bodySmall: TextStyle(color: kMuted, fontSize: 12, height: 1.5),
      titleMedium: TextStyle(color: kSilver, fontSize: 16, fontWeight: FontWeight.w700),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: kSurface2, contentTextStyle: TextStyle(color: kSilver, fontFamily: 'Tajawal'),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// شريط الحلاقة (barber pole): نفس الموتيف اللي في البرنامج وهوية المحل.
class PoleStripe extends StatelessWidget {
  final double height;
  const PoleStripe({super.key, this.height = 6});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Row(
        children: List.generate(14, (i) => Expanded(
          child: Container(
            height: height,
            color: i.isEven ? kGold : (i % 4 == 1 ? kSilver : kGreenCard),
          ),
        )),
      ),
    );
  }
}

class BrandCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? border;
  final VoidCallback? onTap;
  const BrandCard({
    super.key, required this.child, this.padding = const EdgeInsets.all(16),
    this.color, this.border, this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final body = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? kSurface,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: border ?? kLine),
      ),
      child: child,
    );
    if (onTap == null) return body;
    return InkWell(borderRadius: BorderRadius.circular(kRadius), onTap: onTap, child: body);
  }
}

class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool busy;
  const GoldButton({super.key, required this.label, this.onTap, this.icon, this.busy = false});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: busy ? null : onTap,
        style: FilledButton.styleFrom(
          backgroundColor: kGold,
          foregroundColor: kBg,
          disabledBackgroundColor: kGold.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.w800),
        ),
        child: busy
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: kBg))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
                  Flexible(
                    child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false),
                  ),
                ],
              ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  const GhostButton({super.key, required this.label, this.onTap, this.icon});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: kSilver,
          side: const BorderSide(color: kLine),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 14, fontWeight: FontWeight.w700),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 17, color: kMuted), const SizedBox(width: 6)],
          Text(label),
        ]),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? trailing;
  final VoidCallback? onTrailing;
  const SectionTitle(this.text, {super.key, this.trailing, this.onTrailing});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Container(width: 3, height: 15, color: kGold),
          const SizedBox(width: 8),
          Flexible(
            child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kSilver)),
          ),
          const Spacer(),
          if (trailing != null)
            GestureDetector(
              onTap: onTrailing,
              child: Text(trailing!, style: const TextStyle(fontSize: 12, color: kGold, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}

class Chip3 extends StatelessWidget {
  final String text;
  final Color? color;
  final IconData? icon;
  const Chip3(this.text, {super.key, this.color, this.icon});
  @override
  Widget build(BuildContext context) {
    final c = color ?? kGold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: c), const SizedBox(width: 4)],
        Flexible(
          child: Text(text, maxLines: 1, softWrap: false, overflow: TextOverflow.fade,
              style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

const kMonthNames = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];
const kDayNames = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];

String dayName(DateTime d) => kDayNames[(d.weekday + 1) % 7];
String dateLabel(DateTime d) => '${dayName(d)} ${d.day} ${kMonthNames[d.month - 1]}';
String timeLabel(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour < 12 ? 'ص' : 'م'}';
}
String shortDate(DateTime d) => '${d.day} ${kMonthNames[d.month - 1]} ${d.year}';
