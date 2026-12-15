import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours and shared bits pulled from the HTML demo.
class C {
  static const bg = Color(0xFFF4F4F6);
  static const card = Color(0xFFFBFBFC);
  static const ink = Color(0xFF141518);
  static const ink2 = Color(0xFF2A2C31);
  static const sub = Color(0xFF6B6E76);
  static const mute = Color(0xFF8D9097);
  static const line = Color(0xFFECEDF0);
  static const blue = Color(0xFF6F8EF8);
  static const sky = Color(0xFF8FD8FF);
  static const violet = Color(0xFF8B6CF6);
  static const pink = Color(0xFFF2559A);
  static const pinkSoft = Color(0xFFFDE3EE);
  static const green = Color(0xFF2F9E64);
  static const red = Color(0xFFD24B4B);

  static const sendGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [sky, blue, Color(0xFFC88BEE)],
  );

  static const cardShadow = [
    BoxShadow(color: Color(0x0A000000), spreadRadius: .5),
    BoxShadow(color: Color(0x12141828), blurRadius: 56, offset: Offset(0, 18)),
    BoxShadow(color: Color(0x06141828), blurRadius: 16, offset: Offset(0, 4)),
  ];
  static const softShadow = [
    BoxShadow(color: Color(0x09000000), spreadRadius: .5),
    BoxShadow(color: Color(0x08141828), blurRadius: 20, offset: Offset(0, 6)),
  ];
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: C.blue, surface: C.bg),
    splashFactory: NoSplash.splashFactory,
  );
  return base.copyWith(textTheme: GoogleFonts.geistTextTheme(base.textTheme).apply(bodyColor: C.ink, displayColor: C.ink));
}

/// White rounded card used by every sheet.
class WhiteCard extends StatelessWidget {
  const WhiteCard({super.key, required this.child, this.radius = 26, this.padding});
  final Widget child;
  final double radius;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(radius), boxShadow: C.cardShadow),
        child: child,
      );
}

/// Small black pill button ("Done").
class DarkPill extends StatelessWidget {
  const DarkPill({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: const Color(0xFF16171B), borderRadius: BorderRadius.circular(17)),
          child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      );
}

/// Scales down a little while pressed. Swap in your own feedback later.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = .94});
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      );
}
