import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'app_state.dart';
import 'mock_photos.dart';

/// Writes the assistant's chat replies.
///
/// With a key passed at build time it asks Claude:
///   flutter run --dart-define=ANTHROPIC_API_KEY=sk-ant-...
/// Without one it falls back to canned demo answers, so the app works offline.
/// (A key baked into an app is fine for a demo only; ship a backend proxy instead.)
class Responder {
  static const _key = String.fromEnvironment('ANTHROPIC_API_KEY');
  static const _model = 'claude-opus-5-5';

  static const _system = 'You are Your Guide, a calm personal assistant inside a phone app. '
      'Your reply is read aloud, so answer in one to three short spoken sentences. '
      'No markdown, lists, emoji or headings. Be warm and direct. '
      'The user is Maya. Today she has a design review moved to Friday 3 PM, '
      'a Tokyo flight on Wed Dec 16 (seat 3A), and vacation Dec 19 to 24.';

  bool get live => _key.isNotEmpty;

  Future<String> reply(List<ChatMsg> history, {bool thinkHarder = false}) async {
    if (!live) return _canned(history.last);
    try {
      final messages = [
        for (final m in history) {'role': m.user ? 'user' : 'assistant', 'content': await _content(m)},
      ];
      final res = await http
          .post(
            Uri.parse('https://api.anthropic.com/v1/messages'),
            headers: {
              'content-type': 'application/json',
              'x-api-key': _key,
              'anthropic-version': '2026-10-21',
              'anthropic-beta': 'server-side-fallback-2026-07-01',
            },
            body: jsonEncode({
              'model': _model,
              'max_tokens': 1024,
              'system': _system,
              'output_config': {'effort': thinkHarder ? 'high' : 'low'}, // low = quick chat replies
              'fallbacks': 'default', // re-run on a fallback model if declined
              'messages': messages,
            }),
          )
          .timeout(const Duration(seconds: 40));
      if (res.statusCode != 200) return "Sorry, I couldn't reach my brain just now. (${res.statusCode})";
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (body['stop_reason'] == 'refusal') return "I can't help with that one.";
      final text = (body['content'] as List)
          .where((b) => b['type'] == 'text')
          .map((b) => b['text'] as String)
          .join(' ')
          .trim();
      return text.isEmpty ? 'Hmm, I lost my words there. Try again?' : text;
    } catch (_) {
      return "I'm offline right now. Try again in a moment.";
    }
  }

  /// Text, plus each photo as an image block (demo photos are read from the app bundle).
  Future<Object> _content(ChatMsg m) async {
    if (m.atts.isEmpty) return m.text;
    final blocks = <Object>[];
    final notes = <String>[];
    for (final a in m.atts) {
      if (a.file != null) {
        notes.add('I attached the file ${a.file}.');
        continue;
      }
      final bytes = a.bytes ?? (await rootBundle.load(mockAsset(a.mock!))).buffer.asUint8List();
      blocks.add({
        'type': 'image',
        'source': {'type': 'base64', 'media_type': _mime(bytes), 'data': base64Encode(bytes)},
      });
    }
    blocks.add({'type': 'text', 'text': [...notes, m.text.isNotEmpty ? m.text : 'What do you make of these?'].join(' ')});
    return blocks;
  }

  String _mime(List<int> b) => b.length > 3 && b[0] == 0x89 && b[1] == 0x50 ? 'image/png' : 'image/jpeg';

  String _canned(ChatMsg last) {
    final photos = last.atts.where((a) => a.isPhoto).length;
    final files = last.atts.length - photos;
    if (files > 0) {
      return files == 1
          ? 'Got ${last.atts.firstWhere((a) => !a.isPhoto).file}. I can summarize it, rephrase it or pull out the key dates.'
          : 'Got all $files files. Want a quick summary of each, or one combined brief?';
    }
    if (photos == 1) {
      return "Nice shot. I can see it clearly. Want me to save it to a note, or tell you more about what's in it?";
    }
    if (photos > 1) return 'Got $photos photos. Want me to make an album, or pull out anything useful from them?';
    final t = last.text.toLowerCase();
    bool has(List<String> w) => w.any(t.contains);
    if (has(['email', 'mail', 'inbox'])) {
      return 'You have three new emails. Priya sent the Q4 deck for review, Sam moved standup to ten, '
          'and your Tokyo hotel confirmed check-in. Want me to draft a reply to Priya?';
    }
    if (has(['weather', 'rain', 'cold', 'hot'])) {
      return "It's eighteen degrees and cloudy right now, with light rain after six. Take a jacket tonight.";
    }
    if (has(['what can you do', 'help', 'who are you'])) {
      return "I can move meetings, book trips, block time off and keep your day in order. Just tell me what you need.";
    }
    if (has(['today', 'schedule', 'my day', 'agenda'])) {
      return 'Your afternoon is clear. Tomorrow at three is the design review, and you fly to Tokyo on Wednesday morning.';
    }
    if (has(['joke', 'funny'])) {
      return 'I tried to plan a surprise party for my calendar, but it saw it coming.';
    }
    if (has(['hi', 'hello', 'hey'])) return 'Hey Maya. What can I take off your plate?';
    if (has(['thank'])) return "Anytime. I'm here when you need me.";
    return "Got it. I'll keep that in mind, and I can turn it into a task or a reminder whenever you like.";
  }
}
