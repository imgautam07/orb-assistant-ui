import 'package:flutter/material.dart';

import '../orb/orb_controller.dart';
import 'app_state.dart';

/// Mock "AI": routes a command by keywords and plays the matching flow.
/// Replace [run] with a real model call that returns the same card specs.
class Agent {
  Agent(this.s);
  final AppState s;
  int _run = 0;

  static const stepGap = Duration(milliseconds: 600);
  static const demoSpoken = 'Book me a flight to Tokyo next week';

  Future<void> run(String text) async {
    final id = ++_run;
    final q = text.toLowerCase();
    if (_has(q, ['flight', 'fly', 'tokyo', 'trip'])) return _flight(id);
    if (_has(q, ['vacation', 'holiday', 'block', 'time off', 'leave'])) return _vacation(id);
    if (_has(q, ['move', 'reschedule', 'push', 'review', 'meeting'])) return _move(id);
    if (_has(q, ['note', 'remember', 'remind', 'add to my list', 'todo', 'to-do'])) return _note(id, text);
    return _chat(id, text);
  }

  bool _has(String q, List<String> words) => words.any(q.contains);

  /// Shows thinking lines one by one. Returns false if a newer command took over.
  Future<bool> _think(int id, List<String> lines) async {
    s.orb.state = OrbState.thinking;
    for (final l in lines) {
      s.setStep(l);
      await Future.delayed(stepGap);
      if (id != _run) return false;
    }
    s.setStep(null);
    return true;
  }

  // 1 · move a meeting → status card
  Future<void> _move(int id) async {
    if (!await _think(id, ['Checking your calendar', 'Finding a free slot', 'Updating the invite'])) return;
    s.show(CardSpec(CardKind.moveMeeting));
  }

  void finishMove() {
    s.log(
      event: const LoggedEvent('Design review', 'Fri 11 · 15:00 – 15:45', Color(0xFFECEDFE), Color(0xFF6A73E8)),
      task: 'Move design review',
    );
    s.closeCard();
  }

  // 2 · flight → ask for a day → boarding pass
  Future<void> _flight(int id) async {
    if (!await _think(id, ['Searching flights', 'Checking your week'])) return;
    s.show(CardSpec(CardKind.pickDay));
    Future.delayed(const Duration(milliseconds: 900), () {
      if (s.card?.kind == CardKind.pickDay) s.orb.state = OrbState.listening; // waiting for an answer
    });
  }

  Future<void> pickDay(int day) async {
    final id = ++_run;
    s.closeCard();
    if (!await _think(id, ['Holding seat 3A', 'Issuing boarding pass'])) return;
    s.log(
      event: LoggedEvent('Flight BOM → TYO', 'Wed $day · 09:40 · Seat 3A', const Color(0xFFFDE8EC), const Color(0xFFE0505A)),
      task: 'Book Tokyo flight',
    );
    s.show(CardSpec(CardKind.boardingPass, {'day': day}));
  }

  // 3 · vacation → range calendar
  Future<void> _vacation(int id) async {
    if (!await _think(id, ['Finding free days', 'Setting out-of-office'])) return;
    s.show(CardSpec(CardKind.rangeCalendar, {'from': 19, 'to': 24}));
  }

  void finishVacation(DateTime from, DateTime to) {
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String f(DateTime d) => '${m[d.month - 1]} ${d.day}';
    s.log(
      event: LoggedEvent('Vacation · out of office', '${f(from)} – ${f(to)}', const Color(0xFFE3F5FB), const Color(0xFF2895C0)),
      task: 'Block vacation days',
    );
    s.closeCard();
  }

  // anything else → a simple "noted" card
  Future<void> _note(int id, String text) async {
    if (!await _think(id, ['Understanding that', 'Adding it to your list'])) return;
    s.show(CardSpec(CardKind.note, {'text': text}));
  }

  // anything else → chat: show the question, think, then answer out loud
  /// Send a photo or file from the "+" menu into the chat.
  /// Sends the attachments waiting in the input bar, with optional text.
  Future<void> sendPending(String text) {
    final id = ++_run;
    final atts = List<Att>.of(s.pending);
    s.pending.clear();
    s.setAttach(Attach.none);
    return _chat(id, text, atts: atts);
  }

  Future<void> _chat(int id, String text, {List<Att> atts = const []}) async {
    s.closeCard();
    s.addChat(text, user: true, atts: atts);
    s.orb.state = OrbState.thinking;
    s.setStep('Thinking');
    final history = s.chat.where((m) => !m.typing).toList();
    final answer = await s.responder.reply(history, thinkHarder: s.thinkHarder);
    if (id != _run) return;
    s.setStep(null);
    final m = s.addChat(answer, user: false);
    s.orb.state = OrbState.speaking;
    await s.voice.speak(answer, (n) {
      if (id == _run) s.reveal(m, n);
    });
    if (id != _run) return;
    s.reveal(m, answer.length);
    s.orb.state = OrbState.idle;
  }

  void finishNote(String text) {
    s.log(task: text);
    s.closeCard();
  }

  /// Fake speech-to-text: words appear one by one, then it sends.
  /// Swap for a real speech plugin (e.g. speech_to_text) later.
  Future<void> listen() async {
    final id = ++_run;
    s.closeCard();
    s.setListening(true);
    final words = demoSpoken.split(' ');
    await Future.delayed(const Duration(milliseconds: 450));
    for (var i = 0; i < words.length; i++) {
      if (id != _run) return;
      s.setTranscript(words.sublist(0, i + 1).join(' '));
      await Future.delayed(const Duration(milliseconds: 240));
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (id != _run) return;
    final said = s.transcript;
    s.setListening(false);
    await run(said);
  }

  void cancel() {
    _run++;
    s.voice.stop();
    for (final m in s.chat) {
      m.shown = m.text.length;
    }
    s.setListening(false);
    s.setStep(null);
    s.orb.state = OrbState.idle;
  }
}
