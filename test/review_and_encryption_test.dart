import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/security/encrypted_capture_store.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/data/app_prefs.dart';
import 'package:wiremit_app/features/verification/identity_routes.dart';
import 'package:wiremit_app/features/verification/review_screen.dart';
import 'package:wiremit_app/features/verification/submitted_screen.dart';
import 'package:wiremit_app/providers.dart';

import 'fakes/memory_app_prefs.dart';

void main() {
  test('encrypts captures on disk with AES-GCM and deletes on clear', () async {
    final tempDir = await Directory.systemTemp.createTemp('wm_enc_test_');
    addTearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    final vault = MemoryKeyVault();
    final store = EncryptedCaptureStore(vault: vault, directory: tempDir);
    final plaintext = Uint8List.fromList(utf8.encode('passport-image-bytes'));

    final file = (await store.save('document', plaintext))!;
    expect(await file.exists(), isTrue);

    final rawOnDisk = await file.readAsBytes();
    expect(rawOnDisk, isNot(equals(plaintext)));
    expect(utf8.decode(rawOnDisk, allowMalformed: true),
        isNot(contains('passport-image-bytes')));

    final decrypted = await store.read('document');
    expect(decrypted, equals(plaintext));

    await store.clear();
    expect(await file.exists(), isFalse);
    expect(store.hasFiles, isFalse);
  });

  testWidgets('review screen requires consent and deletes files on submit',
      (tester) async {
    final tempDir = Directory.systemTemp.createTempSync('wm_review_submit_');
    addTearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    final prefs = MemoryAppPrefs();
    await prefs.setDocumentUploaded(true, fileName: 'Passport · id.jpg');
    await prefs.setLivenessPassed(true);

    final store = EncryptedCaptureStore(
      vault: MemoryKeyVault(),
      directory: tempDir,
    );
    final file =
        (await store.save('document', Uint8List.fromList([1, 2, 3, 4])))!;
    expect(file.existsSync(), isTrue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPrefsProvider.overrideWithValue(prefs),
          captureStoreProvider.overrideWithValue(store),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const ReviewScreen(),
          routes: {
            IdentityRoutes.submitted: (_) => const SubmittedScreen(),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Passport · id.jpg'), findsOneWidget);
    expect(find.text('Retake'), findsOneWidget);
    expect(find.text('Redo'), findsOneWidget);

    await tester.tap(find.text('Submit verification'));
    await tester.pump();
    expect(find.text('Verification submitted'), findsNothing);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Submit verification'));
    await tester.pumpAndSettle();

    expect(find.text('Verification submitted'), findsOneWidget);
    expect(find.text('In review'), findsOneWidget);
    expect(await prefs.getIdentityStatus(), IdentityStatus.inReview);
    expect(file.existsSync(), isFalse);
  });

  testWidgets('abandoning review deletes encrypted files', (tester) async {
    final tempDir = Directory.systemTemp.createTempSync('wm_review_abandon_');
    addTearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    final prefs = MemoryAppPrefs();
    final store = EncryptedCaptureStore(
      vault: MemoryKeyVault(),
      directory: tempDir,
    );
    final file = (await store.save('document', Uint8List.fromList([9, 8, 7])))!;
    expect(file.existsSync(), isTrue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPrefsProvider.overrideWithValue(prefs),
          captureStoreProvider.overrideWithValue(store),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const ReviewScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final cancel = find.text('Cancel and delete files');
    await tester.ensureVisible(cancel);
    await tester.tap(cancel);
    await tester.pumpAndSettle();

    expect(file.existsSync(), isFalse);
    expect(await prefs.getIdentityStatus(), IdentityStatus.notStarted);
  });
}
