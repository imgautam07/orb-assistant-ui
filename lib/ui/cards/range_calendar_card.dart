import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme.dart';
import 'card_for.dart';

/// Image-4 style range calendar: start dot pops, a pink band sweeps to the
/// end day, end dot pops, then the field fills in and a status line appears.
class RangeCalendarCard extends StatefulWidget {
  const RangeCalendarCard({super.key, required this.from, required this.to, required this.onDone});
  final DateTime from, to;
  final void Function(DateTime from, DateTime to) onDone;

  @override
  State<RangeCalendarCard> createState() => _RangeCalendarCardState();
}

class _RangeCalendarCardState extends State<RangeCalendarCard> with SingleTickerProviderStateMixin, CardIntro {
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

  @override
  void initState() {
    super.initState();
    startIntro(const Duration(milliseconds: 1500), delay: const Duration(milliseconds: 650));
  }

  late DateTime _start = widget.from, _end = widget.to;
  late DateTime _view = DateTime(_start.year, _start.month); // month shown in the grid
  final _titleKey = GlobalKey();

  int get year => _view.year;
  int get month => _view.month;
  int get _lastDay => DateTime(year, month + 1, 0).day;
  bool get _startIn => _start.year == year && _start.month == month;
  bool get _endIn => _end.year == year && _end.month == month;
  bool get _overlaps => !_start.isAfter(DateTime(year, month, _lastDay)) && !_end.isBefore(DateTime(year, month));
  // The part of the range inside the shown month (to < from when there is none).
  int get from => _startIn ? _start.day : 1;
  int get to => !_overlaps ? 0 : (_endIn ? _end.day : _lastDay);
  int get _nights => _end.difference(_start).inDays + 1;

  void _set(DateTime a, DateTime b, {bool keepView = false}) {
    setState(() {
      _start = DateTime(a.year, a.month, a.day);
      _end = b.isBefore(_start) ? _start : DateTime(b.year, b.month, b.day);
      if (!keepView) _view = DateTime(_start.year, _start.month);
    });
    intro.forward(from: 0); // replay the dot → sweep → dot animation for the new range
  }

  void _showMonth(DateTime m) => setState(() => _view = DateTime(m.year, m.month));

  /// Month + year dropdown under the title, styled like the Cupertino calendar popup.
  Future<void> _openMonthPicker() async {
    final box = _titleKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final at = box.localToGlobal(Offset(0, box.size.height + 8));
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: const Color(0x14000000),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, _, _) => Stack(
        children: [
          Positioned(
            left: at.dx - 6,
            top: at.dy,
            child: _MonthYearPanel(
              selected: _view,
              onPick: (m) {
                _showMonth(m);
                Navigator.of(ctx).pop();
              },
            ),
          ),
        ],
      ),
      transitionBuilder: (ctx, a, _, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: c,
          child: ScaleTransition(scale: Tween(begin: .92, end: 1.0).animate(c), alignment: Alignment.topLeft, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(year, month, 1);
    final lead = first.weekday - 1; // Monday-first grid
    final days = DateTime(year, month + 1, 0).day;
    final n = to - from + 1; // days of the range inside the shown month

    return AnimatedBuilder(
      animation: intro,
      builder: (context, _) {
        final sweep = seg(.1, .62); // band progress
        final ok = seg(.7, 1, Curves.easeOutBack);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WhiteCard(
              radius: 22,
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Tap the month to open the month / year dropdown.
                      GestureDetector(
                        key: _titleKey,
                        behavior: HitTestBehavior.opaque,
                        onTap: _openMonthPicker,
                        child: Row(
                          children: [
                            Text(
                              '${_months[month - 1]} $year',
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -.4),
                            ),
                            const Icon(Icons.expand_more_rounded, size: 18, color: C.mute),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // ‹ › previous / next month
                      _ArrowBtn(icon: Icons.chevron_left_rounded, onTap: () => _showMonth(DateTime(year, month - 1))),
                      const SizedBox(width: 6),
                      _ArrowBtn(icon: Icons.chevron_right_rounded, onTap: () => _showMonth(DateTime(year, month + 1))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final d in const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
                        Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: Color(0xFFA0A3AA)),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (var row = 0; row * 7 < lead + days; row++) _week(row, lead, days, sweep, n),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Opacity(
                        opacity: ok.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, (1 - ok) * 8),
                          child: Row(
                            children: [
                              const Icon(Icons.check_rounded, size: 16, color: C.green),
                              const SizedBox(width: 5),
                              Text(
                                'Out of office on · $_nights days',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: C.green),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      DarkPill(label: 'Done', onTap: () => widget.onDone(_start, _end)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static const _band = Color(0xFFEEF2FE); // subtle blue tint
  static const _dot = C.blue;
  static const _inText = Color(0xFF5374E8);

  /// One week row: a pill band behind the in-range days of this row, then the cells.
  Widget _week(int row, int lead, int days, double sweep, int n) {
    final reach = sweep * (n - 1); // range index the band has reached
    // range indices covered by this row
    int? a, b;
    for (var col = 0; col < 7; col++) {
      final i = row * 7 + col - lead + 1 - from;
      if (i >= 0 && i < n) {
        a ??= col;
        b = col;
      }
    }
    return SizedBox(
      height: 40,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / 7;
          Widget? band;
          if (a != null && (n > 1 || !_startIn || !_endIn)) {
            final ia = row * 7 + a - lead + 1 - from;
            final ib = row * 7 + b! - lead + 1 - from;
            final vis = reach.clamp(ia.toDouble(), ib.toDouble());
            if (reach >= ia || ia == 0) {
              // start/end days: band ends flush with the 32px circle; row breaks: cell edge
              final colF = b - (ib - vis); // fractional column the sweep has reached
              final leftX = ia == 0 && _startIn ? a * w + w / 2 - 16 : a * w + 2;
              final rightX = (vis >= ib && (ib != n - 1 || !_endIn)) ? (b + 1) * w - 2 : colF * w + w / 2 + 16;
              band = Positioned(
                left: leftX,
                width: rightX - leftX,
                top: 4,
                bottom: 4,
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: _band, borderRadius: BorderRadius.all(Radius.circular(16))),
                ),
              );
            }
          }
          return Stack(
            fit: StackFit.expand,
            children: [
              ?band,
              Row(children: [for (var col = 0; col < 7; col++) Expanded(child: _cell(row * 7 + col - lead + 1, days, n, reach))]),
            ],
          );
        },
      ),
    );
  }

  Widget _cell(int day, int days, int n, double reach) {
    if (day < 1 || day > days) {
      // neighbouring month days, greyed
      final d = day < 1 ? DateTime(year, month, day).day : day - days;
      return Center(
        child: Text('$d', style: const TextStyle(fontSize: 14.5, color: Color(0xFFC6C8CE))),
      );
    }
    final i = day - from;
    final inRange = i >= 0 && i < n && reach >= i - .5;
    final isStart = i == 0 && _startIn, isEnd = i == n - 1 && _endIn;
    final dot = isStart ? seg(.0, .18, Curves.elasticOut) : (isEnd ? seg(.6, .8, Curves.elasticOut) : 0.0);
    final date = DateTime(year, month, day);
    // Tap a day: before the start moves the start, anything else becomes the end.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => date.isBefore(_start) ? _set(date, _end, keepView: true) : _set(_start, date, keepView: true),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (dot > 0)
            Transform.scale(
              scale: dot,
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(color: _dot, shape: BoxShape.circle),
              ),
            ),
          Text(
            '$day',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: dot > .5 ? FontWeight.w600 : (inRange ? FontWeight.w500 : FontWeight.w400),
              color: dot > .5 ? Colors.white : (inRange ? _inText : C.ink2),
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

class _MonthYearPanel extends StatefulWidget {
  const _MonthYearPanel({required this.selected, required this.onPick});
  final DateTime selected;
  final ValueChanged<DateTime> onPick;

  @override
  State<_MonthYearPanel> createState() => _MonthYearPanelState();
}

class _MonthYearPanelState extends State<_MonthYearPanel> {
  static const _short = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  late int _year = widget.selected.year;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Container(
      width: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 40, offset: Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            color: const Color(0xEBF4F4F6),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // year stepper
                  Row(
                    children: [
                      Text(
                        '$_year',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -.4, color: C.ink),
                      ),
                      const Spacer(),
                      _YearArrow(icon: Icons.chevron_left_rounded, onTap: () => setState(() => _year--)),
                      const SizedBox(width: 18),
                      _YearArrow(icon: Icons.chevron_right_rounded, onTap: () => setState(() => _year++)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // 4 × 3 month grid
                  for (var r = 0; r < 3; r++)
                    Row(
                      children: [
                        for (var c = 0; c < 4; c++)
                          Expanded(
                            child: _MonthChip(
                              label: _short[r * 4 + c],
                              selected: widget.selected.year == _year && widget.selected.month == r * 4 + c + 1,
                              current: now.year == _year && now.month == r * 4 + c + 1,
                              onTap: () => widget.onPick(DateTime(_year, r * 4 + c + 1)),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _YearArrow extends StatelessWidget {
  const _YearArrow({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Icon(icon, size: 26, color: C.blue),
    ),
  );
}

class _MonthChip extends StatelessWidget {
  const _MonthChip({required this.label, required this.selected, required this.current, required this.onTap});
  final String label;
  final bool selected, current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 40,
      margin: const EdgeInsets.all(3),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: selected ? C.blue : Colors.transparent, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? Colors.white : (current ? C.blue : C.ink),
        ),
      ),
    ),
  );
}
