import 'package:flutter/material.dart';

/// Grey text with a blue→violet shine sweeping across ("Thinking…" lines).
class ShimmerText extends StatefulWidget {
  const ShimmerText(this.text, {super.key, this.size = 17});
  final String text;
  final double size;

  @override
  State<ShimmerText> createState() => _ShimmerTextState();
}

class _ShimmerTextState extends State<ShimmerText> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, child) => ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (r) {
            final x = -1.5 + _c.value * 3;
            return LinearGradient(
              begin: Alignment(x - 1, 0),
              end: Alignment(x + 1, 0),
              colors: const [Color(0xFFA9ACB4), Color(0xFFA9ACB4), Color(0xFF6E8CF7), Color(0xFFC68DEB), Color(0xFFA9ACB4), Color(0xFFA9ACB4)],
              stops: const [0, .38, .5, .56, .68, 1],
            ).createShader(r);
          },
          child: child,
        ),
        child: Text('${widget.text}…', style: TextStyle(fontSize: widget.size, fontWeight: FontWeight.w500, letterSpacing: -.2)),
      );
}
