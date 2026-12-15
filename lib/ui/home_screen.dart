import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../orb/orb_controller.dart';
import '../orb/orb_view.dart';
import '../state/app_state.dart';
import 'attach/attach_layer.dart';
import 'cards/card_for.dart';
import 'widgets/chat_thread.dart';
import 'widgets/input_bar.dart';
import 'widgets/shimmer_text.dart';
import 'widgets/suggestion_row.dart';
import 'widgets/top_bar.dart';
import 'widgets/top_sheet_host.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _barH = 70; // input bar + bottom gap, measured each layout
  double _topH = 110; // status bar + app bar, measured each layout

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;

    // orb scale: smaller with the keyboard up, a bit bigger while listening
    final orbScale = keyboard ? .78 : (s.listening ? 1.08 : 1.0);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(children: [
        // Content fills the whole screen; the chat scrolls under both the app bar and the input bar.
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(scale: Tween(begin: .96, end: 1.0).animate(a), child: c),
            ),
            child: s.chatOpen
                ? ChatThread(key: const ValueKey('chat'), topInset: _topH, bottomInset: _barH)
                : Padding(
                    key: const ValueKey('orb'),
                    padding: EdgeInsets.only(top: _topH),
                    child: Column(children: [
                      Expanded(
                        child: LayoutBuilder(builder: (context, box) {
                          final orbSize = (box.maxHeight * .62).clamp(160.0, 320.0);
                          return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            AnimatedScale(
                              scale: orbScale,
                              duration: const Duration(milliseconds: 700),
                              curve: Curves.easeOutBack,
                              child: OrbView(controller: s.orb, size: orbSize),
                            ),
                            SizedBox(height: 92, child: _CenterText(keyboard: keyboard)),
                          ]);
                        }),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: keyboard || s.pending.isNotEmpty ? const SizedBox(width: double.infinity) : const SuggestionRow(),
                      ),
                      SizedBox(height: _barH),
                    ]),
                  ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: _Measure(
            onSize: (h) {
              if ((h - _topH).abs() > .5) setState(() => _topH = h);
            },
            child: const SafeArea(bottom: false, child: TopBar()),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _Measure(
            onSize: (h) {
              if ((h - _barH).abs() > .5) setState(() => _barH = h);
            },
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: 10),
              const InputBar(),
              SizedBox(height: keyboard ? 10 : MediaQuery.paddingOf(context).bottom + 6),
            ]),
          ),
        ),
        Positioned.fill(
          child: TopSheetHost(
            card: s.card,
            onDismiss: s.closeCard,
            builder: (c) => cardFor(context, c),
          ),
        ),
        const Positioned.fill(child: AttachLayer()),
      ]),
    );
  }
}

/// Under the orb: greeting, or the live transcript, or the current thinking line.
class _CenterText extends StatelessWidget {
  const _CenterText({required this.keyboard});
  final bool keyboard;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    Widget child;
    if (s.listening) {
      child = Padding(
        key: const ValueKey('tx'),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Text(s.transcript, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -.5, height: 1.3, color: Color(0xFF1F2126))),
      );
    } else if (s.step != null) {
      child = ShimmerText(s.step!, key: ValueKey(s.step));
    } else if (!keyboard && s.card == null && s.orb.state != OrbState.thinking) {
      child = const _Greeting(key: ValueKey('hi'));
    } else {
      child = const SizedBox(key: ValueKey('none'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (c, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(position: Tween(begin: const Offset(0, .35), end: Offset.zero).animate(a), child: c),
      ),
      layoutBuilder: (cur, prev) => Stack(alignment: Alignment.topCenter, children: [...prev, ?cur]),
      child: child,
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({super.key});

  String get _part {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        ShaderMask(
          shaderCallback: (r) => const LinearGradient(colors: [Color(0xFF86AEF8), Color(0xFF9AA6F3), Color(0xFFD093E6)]).createShader(r),
          child: Text('$_part, Maya', style: const TextStyle(fontSize: 17, color: Colors.white, letterSpacing: -.2)),
        ),
        const SizedBox(height: 6),
        const Text('What should I handle?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -.8, color: Color(0xFF26282D))),
      ]);
}

/// Reports its child's height after layout (used to pad content above the input bar).
class _Measure extends SingleChildRenderObjectWidget {
  const _Measure({required this.onSize, super.child});
  final ValueChanged<double> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasure(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasure r) => r.onSize = onSize;
}

class _RenderMeasure extends RenderProxyBox {
  _RenderMeasure(this.onSize);
  ValueChanged<double> onSize;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    final h = size.height;
    if (h != _last) {
      _last = h;
      WidgetsBinding.instance.addPostFrameCallback((_) => onSize(h));
    }
  }
}
