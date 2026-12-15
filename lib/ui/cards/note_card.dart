import 'package:flutter/material.dart';

import '../../theme.dart';

/// Fallback for commands the mock agent doesn't know: adds it as a task.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.text, required this.onDone});
  final String text;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => WhiteCard(
        padding: const EdgeInsets.fromLTRB(20, 18, 14, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          const Text('NOTED', style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: C.mute, fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -.6, color: C.ink)),
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.check_rounded, size: 16, color: C.green),
            const SizedBox(width: 5),
            const Expanded(child: Text('Added to your tasks', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: C.green))),
            DarkPill(label: 'Done', onTap: onDone),
          ]),
        ]),
      );
}
