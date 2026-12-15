import 'package:flutter_test/flutter_test.dart';
import 'package:your_guide/state/app_state.dart';
import 'package:your_guide/state/responder.dart';

void main() {
  test('unknown command becomes a task once done', () {
    final s = AppState();
    s.log(task: 'Water the plants');
    expect(s.tasks.any((t) => t.done && t.title == 'Water the plants'), isTrue);
    expect(s.badge, isTrue);
  });

  test('offline replies answer email questions', () async {
    final r = Responder();
    final a = await r.reply([ChatMsg('Catch me up on email', user: true)]);
    expect(a, contains('emails'));
  });
}
