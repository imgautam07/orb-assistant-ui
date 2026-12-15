import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme.dart';
import 'card_for.dart';

/// Image-1 style status card: old time gets struck and slides out,
/// new time slides in, status flips red → green, clock spins forward.
class MoveMeetingCard extends StatefulWidget {
  const MoveMeetingCard({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<MoveMeetingCard> createState() => _MoveMeetingCardState();
}

class _MoveMeetingCardState extends State<MoveMeetingCard> with SingleTickerProviderStateMixin, CardIntro {
  @override
  void initState() {
    super.initState();
    startIntro(const Duration(milliseconds: 1500));
  }

  @override
  Widget build(BuildContext context) {
    final now = TimeOfDay.now().format(context);
    return WhiteCard(
      child: AnimatedBuilder(
        animation: intro,
        builder: (context, _) {
          final strike = seg(0, .22), swap = seg(.22, .55, Curves.easeOutBack), status = seg(.3, .6, Curves.easeOutBack);
          return Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('CALENDAR', style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: C.mute, fontWeight: FontWeight.w500)),
                  Text(now, style: const TextStyle(fontSize: 12, color: C.mute)),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  _Clock(progress: seg(0, .85)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Design review', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -.7, color: C.ink)),
                      const SizedBox(height: 4),
                      _Swap(
                        k: swap,
                        a: _Struck('Today, 3:00 PM', strike),
                        b: const Text('Tomorrow, 3:00 PM', style: TextStyle(fontSize: 14.5, color: C.sub)),
                        height: 20,
                      ),
                      const SizedBox(height: 6),
                      _Swap(
                        k: status,
                        a: const _Dot('Clashes with gym', C.red),
                        b: const _Dot('Moved · team notified', C.green),
                        height: 18,
                      ),
                    ]),
                  ),
                ]),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Container(
                    height: 3.5,
                    color: C.line,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: seg(.05, .9),
                      heightFactor: 1,
                      child: const ColoredBox(color: C.blue),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Thu, Dec 10', style: TextStyle(fontSize: 11.5, color: Color(0xFF7A7D85))),
                  Text('Fri, Dec 11 · 3:00 PM', style: TextStyle(fontSize: 11.5, color: Color(0xFF7A7D85))),
                ]),
              ]),
            ),
            Container(
              height: 48,
              padding: const EdgeInsets.only(left: 20, right: 10),
              decoration: const BoxDecoration(color: Color(0xFFF5F5F7), border: Border(top: BorderSide(color: Color(0xFFEDEDF0)))),
              child: Row(children: [
                const Icon(Icons.chat_bubble_outline_rounded, size: 15, color: Color(0xFF55585F)),
                const SizedBox(width: 8),
                const Expanded(child: Text('Message sent to #design', style: TextStyle(fontSize: 12.5, color: Color(0xFF55585F), fontWeight: FontWeight.w500))),
                DarkPill(label: 'Done', onTap: widget.onDone),
              ]),
            ),
          ]);
        },
      ),
    );
  }
}

/// Old value slides up and fades, new value slides in from below.
class _Swap extends StatelessWidget {
  const _Swap({required this.k, required this.a, required this.b, required this.height});
  final double k, height;
  final Widget a, b;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: ClipRect(
          child: Stack(children: [
            Transform.translate(offset: Offset(0, -k * height), child: Opacity(opacity: (1 - k).clamp(0.0, 1.0), child: a)),
            Transform.translate(offset: Offset(0, (1 - k) * height), child: Opacity(opacity: k.clamp(0.0, 1.0), child: b)),
          ]),
        ),
      );
}

class _Struck extends StatelessWidget {
  const _Struck(this.text, this.k);
  final String text;
  final double k;

  @override
  Widget build(BuildContext context) => CustomPaint(
        foregroundPainter: _StrikePainter(k),
        child: Text(text, style: const TextStyle(fontSize: 14.5, color: C.sub)),
      );
}

class _StrikePainter extends CustomPainter {
  _StrikePainter(this.k);
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    if (k <= 0) return;
    final y = size.height * .55;
    canvas.drawLine(Offset(0, y), Offset(size.width * k, y), Paint()..color = C.sub..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_StrikePainter o) => o.k != k;
}

class _Dot extends StatelessWidget {
  const _Dot(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color)),
      ]);
}

/// Analog clock; hands spin forward a full day as [progress] goes 0 → 1.
class _Clock extends StatelessWidget {
  const _Clock({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) => Container(
        width: 74,
        height: 74,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Color(0x0A000000), spreadRadius: .5),
            BoxShadow(color: Color(0x0A141828), blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
        child: CustomPaint(painter: _ClockPainter(progress)),
      );
}

class _ClockPainter extends CustomPainter {
  _ClockPainter(this.p);
  final double p;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width / 2;
    final tick = Paint()..color = const Color(0xFFC4C6CC)..strokeWidth = 1.4..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final d = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(c + d * (r - 10), c + d * (r - 6), tick);
    }
    final hand = Paint()..color = C.ink..strokeCap = StrokeCap.round;
    final hourA = math.pi / 2 + p * 2 * math.pi, minA = p * 6 * math.pi; // 3:00 → spins forward
    canvas.drawLine(c, c + Offset(math.sin(hourA), -math.cos(hourA)) * (r * .42), hand..strokeWidth = 2.6);
    canvas.drawLine(c, c + Offset(math.sin(minA), -math.cos(minA)) * (r * .62), hand..strokeWidth = 1.7);
    canvas.drawCircle(c, 2.8, Paint()..color = C.blue);
  }

  @override
  bool shouldRepaint(_ClockPainter o) => o.p != p;
}
