import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme.dart';
import 'photos_panel.dart';

/// Everything the "+" button opens: the menu and the photo grid.
/// Each one grows out of the bottom-left corner (where "+" sits) over a soft blur.
class AttachLayer extends StatelessWidget {
  const AttachLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final open = s.attach != Attach.none;
    final bottom = MediaQuery.paddingOf(context).bottom + 6;

    return Stack(children: [
      // tap-away scrim with a light blur
      IgnorePointer(
        ignoring: !open,
        child: GestureDetector(
          onTap: () => s.setAttach(Attach.none),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: open ? 1 : 0),
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => v == 0
                ? const SizedBox.expand()
                : BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10 * v, sigmaY: 10 * v),
                    child: ColoredBox(color: const Color(0xFFF4F4F6).withValues(alpha: .35 * v), child: const SizedBox.expand()),
                  ),
          ),
        ),
      ),
      Positioned(
        left: 13,
        right: 13,
        bottom: bottom,
        child: AnimatedSwitcher(
          // Open: grows out of the "+" corner with only a hint of overshoot.
          // Close: shrinks back into the corner; it stays solid and only
          // vanishes in the last few frames, so it reads as "going back in".
          duration: const Duration(milliseconds: 420),
          reverseDuration: const Duration(milliseconds: 300),
          switchInCurve: const Cubic(.22, 1.03, .36, 1), // ~3% overshoot
          switchOutCurve: const Cubic(.5, 0, .75, 0), // ease-in
          // (the overshoot curve goes slightly past 1, so the fade is clamped by hand)
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a.drive(Animatable.fromCallback((v) => (v / .18).clamp(0.0, 1.0))),
            child: ScaleTransition(
              scale: Tween(begin: .12, end: 1.0).animate(a),
              alignment: Alignment.bottomLeft,
              child: _ExitGuard(animation: a, child: c),
            ),
          ),
          layoutBuilder: (cur, prev) => Stack(alignment: Alignment.bottomLeft, children: [...prev, ?cur]),
          child: switch (s.attach) {
            Attach.none => const SizedBox.shrink(key: ValueKey('none')),
            Attach.menu => const Align(key: ValueKey('menu'), alignment: Alignment.bottomLeft, child: _Menu()),
            Attach.photos => const PhotosPanel(key: ValueKey('photos')),
          },
        ),
      ),
    ]);
  }
}

class _Menu extends StatelessWidget {
  const _Menu();

  Future<void> _files(AppState s) async {
    s.setAttach(Attach.none);
    try {
      final picked = await FilePicker.pickFiles();
      s.addPending([for (final f in picked) Att.file(f.name)]);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final items = [
      (Icons.photo_outlined, 'Photos', () => s.setAttach(Attach.photos), false),
      (Icons.attach_file_rounded, 'Files', () => _files(s), false),
      (Icons.psychology_outlined, 'Think harder', s.toggleThinkHarder, s.thinkHarder),
    ];
    return Container(
      width: 252,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFECEDF0)),
        boxShadow: C.cardShadow,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < items.length; i++)
          _MenuRow(icon: items[i].$1, label: items[i].$2, onTap: items[i].$3, on: items[i].$4, index: i),
      ]),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, required this.onTap, required this.on, required this.index});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool on;
  final int index;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        // rows ripple in from the bottom (nearest the "+") upward
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 380 + (2 - index) * 45),
        curve: Curves.easeOutCubic,
        builder: (_, k, child) => Opacity(opacity: k, child: Transform.translate(offset: Offset(0, (1 - k) * 10), child: child)),
        child: Pressable(
          onTap: onTap,
          scale: .97,
          child: Container(
            color: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Row(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: on ? C.blue : const Color(0xFFF2F3F5), shape: BoxShape.circle),
                child: Icon(icon, size: 20, color: on ? Colors.white : const Color(0xFF3A3D44)),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 16, color: Color(0xFF1C1D21), letterSpacing: -.2))),
              if (on) const Icon(Icons.check_rounded, size: 18, color: C.blue),
              const SizedBox(width: 6),
            ]),
          ),
        ),
      );
}

/// Round frosted button used at the bottom of the camera and photo panels.
class GlassButton extends StatelessWidget {
  const GlassButton({super.key, required this.child, required this.onTap, this.size = 50, this.padding});
  final Widget child;
  final VoidCallback onTap;
  final double size;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              height: size,
              constraints: BoxConstraints(minWidth: size),
              padding: padding,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .72),
                borderRadius: BorderRadius.circular(size),
                border: Border.all(color: Colors.white.withValues(alpha: .8)),
              ),
              child: child,
            ),
          ),
        ),
      );
}

/// Blocks taps on a panel while it is shrinking away, so a quick second tap
/// can't hit "Add" twice.
class _ExitGuard extends StatefulWidget {
  const _ExitGuard({required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;

  @override
  State<_ExitGuard> createState() => _ExitGuardState();
}

class _ExitGuardState extends State<_ExitGuard> {
  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    super.dispose();
  }

  void _onStatus(AnimationStatus _) => setState(() {});

  @override
  Widget build(BuildContext context) =>
      IgnorePointer(ignoring: widget.animation.status == AnimationStatus.reverse, child: widget.child);
}
