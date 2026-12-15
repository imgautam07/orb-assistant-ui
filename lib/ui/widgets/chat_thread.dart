import 'dart:ui';

import 'package:flutter/material.dart';

import '../../orb/orb_controller.dart';
import '../../orb/orb_view.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../attach/att_thumb.dart';
import 'shimmer_text.dart';

/// Chat mode: a small orb up top, the conversation below.
/// User bubbles sit right in solid blue; answers sit left and type along with the voice.
class ChatThread extends StatelessWidget {
  const ChatThread({super.key, this.topInset = 0, this.bottomInset = 0});

  /// Height of the app bar floating over the top of the list.
  final double topInset;

  /// Height of the input bar floating over the bottom of the list.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final items = <Widget>[
      for (var i = 0; i < s.chat.length; i++) _Bubble(key: ValueKey(i), msg: s.chat[i]),
      if (s.step != null) const _ThinkingBubble(key: ValueKey('think')),
    ];
    // The orb stays big and centred for the first couple of exchanges,
    // then tucks into the top-left corner once the chat needs the room.
    final compact = s.chat.length >= 5;
    const dur = Duration(milliseconds: 650);
    const curve = Curves.easeInOutCubic;
    final status = ListenableBuilder(
      listenable: s.orb,
      builder: (_, _) => Text(switch (s.orb.state) {
        OrbState.speaking => 'Speaking…',
        OrbState.thinking => 'Thinking…',
        OrbState.listening => 'Listening…',
        OrbState.idle => s.responder.live ? 'Claude' : 'Demo replies',
      }, style: const TextStyle(fontSize: 13, color: C.ink2, fontWeight: FontWeight.w500)),
    );
    final headerH = compact ? 76.0 : 204.0;
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        // Bottom: messages sit right on the input bar and fade out as they slide under it.
        final fadeEnd = ((h - bottomInset - 10) / h).clamp(0.0, 1.0);
        final fadeStart = ((h - bottomInset * .5) / h).clamp(0.0, 1.0);
        return TweenAnimationBuilder<double>(
          tween: Tween(end: headerH),
          duration: dur,
          curve: curve,
          builder: (context, hv, _) => Stack(
            children: [
              Positioned.fill(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [Colors.white, Colors.white, Color(0x00FFFFFF)],
                    stops: [0, fadeEnd.clamp(0.0, fadeStart), fadeStart],
                  ).createShader(r),
                  child: ListView(
                    reverse: true,
                    padding: EdgeInsets.fromLTRB(16, topInset + hv + 8, 16, bottomInset + 6),
                    children: items.reversed.toList(),
                  ),
                ),
              ),
              // Top: messages scroll up under the orb header and the app bar, blurring more the higher they go.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: topInset + hv + 48,
                child: const IgnorePointer(child: ProgressiveBlur(tint: C.bg)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: topInset,
                height: hv,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final orb = compact ? 64.0 : 190.0;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedPositioned(
                          duration: dur,
                          curve: curve,
                          left: compact ? 20 : (box.maxWidth - orb) / 2,
                          top: compact ? 6 : -8,
                          width: orb,
                          height: orb,
                          child: FittedBox(child: OrbView(controller: s.orb, size: 190)),
                        ),
                        AnimatedPositioned(
                          duration: dur,
                          curve: curve,
                          left: compact ? 92 : 0,
                          right: compact ? 110 : 0,
                          top: compact ? 29 : 170,
                          child: AnimatedAlign(
                            duration: dur,
                            curve: curve,
                            alignment: compact ? Alignment.centerLeft : Alignment.center,
                            child: status,
                          ),
                        ),
                        Positioned(
                          right: 16,
                          top: 15,
                          child: Row(
                            children: [
                              _IconPill(
                                icon: s.voice.muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                onTap: () {
                                  s.voice.muted = !s.voice.muted;
                                  if (s.voice.muted) s.voice.stop();
                                  s.setStep(s.step); // refresh
                                },
                              ),
                              const SizedBox(width: 8),
                              _IconPill(icon: Icons.close_rounded, onTap: s.closeChat),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({super.key, required this.msg});
  final ChatMsg msg;

  @override
  Widget build(BuildContext context) {
    final user = msg.user;
    final text = msg.text.substring(0, msg.shown);
    final files = msg.atts.where((a) => !a.isPhoto).toList();
    final photos = msg.atts.where((a) => a.isPhoto).toList();
    final bubble = text.isNotEmpty || files.isNotEmpty || photos.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (photos.isNotEmpty) _Photos(items: photos),
        if (bubble) _bubble(context, user, text, files),
      ],
    );
  }

  Widget _bubble(BuildContext context, bool user, String text, List<Att> files) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (_, k, child) => Opacity(
        opacity: k,
        child: Transform.translate(offset: Offset(0, (1 - k) * 14), child: child),
      ),
      child: Align(
        alignment: user ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 5),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            decoration: BoxDecoration(
              color: user ? C.blue : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(user ? 20 : 6),
                bottomRight: Radius.circular(user ? 6 : 20),
              ),
              boxShadow: user ? null : C.softShadow,
            ),
            // grows as the words are spoken
            child: AnimatedSize(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              alignment: Alignment.topLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final f in files)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: _FileChip(name: f.file!),
                    ),
                  if (text.isNotEmpty || files.isEmpty) ...[
                    if (files.isNotEmpty) const SizedBox(height: 6),
                    Text(text.isEmpty ? ' ' : text, style: _style(user)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextStyle _style(bool user) => TextStyle(fontSize: 15.5, height: 1.38, letterSpacing: -.1, color: user ? Colors.white : C.ink2);
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: C.softShadow),
      child: const ShimmerText('Thinking…', size: 15),
    ),
  );
}

class _IconPill extends StatelessWidget {
  const _IconPill({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: C.softShadow),
      child: Icon(icon, size: 17, color: C.ink2),
    ),
  );
}

/// A sent photo: rounded, right-aligned, pops in with a little scale.
/// User photos: one big, or a small right-aligned grid for several.
class _Photos extends StatelessWidget {
  const _Photos({required this.items});
  final List<Att> items;

  @override
  Widget build(BuildContext context) {
    final one = items.length == 1;
    final size = one ? const Size(220, 220) : const Size(104, 104);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeOutCubic,
      builder: (_, k, child) => Opacity(
        opacity: k,
        child: Transform.scale(scale: .9 + .1 * k, alignment: Alignment.bottomRight, child: child),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        constraints: const BoxConstraints(maxWidth: 220),
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final a in items)
              Container(
                width: size.width,
                height: one && a.bytes != null ? null : size.height,
                constraints: const BoxConstraints(maxHeight: 280),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(one ? 22 : 16), boxShadow: C.softShadow),
                child: ClipRRect(borderRadius: BorderRadius.circular(one ? 22 : 16), child: AttThumb(a)),
              ),
          ],
        ),
      ),
    );
  }
}

class _FileChip extends StatelessWidget {
  const _FileChip({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .22), borderRadius: BorderRadius.circular(9)),
        child: const Icon(Icons.description_outlined, size: 18, color: Colors.white),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white),
        ),
      ),
    ],
  );
}

/// Blur that gets stronger toward the top edge, with a soft wash of [tint]
/// so text above it stays readable. Built from many thin stacked backdrop
/// blurs so the steps between them are not visible.
class ProgressiveBlur extends StatelessWidget {
  const ProgressiveBlur({super.key, required this.tint, this.steps = 14, this.maxSigma = 14});
  final Color tint;
  final int steps;
  final double maxSigma; // blur of the top-most band

  // Bands near the bottom edge blur very little, so the blur has no visible start line.
  double _sigma(int i) => maxSigma * ((i + 1) / steps) * ((i + 1) / steps);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final h = box.maxHeight;
      return Stack(
        children: [
          for (var i = 0; i < steps; i++)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: h * (1 - i / steps),
              // Each band blurs what the band before it already blurred, so the
              // blur builds up toward the top. (A ShaderMask here would make the
              // backdrop blur an empty layer, so the bands are plain.)
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: _sigma(i), sigmaY: _sigma(i)),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [tint.withValues(alpha: .97), tint.withValues(alpha: .9), tint.withValues(alpha: .55), tint.withValues(alpha: 0)],
                stops: const [0, .55, .8, 1],
              ),
            ),
            child: const SizedBox.expand(),
          ),
        ],
      );
    },
  );
}
