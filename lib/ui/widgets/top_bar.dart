import 'package:flutter/material.dart';

import '../../orb/orb_controller.dart';
import '../../state/app_state.dart';
import '../../theme.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  static const _labels = {
    OrbState.idle: 'Idle',
    OrbState.listening: 'Listening…',
    OrbState.thinking: 'Thinking…',
    OrbState.speaking: 'On it',
  };

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
      child: Row(children: [
        _RoundButton(icon: Icons.grid_view_rounded, onTap: () {}),
        Expanded(
          child: Column(children: [
            const Text('Your Guide', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -.3)),
            const SizedBox(height: 2),
            ListenableBuilder(
              listenable: s.orb,
              builder: (_, _) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(_labels[s.orb.state]!, key: ValueKey(s.orb.state),
                    style: const TextStyle(fontSize: 12, color: C.ink2, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
        Stack(clipBehavior: Clip.none, children: [
          _RoundButton(icon: Icons.inventory_2_outlined, onTap: s.openActivity),
          Positioned(
            right: 5,
            top: 5,
            child: AnimatedScale(
              scale: s.badge ? 1 : 0,
              duration: const Duration(milliseconds: 420),
              curve: Curves.elasticOut,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: const Color(0xFFE25BD5),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: C.softShadow),
          child: Icon(icon, size: 17, color: const Color(0xFF2A2D33)),
        ),
      );
}
