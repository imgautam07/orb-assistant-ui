import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// What the orb is doing. Drives shape, speed and glow in the shader.
enum OrbState { idle, listening, thinking, speaking }

/// Same model as the web OrbEngine: eased state weights, integrated phases,
/// smoothed speech level. Call [tick] every frame; the painter reads the fields.
class OrbController extends ChangeNotifier {
  static const double speed = 1.4;

  OrbState _state = OrbState.idle;
  OrbState get state => _state;
  set state(OrbState s) {
    if (s == _state) return;
    _state = s;
    notifyListeners();
  }

  /// Optional real speech level (0..1). When null and speaking, a synthetic
  /// level is used so the orb still "talks".
  double? speechLevel;

  final List<double> w = [1, 0, 0, 0]; // idle, listening, thinking, speaking
  final List<double> e = [1, 0, 0, 0]; // calm, joy, empathy, curious
  final List<double> ph = [0, 0, 0, 0];
  int emotion = 0;
  double a = 0;
  double t = 0;

  void tick(double dt) {
    dt = dt.clamp(0, 1 / 20);
    t += dt;
    final d = dt * speed;
    final k = 1 - math.exp(-d * 3.2), k2 = 1 - math.exp(-d * 1.6);
    final s = _state.index;
    for (var j = 0; j < 4; j++) {
      w[j] += ((j == s ? 1 : 0) - w[j]) * k;
      e[j] += ((j == emotion ? 1 : 0) - e[j]) * k2;
    }
    final lvl = speechLevel ??
        (_state == OrbState.speaking
            ? .45 + .4 * (math.sin(t * 9.3)).abs() * (math.sin(t * 3.1)).abs()
            : .04);
    a += (lvl * w[3] - a) * (1 - math.exp(-d * 11));
    final sp = _speeds();
    for (var j = 0; j < 4; j++) {
      ph[j] += d * sp[j];
    }
    notifyListeners();
  }

  List<double> _speeds() {
    final l = w[1], th = w[2], spk = w[3];
    final j = e[1], em = e[2], cu = e[3];
    return [
      .75 * (1 + 5 * th) * (1 + 1.3 * spk) * (1 - .35 * l) * (1 + .4 * j - .4 * em + .25 * cu),
      (.8 + 3.6 * th + 2.2 * spk) * (1 + .35 * j - .3 * em),
      2 * math.pi / (5 - 1.2 * j + 2 * em),
      (1 + 6 * th) * (1 + .3 * j - .3 * em),
    ];
  }
}
