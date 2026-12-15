import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_state.dart';
import '../../theme.dart';
import 'att_thumb.dart';

/// Full-screen look at the items staged in the input bar. Swipe sideways
/// between them, tap a thumbnail to jump, drag down or tap × to close,
/// and the bin removes one from what will be sent.
class AttViewer extends StatefulWidget {
  const AttViewer({super.key, required this.items, required this.initial});
  final List<Att> items;
  final int initial;

  /// Flying copy fades in near the chat box on open and fades out as it lands
  /// back, so it seems to sink behind the bar instead of snapping under it.
  static Widget shuttle(BuildContext _, Animation<double> anim, HeroFlightDirection dir, BuildContext from, BuildContext to) {
    // the viewer's hero is the destination on push, the source on pop
    final viewerHero = (dir == HeroFlightDirection.push ? to : from).widget as Hero;
    final fade = CurvedAnimation(
      parent: anim,
      curve: const Interval(0, .4, curve: Curves.easeOut),
    );
    return FadeTransition(opacity: fade, child: viewerHero.child);
  }

  static Future<void> open(BuildContext context, List<Att> items, int index) => Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => AttViewer(items: items, initial: index),
      transitionsBuilder: (_, a, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: child,
      ),
    ),
  );

  @override
  State<AttViewer> createState() => _AttViewerState();
}

class _AttViewerState extends State<AttViewer> {
  late final _page = PageController(initialPage: widget.initial, viewportFraction: .9);
  late int _i = widget.initial;
  double _drag = 0; // px pulled down

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _remove(AppState s) {
    final a = widget.items[_i];
    s.removePending(a);
    if (s.pending.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _i = _i.clamp(0, s.pending.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final items = widget.items; // same list as s.pending, so removals show up here
    final pad = MediaQuery.paddingOf(context);
    final fade = (1 - _drag / 400).clamp(0.0, 1.0);

    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        onVerticalDragUpdate: (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(0, 600)),
        onVerticalDragEnd: (d) {
          if (_drag > 120 || d.velocity.pixelsPerSecond.dy > 900) {
            Navigator.of(context).pop();
          } else {
            setState(() => _drag = 0);
          }
        },
        child: Stack(
          children: [
            // light frosted backdrop
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24 * fade, sigmaY: 24 * fade),
                child: ColoredBox(color: C.bg.withValues(alpha: .86 * fade)),
              ),
            ),
            // photos
            Positioned.fill(
              top: pad.top + 64,
              bottom: pad.bottom + 110,
              child: Transform.translate(
                offset: Offset(0, _drag),
                child: Transform.scale(
                  scale: 1 - (_drag / 2000).clamp(0.0, .15),
                  child: PageView.builder(
                    controller: _page,
                    itemCount: items.length,
                    onPageChanged: (i) => setState(() => _i = i),
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Center(child: _Big(att: items[i])),
                    ),
                  ),
                ),
              ),
            ),
            // top bar: close · counter · remove
            Positioned(
              left: 16,
              right: 16,
              top: pad.top + 8,
              child: Opacity(
                opacity: fade,
                child: Row(
                  children: [
                    _Pill(icon: Icons.close_rounded, onTap: () => Navigator.of(context).pop()),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: C.softShadow),
                      child: Text(
                        '${_i + 1} of ${items.length}',
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: C.ink2),
                      ),
                    ),
                    const Spacer(),
                    _Pill(icon: Icons.delete_outline_rounded, onTap: () => _remove(s)),
                  ],
                ),
              ),
            ),
            // thumbnail strip: tap to jump, long-press and drag to reorder
            Positioned(
              left: 0,
              right: 0,
              bottom: pad.bottom + 24,
              height: 72,
              child: Opacity(
                opacity: fade,
                child: Center(
                  child: ReorderableListView.builder(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    buildDefaultDragHandles: false,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    onReorderStart: (_) => HapticFeedback.mediumImpact(),
                    onReorderItem: (from, to) {
                      final current = items[_i];
                      s.movePending(from, to);
                      HapticFeedback.selectionClick();
                      final ni = items.indexOf(current);
                      setState(() => _i = ni);
                      _page.jumpToPage(ni);
                    },
                    proxyDecorator: (child, _, anim) => AnimatedBuilder(
                      animation: anim,
                      builder: (_, c) {
                        final t = Curves.easeOutCubic.transform(anim.value.clamp(0.0, 1.0));
                        return Transform.scale(
                          scale: 1 + .14 * t,
                          child: Transform.rotate(angle: -.05 * t, child: c),
                        );
                      },
                      child: child,
                    ),
                    itemBuilder: (_, i) => ReorderableDelayedDragStartListener(
                      key: ObjectKey(items[i]),
                      index: i,
                      child: GestureDetector(
                        onTap: () => _page.animateToPage(i, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            width: i == _i ? 54 : 46,
                            height: i == _i ? 54 : 46,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: i == _i ? C.blue : Colors.white, width: 2),
                              boxShadow: C.softShadow,
                            ),
                            child: ClipRRect(borderRadius: BorderRadius.circular(9), child: AttThumb(items[i], cacheWidth: 200)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One item, as big as fits, with rounded corners and a soft shadow.
class _Big extends StatelessWidget {
  const _Big({required this.att});
  final Att att;

  @override
  Widget build(BuildContext context) {
    final child = att.isPhoto
        ? AttThumb(att, fit: BoxFit.contain, cacheWidth: 1200)
        : SizedBox(
            width: 230,
            height: 300,
            child: FittedBox(child: SizedBox(width: 92, height: 120, child: AttThumb(att))),
          );
    return Hero(
      tag: att,
      flightShuttleBuilder: AttViewer.shuttle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [BoxShadow(color: Color(0x1F141828), blurRadius: 40, offset: Offset(0, 16))],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(22), child: child),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: C.softShadow),
      child: Icon(icon, size: 21, color: C.ink2),
    ),
  );
}
