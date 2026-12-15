import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'orb_controller.dart';

/// Renders the orb shader and ticks the controller every frame.
class OrbView extends StatefulWidget {
  const OrbView({super.key, required this.controller, this.size = 300});
  final OrbController controller;
  final double size;

  @override
  State<OrbView> createState() => _OrbViewState();
}

class _OrbViewState extends State<OrbView> with SingleTickerProviderStateMixin {
  static Future<ui.FragmentProgram>? _program;
  ui.FragmentShader? _shader;
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _program ??= ui.FragmentProgram.fromAsset('shaders/orb.frag');
    _program!.then((p) {
      if (mounted) setState(() => _shader = p.fragmentShader());
    });
    _ticker = createTicker((now) {
      final dt = (now - _last).inMicroseconds / 1e6;
      _last = now;
      widget.controller.tick(dt);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _shader;
    return SizedBox.square(
      dimension: widget.size,
      child: s == null ? null : CustomPaint(painter: _OrbPainter(s, widget.controller)),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.shader, this.c) : super(repaint: c);
  final ui.FragmentShader shader;
  final OrbController c;

  @override
  void paint(Canvas canvas, Size size) {
    var i = 0;
    void f(double v) => shader.setFloat(i++, v);
    f(size.width);
    f(size.height);
    f((c.t + 2) * OrbController.speed);
    f(c.a);
    c.w.forEach(f);
    c.e.forEach(f);
    c.ph.forEach(f);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_OrbPainter old) => false;
}
