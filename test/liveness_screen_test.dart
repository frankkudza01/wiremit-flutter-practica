import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/clock.dart';
import 'package:wiremit_app/core/debug/debug_flags.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/features/verification/camera_access.dart';
import 'package:wiremit_app/features/verification/document_screen.dart';
import 'package:wiremit_app/features/verification/identity_routes.dart';
import 'package:wiremit_app/features/verification/liveness_failed_screen.dart';
import 'package:wiremit_app/features/verification/liveness_ring.dart';
import 'package:wiremit_app/features/verification/liveness_screen.dart';
import 'package:wiremit_app/features/verification/liveness_session.dart';
import 'package:wiremit_app/features/verification/review_screen.dart';
import 'package:wiremit_app/features/verification/submitted_screen.dart';
import 'package:wiremit_app/features/verification/verification_hub_screen.dart';
import 'package:wiremit_app/providers.dart';

import 'fakes/memory_app_prefs.dart';

void main() {
  tearDown(() => DebugFlags.failLiveness = false);

  testWidgets('liveness screen passes and updates onboarding', (tester) async {
    final prefs = MemoryAppPrefs();
    final clock = _FakeClock();
    final session = LivenessSession(
      clock: clock,
      random: Random(2),
      hold: const Duration(milliseconds: 200),
    );

    await _pumpLiveness(tester, prefs: prefs, session: session);

    for (final check in LivenessCheck.values) {
      expect(find.text(chipLabel(check)), findsOneWidget);
    }

    clock.advance(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Check complete'), findsOneWidget);
    expect(find.text('Continue to review'), findsOneWidget);

    await tester.tap(find.text('Continue to review'));
    await tester.pumpAndSettle();

    expect(await prefs.isLivenessPassed(), isTrue);
    expect(find.text('Review and submit'), findsOneWidget);
  });

  testWidgets('reduce motion keeps progress ring on whole steps',
      (tester) async {
    final clock = _FakeClock();
    final session = LivenessSession(
      clock: clock,
      random: Random(3),
      hold: const Duration(milliseconds: 400),
    );

    await _pumpLiveness(
      tester,
      prefs: MemoryAppPrefs(),
      session: session,
      reduceMotion: true,
    );

    clock.advance(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 150));

    final ring = tester.widget<ProgressRing>(find.byType(ProgressRing));
    expect(ring.value, 0);

    clock.advance(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 150));

    final nextRing = tester.widget<ProgressRing>(find.byType(ProgressRing));
    expect(nextRing.value, closeTo(1 / LivenessCheck.values.length, 0.001));
  });

  testWidgets('failed liveness opens advice screen and retries',
      (tester) async {
    final clock = _FakeClock();
    final session = LivenessSession(
      clock: clock,
      random: Random(5),
      timeout: const Duration(milliseconds: 200),
      fail: true,
    );

    await _pumpLiveness(tester, prefs: MemoryAppPrefs(), session: session);

    clock.advance(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.text('We could not confirm it was you.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    DebugFlags.failLiveness = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Liveness check'), findsOneWidget);
  });

  testWidgets('document upload continues into liveness and verifies hub',
      (tester) async {
    final prefs = MemoryAppPrefs();
    final clock = _FakeClock();
    final session = LivenessSession(
      clock: clock,
      random: Random(7),
      hold: const Duration(milliseconds: 200),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const VerificationHubScreen(),
          routes: {
            IdentityRoutes.document: (_) => DocumentScreen(
                  access: _NoCameraAccess(),
                  cameras: () async => <CameraDescription>[],
                  pickFile: () async => const CapturedDocument(
                    name: 'passport.pdf',
                    bytes: 4096,
                  ),
                ),
            IdentityRoutes.liveness: (_) => LivenessScreen(
                  access: _NoCameraAccess(),
                  cameras: () async => <CameraDescription>[],
                  session: session,
                ),
            IdentityRoutes.failed: (_) => const LivenessFailedScreen(),
            IdentityRoutes.review: (_) => const ReviewScreen(),
            IdentityRoutes.submitted: (_) => const SubmittedScreen(),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Photo ID'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Upload a file'));
    await tester.pumpAndSettle();
    expect(find.text('passport.pdf'), findsOneWidget);

    final continueButton = find.text('Continue');
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(find.text('Liveness check'), findsOneWidget);

    clock.advance(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(find.text('Continue to review'));
    await tester.pumpAndSettle();

    expect(find.text('Review and submit'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Submit verification'));
    await tester.pumpAndSettle();

    expect(find.text('Verification submitted'), findsOneWidget);
    expect(await prefs.isDocumentUploaded(), isTrue);
    expect(await prefs.isLivenessPassed(), isTrue);
  });
}

Future<void> _pumpLiveness(
  WidgetTester tester, {
  required MemoryAppPrefs prefs,
  required LivenessSession session,
  bool reduceMotion = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appPrefsProvider.overrideWithValue(prefs)],
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: LivenessScreen(
            access: _NoCameraAccess(),
            cameras: () async => <CameraDescription>[],
            session: session,
          ),
          routes: {
            IdentityRoutes.failed: (_) => const LivenessFailedScreen(),
            IdentityRoutes.review: (_) => const ReviewScreen(),
            IdentityRoutes.submitted: (_) => const SubmittedScreen(),
          },
        ),
      ),
    ),
  );
  await tester.pump();
}

class _FakeClock implements Clock {
  var _now = DateTime.utc(2026, 12, 16);

  @override
  DateTime now() => _now;

  void advance(Duration by) => _now = _now.add(by);
}

class _NoCameraAccess implements CameraAccess {
  @override
  Future<CameraGrant> current() async => CameraGrant.denied;

  @override
  Future<CameraGrant> request() async => CameraGrant.denied;

  @override
  Future<void> openSettings() async {}
}
