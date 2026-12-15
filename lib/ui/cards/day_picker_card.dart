import 'package:flutter/material.dart';

import '../../theme.dart';
import 'card_for.dart';

/// Image-3 style question card: "Which day?" with your existing events and
/// a week strip with fares. Tap a day to answer.
class DayPickerCard extends StatefulWidget {
  const DayPickerCard({super.key, required this.onPick});
  final ValueChanged<int> onPick;

  @override
  State<DayPickerCard> createState() => _DayPickerCardState();
}

class _DayPickerCardState extends State<DayPickerCard> with SingleTickerProviderStateMixin, CardIntro {
  static const _days = [
    ('MON', 14, 640), ('TUE', 15, 598), ('WED', 16, 512), ('THU', 17, 575), ('FRI', 18, 690), ('SAT', 19, 720), ('SUN', 20, 655),
  ];
  int? _picked;

  int get _best => _days.reduce((a, b) => a.$3 <= b.$3 ? a : b).$2;

  @override
  void initState() {
    super.initState();
    startIntro(const Duration(milliseconds: 700), delay: const Duration(milliseconds: 200));
  }

  void _pick(int d) {
    if (_picked != null) return;
    setState(() => _picked = d);
    Future.delayed(const Duration(milliseconds: 450), () => widget.onPick(d));
  }

  @override
  Widget build(BuildContext context) => WhiteCard(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          const Text('Which day?', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.3, color: C.ink)),
          const SizedBox(height: 6),
          const Row(children: [
            Icon(Icons.calendar_today_outlined, size: 14, color: C.violet),
            SizedBox(width: 6),
            Text('Your week, with fares to Tokyo', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF3A3D44))),
          ]),
          const SizedBox(height: 12),
          const Row(children: [
            Expanded(child: _Event('Design review', 'Fri 11, 3:00 PM')),
            SizedBox(width: 8),
            Expanded(child: _Event('Team sync', 'Mon 14, 10:00 AM')),
          ]),
          const SizedBox(height: 22),
          AnimatedBuilder(
            animation: intro,
            builder: (context, _) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < _days.length; i++)
                  Builder(builder: (context) {
                    final k = seg(i * .08, i * .08 + .5, Curves.easeOutBack);
                    final (name, day, fare) = _days[i];
                    return Transform.translate(
                      offset: Offset(0, (1 - k) * -10),
                      child: Opacity(
                        opacity: k.clamp(0.0, 1.0),
                        child: _Day(name: name, day: day, fare: fare, best: day == _best, picked: _picked == day, onTap: () => _pick(day)),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ]),
      );
}

class _Event extends StatelessWidget {
  const _Event(this.title, this.when);
  final String title, when;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF1C1D21))),
          Text(when, style: const TextStyle(fontSize: 11, color: Color(0xFF8A8E97))),
        ]),
      );
}

class _Day extends StatelessWidget {
  const _Day({required this.name, required this.day, required this.fare, required this.best, required this.picked, required this.onTap});
  final String name;
  final int day, fare;
  final bool best, picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            width: 44,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: picked ? const Color(0xFFF3EEFF) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: picked ? const Color(0xFFB9A2F7) : Colors.transparent, width: 1.2),
            ),
            child: Column(children: [
              Text(name, style: const TextStyle(fontSize: 9, letterSpacing: .6, fontWeight: FontWeight.w500, color: Color(0xFF9A9DA5))),
              const SizedBox(height: 2),
              Text('$day', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -.5, color: picked ? const Color(0xFF7B5CF0) : C.ink2)),
              Text('\$$fare', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Color(0xFF8A8E97))),
            ]),
          ),
          if (best)
            Positioned(
              top: -10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(color: C.violet, borderRadius: BorderRadius.circular(6)),
                child: const Text('BEST', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, letterSpacing: .4, color: Colors.white)),
              ),
            ),
        ]),
      );
}
