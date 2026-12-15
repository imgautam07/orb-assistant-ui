import 'dart:math' as math;

import 'package:cupertino_calendar_picker/cupertino_calendar_picker.dart';
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme.dart';
import 'card_for.dart';

/// Image-5 style "everything done so far": Today ring, this month's new
/// events, and the task list. Built live from [AppState] — rows cascade in,
/// done tasks tick off one by one.
class ActivitySheet extends StatefulWidget {
  const ActivitySheet({super.key, required this.state});
  final AppState state;

  @override
  State<ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends State<ActivitySheet> with SingleTickerProviderStateMixin, CardIntro {
  @override
  void initState() {
    super.initState();
    startIntro(const Duration(milliseconds: 2000), delay: const Duration(milliseconds: 250));
  }

  static const _accent = Color(0xFF6F6CF6);
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final _dateKey = GlobalKey();
  DateTime _day = _dateOnly(DateTime.now());

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  static bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  void _go(DateTime d) => setState(() => _day = _dateOnly(d));

  String get _title {
    final diff = _day.difference(_dateOnly(DateTime.now())).inDays;
    return switch (diff) {
      0 => 'Today',
      1 => 'Tomorrow',
      -1 => 'Yesterday',
      _ => '${_months[_day.month - 1].substring(0, 3)} ${_day.day}',
    };
  }

  Future<void> _pick() async {
    final box = _dateKey.currentContext?.findRenderObject() as RenderBox?;
    final now = DateTime.now();
    await showCupertinoCalendarPicker(
      context,
      widgetRenderBox: box,
      minimumDateTime: DateTime(now.year - 1, 1, 1),
      maximumDateTime: DateTime(now.year + 1, 12, 31),
      initialDateTime: _day,
      currentDateTime: now,
      mainColor: _accent,
      firstDayOfWeekIndex: 1,
      barrierColor: const Color(0x14000000),
      dismissBehavior: CalendarDismissBehavior.onOusideTapOrDateSelect,
      onDateSelected: _go,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tasks = s.tasks, events = s.events;
    final doneCount = tasks.where((t) => t.done).length;
    final week = _isoWeek(_day);
    final isToday = _same(_day, DateTime.now());

    return AnimatedBuilder(
      animation: intro,
      builder: (context, _) {
        // rows cascade in over the first ~40%, ticks follow one by one
        Widget row(int i, Widget w) {
          final k = seg(i * .035, i * .035 + .22, Curves.easeOutBack);
          return Transform.translate(
            offset: Offset(0, (1 - k) * -12),
            child: Opacity(opacity: k.clamp(0.0, 1.0), child: w),
          );
        }

        double tickAt(int i) => seg(.45 + i * .12, .45 + i * .12 + .14);
        var ticked = 0.0;
        for (var i = 0; i < doneCount; i++) {
          ticked += tickAt(i);
        }
        var r = 0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WhiteCard(
              radius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFD36B), Color(0xFFFFAE34)],
                      ),
                    ),
                    child: const Icon(Icons.calendar_today_rounded, size: 16, color: Colors.white),
                  ),
                  const SizedBox(width: 11),
                  // Tap the title to open the calendar picker.
                  GestureDetector(
                    key: _dateKey,
                    behavior: HitTestBehavior.opaque,
                    onTap: _pick,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _title,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -.6,
                                height: 1.1,
                                color: C.ink2,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: C.mute),
                          ],
                        ),
                        Text(
                          '${_wd[_day.weekday - 1]}, ${_months[_day.month - 1].substring(0, 3)} ${_day.day}',
                          style: const TextStyle(fontSize: 12, color: C.mute, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  _ArrowBtn(icon: Icons.chevron_left_rounded, onTap: () => _go(_day.subtract(const Duration(days: 1)))),
                  const SizedBox(width: 6),
                  _ArrowBtn(icon: Icons.chevron_right_rounded, onTap: () => _go(_day.add(const Duration(days: 1)))),
                  const SizedBox(width: 10),
                  _Ring(progress: tasks.isEmpty ? 0 : ticked / tasks.length, label: '${ticked.round()}'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            row(
              r++,
              const Row(
                children: [
                  Expanded(
                    child: _Stat(
                      icon: Icons.mail_outline_rounded,
                      ink: Color(0xFF5B7BEA),
                      bg: Color(0xFFEAF0FF),
                      value: '3 new',
                      label: 'Inbox',
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _Stat(
                      icon: Icons.umbrella_outlined,
                      ink: Color(0xFF2E9BC9),
                      bg: Color(0xFFE4F5FC),
                      value: 'Rain later',
                      label: 'Weather',
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _Stat(icon: Icons.bolt_rounded, ink: Color(0xFFE08A1E), bg: Color(0xFFFFF1DD), value: '2h free', label: 'Focus'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            WhiteCard(
              radius: 22,
              padding: const EdgeInsets.fromLTRB(16, 13, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isToday ? 'Up next' : 'Schedule',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF3A3D44)),
                  ),
                  const SizedBox(height: 6),
                  for (final a in _agenda(_day, DateTime.now())) row(r++, _AgendaRow(item: a)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            WhiteCard(
              radius: 22,
              padding: const EdgeInsets.fromLTRB(13, 14, 13, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Text(
                          _months[_day.month - 1],
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF3A3D44)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(color: const Color(0xFFF0F0F2), borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            'W$week',
                            style: const TextStyle(fontSize: 12, fontFamily: 'Menlo', color: Color(0xFF8A8E97)),
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.cloud_outlined, size: 15, color: Color(0xFF8A8E97)),
                        const SizedBox(width: 4),
                        const Text('18°C', style: TextStyle(fontSize: 13, color: Color(0xFF8A8E97))),
                      ],
                    ),
                  ),
                  if (events.isEmpty)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(4, 12, 4, 2),
                      child: Text('Nothing new yet — ask me to do something.', style: TextStyle(fontSize: 13, color: C.mute)),
                    ),
                  for (final e in events)
                    row(
                      r++,
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 7),
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                        decoration: BoxDecoration(color: e.tint, borderRadius: BorderRadius.circular(13)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.title,
                              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, color: C.ink2),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              e.when,
                              style: TextStyle(fontSize: 11.5, fontFamily: 'Menlo', fontWeight: FontWeight.w500, color: e.ink),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            WhiteCard(
              radius: 22,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              child: Column(
                children: [
                  for (var i = 0; i < tasks.length; i++)
                    row(
                      r++,
                      _TaskRow(task: tasks[i], k: tasks[i].done ? tickAt(tasks.where((t) => t.done).toList().indexOf(tasks[i])) : 0),
                    ),
                  Container(
                    width: 56,
                    height: 4,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(color: const Color(0x38282C3C), borderRadius: BorderRadius.circular(2)),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Mock agenda placed around the current time so it always reads as "today".
  static List<_Agenda> _agenda(DateTime day, DateTime now) {
    if (!_same(day, now)) {
      DateTime t(int h, int m) => DateTime(day.year, day.month, day.day, h, m);
      final past = day.isBefore(now);
      return switch (day.weekday) {
        6 || 7 => [
          _Agenda(t(10, 0), 'Farmers market', 'With Sam', const Color(0xFF2FBF6A), past: past),
          _Agenda(t(19, 30), 'Movie night', 'Cinema · 2 tickets', const Color(0xFFF2559A), past: past),
        ],
        _ => [
          _Agenda(t(10, 0), 'Standup', '15 min · Team', const Color(0xFF6F8EF8), past: past),
          _Agenda(t(13, 0), 'Lunch with Priya', 'Cafe Lota', const Color(0xFFE08A1E), past: past),
          _Agenda(t(16, 30), 'Design review', 'Q4 deck · Room 4', const Color(0xFF8B6CF6), past: past),
        ],
      };
    }
    DateTime at(int mins) {
      final t = now.add(Duration(minutes: mins));
      return DateTime(t.year, t.month, t.day, t.hour, (t.minute ~/ 15) * 15);
    }

    return [
      _Agenda(at(-75), 'Call with Priya', 'Q4 deck notes', const Color(0xFFB9BCC4), past: true),
      _Agenda(at(40), 'Gym', '45 min · Downtown', const Color(0xFF2FBF6A), badge: 'in ${at(40).difference(now).inMinutes}m'),
      _Agenda(at(130), 'Dinner with Sam', 'Table for 2 · Osteria', const Color(0xFFF2559A)),
    ];
  }

  static int _isoWeek(DateTime d) {
    final thursday = d.add(Duration(days: 4 - (d.weekday == 7 ? 7 : d.weekday)));
    final jan1 = DateTime(thursday.year, 1, 1);
    return 1 + thursday.difference(jan1).inDays ~/ 7;
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, required this.k});
  final TaskItem task;
  final double k; // 0 → 1 tick animation

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 38,
    child: Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFCFD1D6), width: 1.4),
                ),
              ),
              Transform.scale(
                scale: Curves.easeOutBack.transform(k),
                child: Container(
                  decoration: BoxDecoration(color: const Color(0xFF6F6CF6), borderRadius: BorderRadius.circular(6)),
                ),
              ),
              CustomPaint(size: const Size(12, 12), painter: _Check(k)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: CustomPaint(
              foregroundPainter: _Strike(task.done ? k : 0),
              child: Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14.5, color: Color.lerp(C.ink2, const Color(0xFF9A9DA5), k)),
              ),
            ),
          ),
        ),
        if (task.tag != null)
          Text(
            task.tag!,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Color(0xFFE0505A)),
          ),
      ],
    ),
  );
}

class _Check extends CustomPainter {
  _Check(this.k);
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    if (k <= .05) return;
    final path = Path()
      ..moveTo(size.width * .08, size.height * .52)
      ..lineTo(size.width * .4, size.height * .82)
      ..lineTo(size.width * .94, size.height * .18);
    final m = path.computeMetrics().first;
    canvas.drawPath(
      m.extractPath(0, m.length * ((k - .05) / .95).clamp(0, 1)),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Check o) => o.k != k;
}

class _Strike extends CustomPainter {
  _Strike(this.k);
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    if (k <= 0) return;
    final tp = size.height * .55;
    canvas.drawLine(
      Offset(0, tp),
      Offset(size.width * k, tp),
      Paint()
        ..color = const Color(0xFF9A9DA5)
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_Strike o) => o.k != k;
}

class _Ring extends StatelessWidget {
  const _Ring({required this.progress, required this.label});
  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 34,
    height: 34,
    child: CustomPaint(
      painter: _RingPainter(progress),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF55585F)),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.p);
  final double p;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, paint..color = const Color(0xFFECEDEF));
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * p, false, paint..color = const Color(0xFF2FBF6A));
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.p != p;
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.ink, required this.bg, required this.value, required this.label});
  final IconData icon;
  final Color ink, bg;
  final String value, label;

  @override
  Widget build(BuildContext context) => WhiteCard(
    radius: 18,
    padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 15, color: ink),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, letterSpacing: -.2, color: C.ink2),
        ),
        Text(label, style: const TextStyle(fontSize: 11.5, color: C.mute)),
      ],
    ),
  );
}

class _Agenda {
  const _Agenda(this.at, this.title, this.sub, this.color, {this.past = false, this.badge});
  final DateTime at;
  final String title, sub;
  final String? badge;
  final Color color;
  final bool past;
}

class _AgendaRow extends StatelessWidget {
  const _AgendaRow({required this.item});
  final _Agenda item;

  static String _time(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:${t.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final a = item;
    final ink = a.past ? const Color(0xFFA3A6AD) : C.ink2;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _time(a.at),
                  style: TextStyle(fontSize: 13, fontFamily: 'Menlo', fontWeight: FontWeight.w500, color: ink),
                ),
                Text(
                  a.at.hour < 12 ? 'AM' : 'PM',
                  style: const TextStyle(fontSize: 10, fontFamily: 'Menlo', color: C.mute),
                ),
              ],
            ),
          ),
          Container(
            width: 3,
            height: 32,
            decoration: BoxDecoration(color: a.color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: ink,
                    decoration: a.past ? TextDecoration.lineThrough : null,
                    decorationColor: ink,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  a.sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: C.mute),
                ),
              ],
            ),
          ),
          if (a.badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFFE3F6EA), borderRadius: BorderRadius.circular(8)),
              child: Text(
                a.badge!,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF2F9E64)),
              ),
            ),
        ],
      ),
    );
  }
}

class _ArrowBtn extends StatelessWidget {
  const _ArrowBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 30,
      height: 30,
      decoration: const BoxDecoration(color: Color(0xFFF0F0F3), shape: BoxShape.circle),
      child: Icon(icon, size: 20, color: C.ink2),
    ),
  );
}
