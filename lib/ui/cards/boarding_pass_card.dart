import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../theme.dart';

/// Image-2 style ticket: main part + a seat stub that swings like it's half
/// torn off, with Download / Share / Save actions underneath.
class BoardingPassCard extends StatefulWidget {
  const BoardingPassCard({super.key, required this.day, required this.onClose});
  final int day;
  final VoidCallback onClose;

  @override
  State<BoardingPassCard> createState() => _BoardingPassCardState();
}

class _BoardingPassCardState extends State<BoardingPassCard> with TickerProviderStateMixin {
  late final _stub = AnimationController.unbounded(vsync: this);
  late final _acts = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      _stub.animateWith(SpringSimulation(SpringDescription.withDampingRatio(mass: 1, stiffness: 120, ratio: .35), 0, 1, 0));
      _acts.forward();
    });
  }

  @override
  void dispose() {
    _stub.dispose();
    _acts.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _saved = true);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) widget.onClose();
    });
  }

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        DecoratedBox(
          decoration: const BoxDecoration(boxShadow: [
            BoxShadow(color: Color(0x12141828), blurRadius: 48, offset: Offset(0, 16)),
          ]),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                flex: 70,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 8, 18),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.horizontal(left: Radius.circular(22), right: Radius.circular(6)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('BOARDING PASS · WED, DEC ${widget.day}',
                        style: const TextStyle(fontSize: 10.5, letterSpacing: 1, color: C.mute, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    const FittedBox(
                      child: Row(children: [
                        Text('BOM', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w500, letterSpacing: -1.6, color: C.ink)),
                        Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('→', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300, color: Color(0xFF9A9DA5)))),
                        Text('TYO', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w500, letterSpacing: -1.6, color: C.ink)),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    const Row(children: [_Field('Flight', 'GD 204'), SizedBox(width: 18), _Field('Gate', '12'), SizedBox(width: 18), _Field('Boards', '09:40')]),
                  ]),
                ),
              ),
              Expanded(
                flex: 30,
                child: AnimatedBuilder(
                  animation: _stub,
                  builder: (_, child) => Transform.rotate(angle: _stub.value * 5 * math.pi / 180, alignment: Alignment.centerLeft, child: child),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 18, 12, 18),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.horizontal(left: Radius.circular(6), right: Radius.circular(22)),
                    ),
                    child: CustomPaint(
                      painter: const _Perforation(),
                      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('SEAT', style: TextStyle(fontSize: 10.5, letterSpacing: 1, color: C.mute, fontWeight: FontWeight.w500)),
                        Text('3A', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w500, letterSpacing: -1.6, color: C.ink)),
                        Spacer(),
                        SizedBox(height: 44, width: double.infinity, child: CustomPaint(painter: _Barcode.i)),
                      ]),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        AnimatedBuilder(
          animation: _acts,
          builder: (context, _) {
            Widget slot(int i, Widget w) {
              final k = Curves.easeOutBack.transform(((_acts.value - i * .12) / .7).clamp(0.0, 1.0));
              return Transform.translate(offset: Offset(0, (1 - k) * -14), child: Opacity(opacity: k.clamp(0.0, 1.0), child: w));
            }

            return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              slot(0, const _Action(icon: Icons.download_rounded, label: 'Download')),
              const SizedBox(width: 8),
              slot(1, const _Action(icon: Icons.ios_share_rounded, label: 'Share')),
              const SizedBox(width: 8),
              slot(2, Pressable(
                onTap: _saved ? null : _save,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: _saved ? C.green : const Color(0xFF16171B), borderRadius: BorderRadius.circular(21)),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: c)),
                    child: Row(
                      key: ValueKey(_saved),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_saved ? Icons.check_rounded : Icons.bookmark_border_rounded, size: 17, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(_saved ? 'Saved' : 'Save to Wallet', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              )),
            ]);
          },
        ),
      ]);
}

class _Field extends StatelessWidget {
  const _Field(this.k, this.v);
  final String k, v;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: const TextStyle(fontSize: 11.5, color: C.mute)),
        const SizedBox(height: 3),
        Text(v, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: C.ink)),
      ]);
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () {},
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(21), boxShadow: C.cardShadow),
          child: Row(children: [
            Icon(icon, size: 16, color: C.ink2),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: C.ink2)),
          ]),
        ),
      );
}

/// Dotted tear line on the stub's left edge.
class _Perforation extends CustomPainter {
  const _Perforation();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFFD2D4D9);
    for (var y = -14.0; y < size.height + 14; y += 7) {
      canvas.drawCircle(Offset(-16, y), 1.3, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _Barcode extends CustomPainter {
  const _Barcode();
  static const i = _Barcode();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = C.ink;
    var x = 0.0, i = 0;
    while (x < size.width) {
      final w = [1.6, 1.0, 2.4, 1.0, 1.6, 3.0][i % 6];
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), p);
      x += w + [1.4, 2.4, 1.2, 3.0][i % 4];
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
