import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/features/verification/camera_access.dart';
import 'package:wiremit_app/features/verification/document_rules.dart';
import 'package:wiremit_app/features/verification/document_screen.dart';
import 'package:wiremit_app/providers.dart';

import 'fakes/memory_app_prefs.dart';

void main() {
  testWidgets('camera permission is explained before it is requested',
      (tester) async {
    final access = _Access(CameraGrant.denied);
    await _pump(tester, access: access);

    expect(find.textContaining('only to photograph your ID'), findsOneWidget);
    expect(access.requests, 0);

    await tester.tap(find.text('Use camera'));
    await tester.pumpAndSettle();

    expect(access.requests, 1);
    expect(find.textContaining('Camera access was denied'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('permanently denied camera offers settings', (tester) async {
    final access = _Access(CameraGrant.permanent);
    await _pump(tester, access: access);

    await tester.tap(find.text('Use camera'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open settings'));
    await tester.pump();

    expect(access.openedSettings, isTrue);
    expect(find.textContaining('turned off'), findsOneWidget);
  });

  testWidgets('missing camera falls back to the file picker', (tester) async {
    final access = _Access(
      CameraGrant.granted,
      currentGrant: CameraGrant.granted,
    );
    await _pump(
      tester,
      access: access,
      cameras: () async => <CameraDescription>[],
    );

    await tester.tap(find.text('Use camera'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No camera is available'), findsOneWidget);
    expect(find.text('Upload a file'), findsOneWidget);
    expect(access.requests, 0);
  });

  testWidgets('an oversized file is rejected', (tester) async {
    await _pump(
      tester,
      access: _Access(CameraGrant.denied),
      pick: () async => const CapturedDocument(
        name: 'card.jpg',
        bytes: maxDocumentBytes + 1,
      ),
    );

    await tester.tap(find.text('Upload a file'));
    await tester.pumpAndSettle();

    expect(find.text('File must be 5 MB or smaller.'), findsOneWidget);
    expect(find.text('card.jpg'), findsNothing);
  });

  testWidgets('licence copy follows the segmented control', (tester) async {
    await _pump(tester, access: _Access(CameraGrant.denied));

    await tester.tap(find.text('Licence'));
    await tester.pump();

    expect(find.textContaining('front of the licence'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required _Access access,
  Future<CapturedDocument?> Function()? pick,
  Future<List<CameraDescription>> Function()? cameras,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPrefsProvider.overrideWithValue(MemoryAppPrefs()),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: DocumentScreen(
          access: access,
          cameras: cameras ?? () async => <CameraDescription>[],
          pickFile: pick ?? () async => null,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Access implements CameraAccess {
  _Access(this._grant, {this.currentGrant = CameraGrant.denied});

  final CameraGrant _grant;
  final CameraGrant currentGrant;
  var requests = 0;
  var openedSettings = false;

  @override
  Future<CameraGrant> current() async => currentGrant;

  @override
  Future<CameraGrant> request() async {
    requests++;
    return _grant;
  }

  @override
  Future<void> openSettings() async {
    openedSettings = true;
  }
}
