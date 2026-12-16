import 'dart:async';

import 'package:flutter/foundation.dart';

class LivenessSession {
  LivenessSession({required this.onTick});

  final VoidCallback onTick;

  static const _steps = [
    'Center your face in the frame',
    'Turn slightly left',
    'Turn slightly right',
    'Hold still',
  ];

  var running = false;
  var passed = false;
  double progress = 0;
  int _step = 0;
  Timer? _timer;

  String get prompt {
    if (passed) return 'Check complete';
    if (!running) return _steps.first;
    return _steps[_step.clamp(0, _steps.length - 1)];
  }

  void start() {
    if (running) return;
    running = true;
    passed = false;
    progress = 0;
    _step = 0;
    var tick = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 400), (t) {
      tick++;
      _step = (tick ~/ 3).clamp(0, _steps.length - 1);
      progress = (tick / 12).clamp(0.0, 1.0);
      if (progress >= 1) {
        passed = true;
        running = false;
        t.cancel();
      }
      onTick();
    });
  }

  void dispose() => _timer?.cancel();
}