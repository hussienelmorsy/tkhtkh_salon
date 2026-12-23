import 'package:material_ui/material_ui.dart';
import '../store.dart';
import '../theme.dart';
import '../models.dart';

class BookScreen extends StatefulWidget {
  final AppStore store;
  final int initialStep;
  final String? initialBarberId;
  final VoidCallback? onGoBookings;
  const BookScreen({super.key, required this.store, this.initialStep = 1,
      this.initialBarberId, this.onGoBookings});
  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  late int step = widget.initialStep.clamp(1, 3);
  Service? service;
  Barber? barber;
  late DateTime day;
  DateTime? slot;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    day = DateTime(now.year, now.month, now.day);
    if (step > 1) service = widget.store.services[1];
    if (step > 1 || widget.initialBarberId != null) {
      final want = widget.initialBarberId ?? widget.store.me.barberId;
      barber = widget.store.barbers.firstWhere((b) => b.id == want,
          orElse: () => widget.store.barbers.first);
    }
  }

  List<DateTime> get _days {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) => base.add(Duration(days: i)));
  }

  /// «فاضي النهاردة» أو «أقرب ميعاد ...» — عشان ما يقولش مشغول وهو عنده أوقات بكرة.
  (String, bool) _availability(Barber b) {
    final mins = service?.minutes ?? 30;
    final today = widget.store.slotsFor(barberId: b.id, day: _days.first, minutes: mins);
    if (today.isNotEmpty) return ('${today.length} ميعاد فاضي النهاردة', true);
    for (var i = 1; i < 7; i++) {
      final s = widget.store.slotsFor(barberId: b.id, day: _days[i], minutes: mins);
      if (s.isNotEmpty) return ('أقرب ميعاد ${dayName(_days[i])} ${_days[i].day}', true);
    }
    return ('مفيش أوقات الأسبوع ده', false);
  }

  /// أول يوم (من 7) فيه وقت فاضي، غير اليوم المختار.
  int? _nearestFreeDay() {
    if (barber == null || service == null) return null;
    for (var i = 0; i < 7; i++) {
      final d = _days[i];
      if (d.day == day.day && d.month == day.month) continue;
      if (widget.store.slotsFor(barberId: barber!.id, day: d, minutes: service!.minutes).isNotEmpty) {
        return i;
      }
    }
    return null;
  }

  void _next() {
    if (step == 1 && service == null) return;
    if (step == 2 && barber == null) return;
    setState(() => step = (step + 1).clamp(1, 3));
  }

  void _back() {
    if (step == 1) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => step -= 1);
    }
  }

  bool _clashes(DateTime start) {
    final end = start.add(Duration(minutes: service?.minutes ?? 30));
    return widget.store.myBookings.any((b) =>
        b.status == 'upcoming' && b.start.isBefore(end) && b.end.isAfter(start));
  }

  Future<void> _confirm() async {
    if (service == null || barber == null || slot == null) return;
    if (_clashes(slot!)) {
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: kSurface2,
          title: const Text('عندك ميعاد في نفس الوقت', style: TextStyle(color: kSilver, fontSize: 16)),
          content: const Text('الوقت ده متعارض مع ميعاد محجوز عندك. الغيه الأول من «مواعيدي» وبعدين احجز.',
              style: TextStyle(color: kMuted, fontSize: 13, height: 1.6)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('تمام')),
          ],
        ),
      );
      return;
    }
    final b = await widget.store.book(barber: barber!, service: service!, start: slot!);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => BookedScreen(
        store: widget.store,
        booking: b,
        onGoBookings: widget.onGoBookings,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: IconButton(onPressed: _back, icon: const Icon(Icons.arrow_forward)),
        title: const Text('احجز كرسي'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _Stepper(step: step),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: switch (step) {
                  1 => _serviceStep(),
                  2 => _barberStep(),
                  _ => _slotStep(),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceStep() {
    return ListView(
      key: const ValueKey(1),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        const SectionTitle('١ · اختار الخدمة'),
        ...widget.store.services.map((s) {
          final sel = service?.id == s.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BrandCard(
              onTap: () => setState(() => service = s),
              border: sel ? kGold : kLine,
              color: sel ? const Color(0xFF1D1913) : kSurface,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off,
                      size: 18, color: sel ? kGold : kMuted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kSilver)),
                        Text('${s.minutes} دقيقة', style: const TextStyle(fontSize: 11, color: kMuted)),
                      ],
                    ),
                  ),
                  Text('${s.price} ج',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: kGold)),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        GoldButton(label: 'التالي', onTap: service == null ? null : _next),
        if (service == null) ...[
          const SizedBox(height: 8),
          const Center(
            child: Text('اختار خدمة الأول عشان تكمل.',
                style: TextStyle(fontSize: 11, color: kMuted)),
          ),
        ],
      ],
    );
  }

  Widget _barberStep() {
    return ListView(
      key: const ValueKey(2),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        const SectionTitle('٢ · اختار الحلاق'),
        ...widget.store.barbers.map((b) {
          final sel = barber?.id == b.id;
          final (freeLabel, freeOk) = _availability(b);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BrandCard(
              onTap: () => setState(() => barber = b),
              border: sel ? kGold : kLine,
              color: sel ? const Color(0xFF1D1913) : kSurface,
              child: Row(
                children: [
                  Container(
                    width: 42, height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kGold.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(color: kGold.withValues(alpha: sel ? 0.8 : 0.35)),
                    ),
                    child: Text(b.initial,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kGold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(
                            child: Text(b.name,
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kSilver)),
                          ),
                          const SizedBox(width: 6),
                          if (widget.store.me.barberId == b.id) const Chip3('حلاقك', color: kCopper),
                        ]),
                        const SizedBox(height: 2),
                        Text(b.specialty, style: const TextStyle(fontSize: 11, color: kMuted)),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.star, size: 12, color: kGold),
                          const SizedBox(width: 3),
                          Text('${b.rating}', style: const TextStyle(fontSize: 11, color: kSilver)),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(freeLabel,
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11, color: freeOk ? kMuted : kRed)),
                          ),
                        ]),
                      ],
                    ),
                  ),
                  Icon(sel ? Icons.check_circle : Icons.circle_outlined,
                      size: 18, color: sel ? kGold : kMuted),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        GoldButton(label: 'التالي', onTap: barber == null ? null : _next),
      ],
    );
  }

  Widget _slotStep() {
    final slots = (barber == null || service == null)
        ? <DateTime>[]
        : widget.store.slotsFor(barberId: barber!.id, day: day, minutes: service!.minutes);
    return ListView(
      key: const ValueKey(3),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        const SectionTitle('٣ · اختار الميعاد'),
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final d = _days[i];
              final sel = d.day == day.day && d.month == day.month;
              return GestureDetector(
                onTap: () => setState(() { day = d; slot = null; }),
                child: Container(
                  width: 62,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: sel ? kGold : kSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: sel ? kGold : kLine),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(dayName(d), maxLines: 1, softWrap: false,
                            style: TextStyle(fontSize: 11, color: sel ? kBg : kMuted)),
                      ),
                      const SizedBox(height: 2),
                      Text('${d.day}',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: sel ? kBg : kSilver)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(kMonthNames[d.month - 1], maxLines: 1, softWrap: false,
                            style: TextStyle(fontSize: 8.5, color: sel ? kBg.withValues(alpha: 0.75) : kMuted)),
                      ),
                    ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        if (slots.isEmpty)
          BrandCard(
            child: Column(children: [
              const Icon(Icons.event_busy, size: 28, color: kMuted),
              const SizedBox(height: 8),
              Text('مفيش أوقات فاضية عند ${barber?.name ?? ""} في اليوم ده.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: kSilver)),
              const SizedBox(height: 4),
              const Text('جرّب يوم تاني أو حلاق تاني.', style: TextStyle(fontSize: 11, color: kMuted)),
              if (_nearestFreeDay() != null) ...[
                const SizedBox(height: 12),
                GhostButton(
                  label: 'أقرب ميعاد فاضي: ${dayName(_days[_nearestFreeDay()!])} ${_days[_nearestFreeDay()!].day}',
                  icon: Icons.fast_forward,
                  onTap: () => setState(() { day = _days[_nearestFreeDay()!]; slot = null; }),
                ),
              ],
            ]),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: slots.map((t) {
              final sel = slot == t;
              return GestureDetector(
                onTap: () => setState(() => slot = t),
                child: Container(
                  width: 82,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sel ? kGold : kSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel ? kGold : kLine),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(timeLabel(t), maxLines: 1, softWrap: false,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: sel ? kBg : kSilver,
                        )),
                  ),
                ),
              );
            }).toList(),
          ),
        const SizedBox(height: 18),
        if (service != null && barber != null)
          BrandCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.receipt_long, size: 16, color: kGold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${service!.name} · ${barber!.name} · ${service!.price} ج',
                    style: const TextStyle(fontSize: 12.5, color: kSilver),
                  ),
                ),
                Text(slot == null ? 'اختار وقت' : timeLabel(slot!),
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800,
                        color: slot == null ? kMuted : kGold)),
              ],
            ),
          ),
        const SizedBox(height: 12),
        GoldButton(label: 'أكّد الحجز', icon: Icons.check, onTap: slot == null ? null : _confirm),
        const SizedBox(height: 10),
        const Text('الحجز مجاني ومفيش دفع أونلاين. لو مش هتقدر تيجي، الغيه من «مواعيدي» عشان الكرسي يتفضى لحد تاني.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: kMuted, height: 1.6)),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  final int step;
  const _Stepper({required this.step});
  @override
  Widget build(BuildContext context) {
    const labels = ['الخدمة', 'الحلاق', 'الميعاد'];
    final children = <Widget>[];
    for (var i = 0; i < 3; i++) {
      final n = i + 1;
      final done = n < step;
      final active = n == step;
      children.add(Container(
        width: 22, height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active || done ? kGold : kSurface,
          shape: BoxShape.circle,
          border: Border.all(color: active || done ? kGold : kLine),
        ),
        child: done
            ? const Icon(Icons.check, size: 12, color: kBg)
            : Text('$n', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                color: active ? kBg : kMuted)),
      ));
      children.add(const SizedBox(width: 5));
      children.add(Text(labels[i],
          style: TextStyle(fontSize: 11.5,
              fontWeight: active ? FontWeight.w800 : FontWeight.w500,
              color: active ? kSilver : kMuted)));
      if (i < 2) {
        children.add(const SizedBox(width: 8));
        children.add(Container(
          width: 34, height: 1, color: done ? kGold.withValues(alpha: 0.6) : kLine,
        ));
        children.add(const SizedBox(width: 8));
      }
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: FittedBox(fit: BoxFit.scaleDown, child: Row(children: children)),
    );
  }
}

class BookedScreen extends StatelessWidget {
  final AppStore store;
  final Booking booking;
  final VoidCallback? onGoBookings;
  const BookedScreen({super.key, required this.store, required this.booking, this.onGoBookings});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 86, height: 86,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: kGreenCard,
                    shape: BoxShape.circle,
                    border: Border.all(color: kCopper.withValues(alpha: 0.6), width: 1.5),
                  ),
                  child: const Icon(Icons.check_rounded, size: 44, color: kCream),
                ),
              ),
              const SizedBox(height: 18),
              Text('اتحجز يا ${store.me.name.split(' ').first}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kSilver)),
              const SizedBox(height: 6),
              const Text('الكرسي بقى باسمك، وهنبعتلك تذكير قبل الميعاد.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: kMuted, height: 1.7)),
              const SizedBox(height: 24),
              BrandCard(
                child: Column(
                  children: [
                    _row('اليوم', dateLabel(booking.start)),
                    _divider(),
                    _row('الساعة', timeLabel(booking.start)),
                    _divider(),
                    _row('الخدمة', '${booking.serviceName} · ${booking.price} ج'),
                    _divider(),
                    _row('الحلاق', booking.barberName),
                    _divider(),
                    _row('رقم الحجز', booking.ref),
                  ],
                ),
              ),
              const Spacer(),
              GoldButton(label: 'تمام', onTap: () => Navigator.of(context).popUntil((r) => r.isFirst)),
              const SizedBox(height: 10),
              GhostButton(
                label: 'شوف مواعيدي',
                icon: Icons.event,
                onTap: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  onGoBookings?.call();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Text(k, style: const TextStyle(fontSize: 12, color: kMuted)),
        const Spacer(),
        Text(v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kSilver)),
      ],
    ),
  );

  Widget _divider() => Container(height: 1, color: kLine);
}
