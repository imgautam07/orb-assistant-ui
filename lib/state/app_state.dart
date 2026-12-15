import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../orb/orb_controller.dart';
import 'agent.dart';
import 'responder.dart';
import 'voice.dart';

/// Which card is on screen. Each card reads what it needs from [data].
enum Attach { none, menu, photos }

enum CardKind { moveMeeting, pickDay, boardingPass, rangeCalendar, note, activity }

class CardSpec {
  CardSpec(this.kind, [this.data = const {}]) : id = _next++;
  static int _next = 0;
  final int id;
  final CardKind kind;
  final Map<String, Object> data;
}

/// One row in the activity sheet's month card.
class LoggedEvent {
  const LoggedEvent(this.title, this.when, this.tint, this.ink);
  final String title, when;
  final Color tint, ink;
}

/// Something attached to a message: a real photo, a demo photo, or a file.
class Att {
  const Att.photo(Uint8List this.bytes) : mock = null, file = null;
  const Att.mock(int this.mock) : bytes = null, file = null;
  const Att.file(String this.file) : bytes = null, mock = null;
  final Uint8List? bytes; // real photo (jpeg/png)
  final int? mock; // index into the demo photo set
  final String? file; // file name
  bool get isPhoto => file == null;
}

/// One chat bubble. [shown] is how many characters are visible (types along with the voice).
class ChatMsg {
  ChatMsg(this.text, {required this.user, this.atts = const []}) : shown = user ? text.length : 0;
  final String text;
  final bool user;
  final List<Att> atts;
  int shown;
  bool get typing => shown < text.length;
}

class TaskItem {
  TaskItem(this.title, {this.done = false, this.tag});
  final String title;
  bool done;
  final String? tag;
}

/// Everything the UI shows. Flows are mocked in [Agent]; swap it for a real backend later.
class AppState extends ChangeNotifier {
  AppState() {
    agent = Agent(this);
  }

  final orb = OrbController();
  late final Agent agent;
  final responder = Responder();
  final voice = Voice();

  final chat = <ChatMsg>[];
  bool chatOpen = false;

  /// What the "+" button has open over the input bar.
  Attach attach = Attach.none;
  bool thinkHarder = false;

  void setAttach(Attach a) {
    attach = a;
    notifyListeners();
  }

  /// Attachments waiting in the input bar until the user hits send.
  final List<Att> pending = [];

  void addPending(Iterable<Att> a) {
    pending.addAll(a);
    notifyListeners();
  }

  void movePending(int from, int to) {
    final a = pending.removeAt(from);
    pending.insert(to, a);
    notifyListeners();
  }

  void removePending(Att a) {
    pending.remove(a);
    notifyListeners();
  }

  void clearPending() {
    pending.clear();
    notifyListeners();
  }

  void toggleThinkHarder() {
    thinkHarder = !thinkHarder;
    notifyListeners();
  }

  String? step; // current "thinking" line
  String transcript = '';
  bool listening = false;
  CardSpec? card;
  bool badge = false;

  final events = <LoggedEvent>[];
  final tasks = <TaskItem>[
    TaskItem('Confirm Tokyo hotel', done: true),
    TaskItem('Reply to 2 emails', tag: 'Today'),
    TaskItem('Review Q4 deck from Priya', tag: 'Today'),
    TaskItem('Pick up dry cleaning', tag: 'Tue'),
    TaskItem('Renew passport', tag: 'Fri'),
  ];

  bool get busy => step != null || listening || card != null;

  void setStep(String? s) {
    step = s;
    notifyListeners();
  }

  void show(CardSpec c) {
    card = c;
    step = null;
    orb.state = OrbState.speaking;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (card?.id == c.id && orb.state == OrbState.speaking) orb.state = OrbState.idle;
    });
  }

  void closeCard() {
    if (card == null) return;
    card = null;
    if (!listening && step == null) orb.state = OrbState.idle;
    notifyListeners();
  }

  void openActivity() {
    badge = false;
    show(CardSpec(CardKind.activity));
  }

  void log({LoggedEvent? event, required String task}) {
    if (event != null) events.add(event);
    tasks.insert(tasks.where((t) => t.done).length, TaskItem(task, done: true));
    badge = true;
    notifyListeners();
  }

  void setListening(bool v, [String text = '']) {
    listening = v;
    transcript = text;
    orb.state = v ? OrbState.listening : orb.state;
    notifyListeners();
  }

  ChatMsg addChat(String text, {required bool user, List<Att> atts = const []}) {
    final m = ChatMsg(text, user: user, atts: atts);
    chat.add(m);
    chatOpen = true;
    notifyListeners();
    return m;
  }

  void reveal(ChatMsg m, int chars) {
    m.shown = chars.clamp(0, m.text.length);
    notifyListeners();
  }

  void closeChat() {
    agent.cancel();
    voice.stop();
    chatOpen = false;
    chat.clear();
    notifyListeners();
  }

  void setTranscript(String text) {
    transcript = text;
    notifyListeners();
  }
}

/// Gives every widget below access to [AppState].
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
