import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../state/app_state.dart';
import '../../theme.dart';
import '../attach/att_thumb.dart';
import '../attach/att_viewer.dart';

/// "+ · text field · mic · send". While listening it shows a live waveform.
class InputBar extends StatefulWidget {
  const InputBar({super.key});

  @override
  State<InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<InputBar> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send(AppState s) {
    final t = _text.text.trim();
    if (t.isEmpty && s.pending.isEmpty) return;
    _text.clear();
    _focus.unfocus();
    s.pending.isEmpty ? s.agent.run(t) : s.agent.sendPending(t);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final active = _focus.hasFocus || s.listening;
    final staged = s.pending.isNotEmpty;

    final plus = Pressable(
      onTap: () {
        _focus.unfocus();
        s.setAttach(s.attach == Attach.none ? Attach.menu : Attach.none);
      },
      child: AnimatedRotation(
        turns: s.attach == Attach.none ? 0 : .125, // + turns into ×
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        child: const Icon(Icons.add_rounded, size: 22, color: Color(0xFF3A3D44)),
      ),
    );
    final field = s.listening
        ? const Row(
            children: [
              _Wave(),
              SizedBox(width: 8),
              Text('Listening…', style: TextStyle(fontSize: 15, color: C.blue)),
            ],
          )
        : TextField(
            controller: _text,
            focusNode: _focus,
            onSubmitted: (_) => _send(s),
            textInputAction: TextInputAction.send,
            cursorColor: const Color(0xFF5B7CF5),
            style: const TextStyle(fontSize: 15, color: Color(0xFF1A1C21)),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: staged ? 'Summarize, rephrase, convert…' : 'Ask Your Guide…',
              hintStyle: const TextStyle(color: Color(0xFFA9ACB3), fontSize: 15),
            ),
          );
    final mic = Pressable(
      onTap: s.listening ? s.agent.cancel : s.agent.listen,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 34,
        height: 34,
        decoration: BoxDecoration(shape: BoxShape.circle, color: s.listening ? C.blue.withValues(alpha: .16) : Colors.transparent),
        child: Icon(s.listening ? Icons.stop_rounded : Icons.mic_none_rounded, size: 19, color: const Color(0xFF6B6F78)),
      ),
    );
    final send = Pressable(
      onTap: () => _send(s),
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: C.blue,
          boxShadow: [BoxShadow(color: Color(0x4D6E82FA), blurRadius: 10, offset: Offset(0, 3))],
        ),
        child: const Icon(Icons.arrow_upward_rounded, size: 19, color: Colors.white),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // picked items fanned out, tucked behind the bar (painted first);
          // the strip above the bar is the bar's padding, so taps fall through to them
          if (staged) Positioned(left: 14, top: 10, child: _Fan(items: s.pending)),
          // The bar leaves 44px of room on top while items are staged, so the
          // fanned photos sit inside the stack and can be tapped.
          AnimatedPadding(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.only(top: s.pending.isEmpty ? 0 : 44),
            child: _SlideAway(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(color: active ? C.blue.withValues(alpha: .6) : const Color(0x0A000000), spreadRadius: active ? 1.4 : .5),
                    const BoxShadow(color: Color(0x0F141828), blurRadius: 12, offset: Offset(0, 4)),
                  ],
                ),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.bottomCenter,
                  child: staged
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 7, 7),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  _CountChip(items: s.pending, onClear: s.clearPending),
                                  const SizedBox(width: 10),
                                  Expanded(child: field),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(children: [plus, const Spacer(), mic, const SizedBox(width: 4), send]),
                            ],
                          ),
                        )
                      : SizedBox(
                          height: 52,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 14, right: 7),
                            child: Row(
                              children: [
                                plus,
                                const SizedBox(width: 8),
                                Expanded(child: field),
                                mic,
                                const SizedBox(width: 4),
                                send,
                              ],
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slides the bar down and fades it while a page (the photo viewer) sits on
/// top, and brings it back up as that page closes. The fan stays put.
class _SlideAway extends StatelessWidget {
  const _SlideAway({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cover = ModalRoute.of(context)?.secondaryAnimation;
    if (cover == null) return child;
    return AnimatedBuilder(
      animation: cover,
      child: child,
      builder: (_, child) {
        final t = Curves.easeInOutCubic.transform(cover.value.clamp(0.0, 1.0));
        return Transform.translate(
          offset: Offset(0, 120 * t),
          child: Opacity(opacity: 1 - t, child: child),
        );
      },
    );
  }
}

/// "3 files" / "2 photos" pill with a small × to drop them all.
class _CountChip extends StatelessWidget {
  const _CountChip({required this.items, required this.onClear});
  final List<Att> items;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final n = items.length;
    final photos = items.every((a) => a.isPhoto);
    final label = '$n ${photos ? 'photo' : 'file'}${n == 1 ? '' : 's'}';
    return Pressable(
      onTap: onClear,
      child: Container(
        height: 26,
        padding: const EdgeInsets.only(left: 10, right: 6),
        decoration: BoxDecoration(color: const Color(0xFFF1F2F4), borderRadius: BorderRadius.circular(9)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Color(0xFF3A3D44)),
            ),
            const SizedBox(width: 3),
            const Icon(Icons.close_rounded, size: 13, color: Color(0xFF8D9097)),
          ],
        ),
      ),
    );
  }
}

/// Up to three picked items, slightly rotated like a little stack of prints.
/// Staged items as a little carousel above the bar. Swipe sideways (or
/// long-press and drag) and the cards orbit around a ring; let go and it
/// springs to the nearest card. Tap opens the front one big.
class _Fan extends StatefulWidget {
  const _Fan({required this.items});
  final List<Att> items;

  @override
  State<_Fan> createState() => _FanState();
}

class _FanState extends State<_Fan> with SingleTickerProviderStateMixin {
  // ring position: whole numbers mean a card sits at the front
  late final _rot = AnimationController.unbounded(vsync: this, value: 1);
  int _count = 0;
  int _lastTick = 1;
  double _pressX = 0;

  @override
  void dispose() {
    _rot.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _count = widget.items.length;
  }

  @override
  void didUpdateWidget(_Fan old) {
    super.didUpdateWidget(old);
    // new picks: bring the newest card back to the front (outside build)
    if (widget.items.length != _count) {
      _count = widget.items.length;
      _rot.value = 1;
      _lastTick = 1;
    }
  }

  int get _n => math.min(widget.items.length, 6);
  List<Att> get _shown => widget.items.length > 6 ? widget.items.sublist(widget.items.length - 6) : widget.items;

  // the card at the front of the ring
  int get _front {
    final n = _n;
    return n == 0 ? 0 : ((-_rot.value.round()) % n + n) % n;
  }

  void _nudge(double dx) {
    _rot.stop();
    _rot.value += dx / 55;
    final t = _rot.value.round();
    if (t != _lastTick) {
      _lastTick = t;
      HapticFeedback.selectionClick();
    }
  }

  void _settle(double vx) {
    final v = vx / 55;
    final target = (_rot.value + (v * .12).clamp(-1.5, 1.5)).roundToDouble();
    _rot.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 170, damping: 19), _rot.value, target, v));
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    final n = shown.length;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: n == 0 ? null : () => AttViewer.open(context, widget.items, widget.items.length - n + _front),
      onHorizontalDragUpdate: (d) => _nudge(d.delta.dx),
      onHorizontalDragEnd: (d) => _settle(d.velocity.pixelsPerSecond.dx),
      onLongPressStart: (d) {
        HapticFeedback.mediumImpact();
        _pressX = d.localPosition.dx;
      },
      onLongPressMoveUpdate: (d) {
        _nudge(d.localPosition.dx - _pressX);
        _pressX = d.localPosition.dx;
      },
      onLongPressEnd: (d) => _settle(d.velocity.pixelsPerSecond.dx),
      child: SizedBox(
        width: 140,
        height: 70,
        child: AnimatedBuilder(
          animation: _rot,
          builder: (_, _) {
            // place every card on the ring, then paint back to front
            final cards = <({double z, int i, Widget w})>[];
            for (var i = 0; i < n; i++) {
              final rel = n == 1 ? 0.0 : ((i + _rot.value) % n + n) % n;
              final th = rel / n * 2 * math.pi;
              final z = math.cos(th); // 1 = front, -1 = back
              final depth = (1 - z) / 2; // 0 front … 1 back
              cards.add((
                z: z,
                i: i,
                // keyed so re-sorting by depth moves cards instead of
                // rebuilding them (which replayed the entry slide = glitch)
                w: Positioned(
                  key: ObjectKey(shown[i]),
                  left: 44 + 40 * math.sin(th),
                  top: 4 - 8 * depth,
                  child: Transform.rotate(
                    angle: .16 * math.sin(th),
                    child: Transform.scale(
                      scale: 1 - .2 * depth,
                      child: Opacity(
                        opacity: 1 - .35 * depth,
                        child: TweenAnimationBuilder<double>(
                          key: ObjectKey(shown[i]),
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, child) => Transform.translate(offset: Offset(0, (1 - v) * 40), child: child),
                          child: Container(
                            width: 46,
                            height: 58,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Color.lerp(const Color(0x22141828), const Color(0x0A141828), depth)!,
                                  blurRadius: 10 + 4 * (1 - depth),
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Hero(
                              tag: shown[i],
                              // card stays put behind the bar while the copy flies above it
                              placeholderBuilder: (_, _, child) => child,
                              flightShuttleBuilder: AttViewer.shuttle,
                              child: ClipRRect(borderRadius: BorderRadius.circular(5), child: AttThumb(shown[i])),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ));
            }
            cards.sort((a, b) => a.z != b.z ? a.z.compareTo(b.z) : a.i.compareTo(b.i));
            return Stack(clipBehavior: Clip.none, children: [for (final c in cards) c.w]);
          },
        ),
      ),
    );
  }
}

/// Little gradient bars that bounce while listening.
class _Wave extends StatefulWidget {
  const _Wave();

  @override
  State<_Wave> createState() => _WaveState();
}

class _WaveState extends State<_Wave> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) {
      final t = _c.value * 10;
      return Row(
        children: List.generate(12, (i) {
          final h = 4 + 14 * (.35 + .65 * (math.sin(t * 11 + i * 1.3) * math.sin(t * 4.3 + i * .7)).abs());
          return Container(
            width: 3,
            height: h,
            margin: const EdgeInsets.symmetric(horizontal: 1.2),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: C.blue),
          );
        }),
      );
    },
  );
}
