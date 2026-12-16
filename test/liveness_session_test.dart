import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/clock.dart';
import 'package:wiremit_app/core/debug/debug_flags.dart';
import 'package:wiremit_app/features/verification/liveness_session.dart';

void main() {
  tearDown(() => DebugFlags.failLiveness = false);

  test('shuffles every check and keeps the order stable for a seed', () {
    final first = _session(seed: 4)..start();
    final second = _session(seed: 4)..start();
    final other = _session(seed: 9)..start();

    expect(first.view.order, second.view.order);
    expect(first.view.order.toSet(), LivenessCheck.values.toSet());
    expect(first.view.order, isNot(other.view.order));
  });

  test('a check passes only after the hold', () {
    final clock = _clock();
    final session = _session(clock: clock)..start();
    final check = session.view.current;

    clock
        .advance(LivenessSession.defaultHold - const Duration(milliseconds: 1));
    session.sync();
    expect(session.view.current, check);
    expect(session.view.passed, isEmpty);

    clock.advance(const Duration(milliseconds: 1));
    session.sync();
    expect(session.view.passed, [check]);
  });

  test('holding through every check completes the session', () async {
    final clock = _clock();
    final session = _session(clock: clock)..start();
    final statuses = <LivenessStatus>[];
    final sub = session.updates.listen((view) => statuses.add(view.status));
    addTearDown(() async {
      await sub.cancel();
      session.dispose();
    });

    clock.advance(LivenessSession.defaultHold * session.view.order.length);
    session.sync();
    await Future<void>.delayed(Duration.zero);

    expect(session.view.status, LivenessStatus.passed);
    expect(session.view.passed, session.view.order);
    expect(statuses, [LivenessStatus.passed]);
  });

  test('the debug switch fails the current check on timeout', () {
    DebugFlags.failLiveness = true;
    final clock = _clock();
    final session = _session(clock: clock, fail: DebugFlags.failLiveness)
      ..start();

    clock.advance(LivenessSession.defaultTimeout - const Duration(seconds: 1));
    session.sync();
    expect(session.view.status, LivenessStatus.holding);
    expect(session.view.passed, isEmpty);

    clock.advance(const Duration(seconds: 1));
    session.sync();
    expect(session.view.status, LivenessStatus.failed);
  });

  test('a check fails if its per-check timeout expires before hold completes',
      () {
    final clock = _clock();
    final session = LivenessSession(
      clock: clock,
      random: Random(2),
      hold: const Duration(seconds: 2),
      timeout: const Duration(milliseconds: 500),
    )..start();
    addTearDown(session.dispose);

    clock.advance(const Duration(milliseconds: 400));
    session.sync();
    expect(session.view.status, LivenessStatus.holding);

    clock.advance(const Duration(milliseconds: 100));
    session.sync();
    expect(session.view.status, LivenessStatus.failed);
  });
}

class _Clock implements Clock {
  _Clock(this.time);

  DateTime time;

  @override
  DateTime now() => time;

  void advance(Duration by) => time = time.add(by);
}

_Clock _clock() => _Clock(DateTime.utc(2026, 12, 16));

LivenessSession _session({
  int seed = 1,
  _Clock? clock,
  bool fail = false,
}) {
  return LivenessSession(
    clock: clock ?? _clock(),
    random: Random(seed),
    fail: fail,
  );
}
