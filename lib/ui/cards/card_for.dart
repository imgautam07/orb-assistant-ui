import 'package:flutter/widgets.dart';

import '../../state/app_state.dart';
import 'activity_sheet.dart';
import 'boarding_pass_card.dart';
import 'day_picker_card.dart';
import 'move_meeting_card.dart';
import 'note_card.dart';
import 'range_calendar_card.dart';

/// Maps a card spec to its widget. Add new card types here.
Widget cardFor(BuildContext context, CardSpec c) {
  final s = AppScope.read(context);
  switch (c.kind) {
    case CardKind.moveMeeting:
      return MoveMeetingCard(onDone: s.agent.finishMove);
    case CardKind.pickDay:
      return DayPickerCard(onPick: s.agent.pickDay);
    case CardKind.boardingPass:
      return BoardingPassCard(day: c.data['day'] as int? ?? 16, onClose: s.closeCard);
    case CardKind.rangeCalendar:
      return RangeCalendarCard(
        from: DateTime(2026, 12, c.data['from'] as int),
        to: DateTime(2026, 12, c.data['to'] as int),
        onDone: s.agent.finishVacation,
      );
    case CardKind.note:
      final t = c.data['text'] as String;
      return NoteCard(text: t, onDone: () => s.agent.finishNote(t));
    case CardKind.activity:
      return ActivitySheet(state: s);
  }
}

/// Runs a one-shot animation shortly after a card lands.
mixin CardIntro<T extends StatefulWidget> on State<T>, TickerProvider {
  late final AnimationController intro;

  void startIntro(Duration length, {Duration delay = const Duration(milliseconds: 550)}) {
    intro = AnimationController(vsync: this, duration: length);
    Future.delayed(delay, () {
      if (mounted) intro.forward();
    });
  }

  /// Value of [intro] mapped into a sub-range, eased.
  double seg(double a, double b, [Curve curve = Curves.easeInOutCubic]) => curve.transform(((intro.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  void dispose() {
    intro.dispose();
    super.dispose();
  }
}
