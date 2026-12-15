import 'package:flutter/material.dart';

/// Demo-only: draws a soft dot under each finger so screen recordings show
/// taps and swipes. Enabled with --dart-define=SHOW_TOUCHES=true.
class TouchDots extends StatefulWidget {
  const TouchDots({super.key, required this.child});
  final Widget child;

  static const enabled = bool.fromEnvironment('SHOW_TOUCHES');

  @override
  State<TouchDots> createState() => _TouchDotsState();
}

class _Dot {
  _Dot(this.pos, this.ctrl);
  Offset pos;
  final AnimationController ctrl; // 0 = gone, 1 = fully pressed
}

class _TouchDotsState extends State<TouchDots> with TickerProviderStateMixin {
  final _dots = <int, _Dot>{};
  final _fading = <_Dot>[];

  void _down(PointerDownEvent e) {
    final c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      reverseDuration: const Duration(milliseconds: 320),
    );
    final d = _Dot(e.localPosition, c);
    c.addListener(() => setState(() {}));
    _dots[e.pointer] = d;
    c.forward();
  }

  void _move(PointerMoveEvent e) => setState(() => _dots[e.pointer]?.pos = e.localPosition);

  void _up(PointerEvent e) {
    final d = _dots.remove(e.pointer);
    if (d == null) return;
    _fading.add(d);
    // let the press finish growing before it fades so quick taps still read
    d.ctrl.forward().whenComplete(
      () => d.ctrl.reverse().whenComplete(() {
        _fading.remove(d);
        d.ctrl.dispose();
        if (mounted) setState(() {});
      }),
    );
  }

  @override
  void dispose() {
    for (final d in [..._dots.values, ..._fading]) {
      d.ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: _down,
    onPointerMove: _move,
    onPointerUp: _up,
    onPointerCancel: _up,
    child: Stack(
      children: [
        widget.child,
        IgnorePointer(
          child: CustomPaint(size: Size.infinite, painter: _DotPainter([..._dots.values, ..._fading])),
        ),
      ],
    ),
  );
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.dots);
  final List<_Dot> dots;

  @override
  void paint(Canvas canvas, Size size) {
    for (final d in dots) {
      final t = Curves.easeOut.transform(d.ctrl.value);
      final r = 14 + 8 * t;
      canvas.drawCircle(
        d.pos,
        r + 6,
        Paint()
          ..color = const Color(0xFF16181F).withValues(alpha: .10 * t)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawCircle(d.pos, r, Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: .55 * t));
      canvas.drawCircle(
        d.pos,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0xFF16181F).withValues(alpha: .28 * t),
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) => true;
}
