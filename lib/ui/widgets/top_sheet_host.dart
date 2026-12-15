import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../state/app_state.dart';

/// Drops the current card in from the top with a spring while the screen
/// behind it blurs. Swipe the card up or tap the blur to dismiss.
///
/// Tuning knobs: [_inSpring] / [_outSpring], blur sigma, and the
/// slide distance in [build].
class TopSheetHost extends StatefulWidget {
  const TopSheetHost({super.key, required this.card, required this.builder, required this.onDismiss});
  final CardSpec? card;
  final Widget Function(CardSpec) builder;
  final VoidCallback onDismiss;

  @override
  State<TopSheetHost> createState() => _TopSheetHostState();
}

class _TopSheetHostState extends State<TopSheetHost> with SingleTickerProviderStateMixin {
  static final _inSpring = SpringDescription.withDampingRatio(mass: 1, stiffness: 240, ratio: .82);
  static final _outSpring = SpringDescription.withDampingRatio(mass: 1, stiffness: 320, ratio: 1);

  late final AnimationController _c = AnimationController.unbounded(vsync: this);
  CardSpec? _shown;
  double _drag = 0; // px the user has pulled the card up

  @override
  void initState() {
    super.initState();
    if (widget.card != null) _present(widget.card!);
  }

  @override
  void didUpdateWidget(TopSheetHost old) {
    super.didUpdateWidget(old);
    final next = widget.card;
    if (next?.id == _shown?.id) return;
    if (_shown != null) {
      _c.animateWith(SpringSimulation(_outSpring, _c.value, 0, 0)).then((_) {
        if (!mounted) return;
        setState(() => _shown = null);
        if (widget.card != null) _present(widget.card!);
      });
    } else if (next != null) {
      _present(next);
    }
  }

  void _present(CardSpec c) {
    setState(() {
      _shown = c;
      _drag = 0;
    });
    _c.value = 0;
    _c.animateWith(SpringSimulation(_inSpring, 0, 1, 0));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    if (shown == null) return const IgnorePointer(child: SizedBox.expand());
    final top = MediaQuery.paddingOf(context).top + 4;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final v = _c.value; // 0 hidden → 1 landed (springs slightly past 1)
        final vc = v.clamp(0.0, 1.0);
        return Stack(children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: widget.onDismiss,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24 * vc, sigmaY: 24 * vc),
                child: ColoredBox(color: const Color(0xFFF4F4F6).withValues(alpha: .42 * vc)),
              ),
            ),
          ),
          Positioned(
            top: top,
            left: 12,
            right: 12,
            child: GestureDetector(
              onVerticalDragUpdate: (d) => setState(() => _drag = (_drag - d.delta.dy).clamp(0, 400)),
              onVerticalDragEnd: (d) {
                if (_drag > 60 || d.velocity.pixelsPerSecond.dy < -500) {
                  widget.onDismiss();
                } else {
                  setState(() => _drag = 0);
                }
              },
              child: Transform.translate(
                offset: Offset(0, -_drag),
                child: FractionalTranslation(
                  translation: Offset(0, -(1 - v) * 1.25),
                  child: Transform.scale(
                    scale: .9 + .1 * vc,
                    alignment: Alignment.topCenter,
                    child: Opacity(opacity: (vc * 2.5).clamp(0.0, 1.0), child: child),
                  ),
                ),
              ),
            ),
          ),
        ]);
      },
      child: KeyedSubtree(key: ValueKey(shown.id), child: widget.builder(shown)),
    );
  }
}
