import 'dart:async';
import 'dart:math';

import 'package:wiremit_app/core/clock.dart';

enum LivenessCheck { straight, blink, left, right, smile }

enum LivenessStatus { idle, holding, passed, failed }

class LivenessView {
  const LivenessView({
    required this.status,
    required this.order,
    required this.index,
    required this.held,
    required this.waited,
    required this.passed,
    required this.hold,
    required this.timeout,
  });

  final LivenessStatus status;
  final List<LivenessCheck> order;
  final int index;
  final Duration held;
  final Duration waited;
  final List<LivenessCheck> passed;
  final Duration hold;
  final Duration timeout;

  static const idle = LivenessView(
    status: LivenessStatus.idle,
    order: [],
    index: 0,
    held: Duration.zero,
    waited: Duration.zero,
    passed: [],
    hold: LivenessSession.defaultHold,
    timeout: LivenessSession.defaultTimeout,
  );

  LivenessCheck? get current {
    if (status != LivenessStatus.holding || index >= order.length) return null;
    return order[index];
  }

  double get progress {
    if (order.isEmpty || status == LivenessStatus.passed) {
      return status == LivenessStatus.passed ? 1 : 0;
    }
    final partial = hold.inMilliseconds == 0
        ? 0.0
        : (held.inMilliseconds / hold.inMilliseconds).clamp(0.0, 1.0);
    return ((passed.length + partial) / order.length).clamp(0.0, 1.0);
  }

  double get stepProgress {
    if (order.isEmpty) return 0;
    if (status == LivenessStatus.passed) return 1;
    return passed.length / order.length;
  }

  String get prompt {
    return switch (status) {
      LivenessStatus.passed => 'Check complete',
      LivenessStatus.failed => 'Liveness failed',
      LivenessStatus.idle => 'Get ready',
      LivenessStatus.holding => promptFor(current),
    };
  }

  LivenessView copy({
    LivenessStatus? status,
    int? index,
    Duration? held,
    Duration? waited,
    List<LivenessCheck>? passed,
  }) {
    return LivenessView(
      status: status ?? this.status,
      order: order,
      index: index ?? this.index,
      held: held ?? this.held,
      waited: waited ?? this.waited,
      passed: passed ?? this.passed,
      hold: hold,
      timeout: timeout,
    );
  }
}

String promptFor(LivenessCheck? check) {
  return switch (check) {
    LivenessCheck.straight => 'Look straight',
    LivenessCheck.blink => 'Blink',
    LivenessCheck.left => 'Turn left',
    LivenessCheck.right => 'Turn right',
    LivenessCheck.smile => 'Smile',
    null => 'Get ready',
  };
}

String chipLabel(LivenessCheck check) {
  return switch (check) {
    LivenessCheck.straight => 'Straight',
    LivenessCheck.blink => 'Blink',
    LivenessCheck.left => 'Left',
    LivenessCheck.right => 'Right',
    LivenessCheck.smile => 'Smile',
  };
}

class LivenessSession {
  LivenessSession({
    Clock? clock,
    Random? random,
    this.hold = defaultHold,
    this.timeout = defaultTimeout,
    this.fail = false,
  })  : _clock = clock ?? const SystemClock(),
        _random = random ?? Random();

  static const defaultHold = Duration(milliseconds: 800);
  static const defaultTimeout = Duration(seconds: 5);

  final Clock _clock;
  final Random _random;
  final Duration hold;
  final Duration timeout;
  final bool fail;

  final _updates = StreamController<LivenessView>.broadcast();
  var _view = LivenessView.idle;
  var _mark = DateTime.fromMillisecondsSinceEpoch(0);

  Stream<LivenessView> get updates => _updates.stream;

  LivenessView get view => _view;

  void start() {
    final order = [...LivenessCheck.values]..shuffle(_random);
    _mark = _clock.now();
    _view = LivenessView(
      status: LivenessStatus.holding,
      order: order,
      index: 0,
      held: Duration.zero,
      waited: Duration.zero,
      passed: const [],
      hold: hold,
      timeout: timeout,
    );
    _emit();
  }

  void sync() {
    if (_view.status != LivenessStatus.holding) return;
    final now = _clock.now();
    final delta = now.difference(_mark);
    if (delta <= Duration.zero) return;
    _mark = now;
    _apply(delta);
    _emit();
  }

  void dispose() {
    _updates.close();
  }

  void _apply(Duration delta) {
    var left = delta;
    while (left > Duration.zero && _view.status == LivenessStatus.holding) {
      final room = _view.timeout - _view.waited;
      if (room <= Duration.zero) {
        _view = _view.copy(status: LivenessStatus.failed, waited: timeout);
        return;
      }
      if (fail) {
        if (left >= room) {
          _view = _view.copy(status: LivenessStatus.failed, waited: timeout);
          return;
        }
        _view = _view.copy(waited: _view.waited + left);
        return;
      }
      final need = hold - _view.held;
      final step = left < need ? left : need;
      if (step >= room && need > room) {
        _view = _view.copy(status: LivenessStatus.failed, waited: timeout);
        return;
      }
      if (step < need) {
        _view =
            _view.copy(held: _view.held + step, waited: _view.waited + step);
        return;
      }
      final passed = [..._view.passed, _view.order[_view.index]];
      left -= step;
      if (passed.length == _view.order.length) {
        _view = _view.copy(
          status: LivenessStatus.passed,
          held: Duration.zero,
          waited: Duration.zero,
          passed: passed,
        );
        return;
      }
      _view = _view.copy(
        index: _view.index + 1,
        held: Duration.zero,
        waited: Duration.zero,
        passed: passed,
      );
    }
  }

  void _emit() {
    if (!_updates.isClosed) _updates.add(_view);
  }
}
