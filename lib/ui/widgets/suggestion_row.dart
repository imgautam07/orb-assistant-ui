import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme.dart';

class Suggestion {
  const Suggestion(this.icon, this.tint, this.ink, this.label, this.command);
  final IconData icon;
  final Color tint, ink;
  final String label, command;
}

const suggestions = [
  Suggestion(Icons.calendar_today_outlined, Color(0xFFEEF2FF), Color(0xFF5B7CF5), 'Move my review\nto tomorrow', 'Move my review to tomorrow'),
  Suggestion(Icons.flight_outlined, Color(0xFFFCEFFB), Color(0xFFD157C6), 'Block vacation\nDec 19 – 24', 'Block my vacation Dec 19 to 24'),
  Suggestion(Icons.mail_outline_rounded, Color(0xFFE9F8FD), Color(0xFF2BA9D8), 'Catch me up\non email', 'Catch me up on email'),
];

/// Horizontal cards that run off the right edge.
class SuggestionRow extends StatelessWidget {
  const SuggestionRow({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.read(context);
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final g = suggestions[i];
          return Pressable(
            onTap: () => s.agent.run(g.command),
            child: Container(
              width: 186,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: C.softShadow),
              child: Row(children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: g.tint, borderRadius: BorderRadius.circular(8)),
                  child: Icon(g.icon, size: 15, color: g.ink),
                ),
                const SizedBox(width: 9),
                Expanded(child: Text(g.label, style: const TextStyle(fontSize: 12.5, height: 1.25, fontWeight: FontWeight.w500, color: C.ink2))),
              ]),
            ),
          );
        },
      ),
    );
  }
}
