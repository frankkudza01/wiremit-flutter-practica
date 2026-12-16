import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/features/verification/document_rules.dart';
import 'package:wiremit_app/features/verification/identity_routes.dart';

void main() {
  test('accepts jpg, png, and pdf up to 5 MB', () {
    expect(documentIssue('passport.jpg', 1200), isNull);
    expect(documentIssue('card.PNG', maxDocumentBytes), isNull);
    expect(documentIssue('scan.pdf', 1), isNull);
    expect(documentIssue('photo.jpeg', 10), isNull);
  });

  test('rejects the wrong type and oversized files', () {
    expect(documentIssue('notes.txt', 10), 'Use a JPG, PNG, or PDF.');
    expect(documentIssue('photo', 10), 'Use a JPG, PNG, or PDF.');
    expect(
      documentIssue('card.jpg', maxDocumentBytes + 1),
      'File must be 5 MB or smaller.',
    );
  });

  test('identity step follows the saved flags', () {
    expect(
      identityStepIndex(documentUploaded: false, livenessPassed: false),
      0,
    );
    expect(
      identityStepIndex(documentUploaded: true, livenessPassed: false),
      1,
    );
    expect(
      identityStepIndex(documentUploaded: true, livenessPassed: true),
      1,
    );
  });
}
