class IdentityRoutes {
  const IdentityRoutes._();

  static const document = '/identity/document';
  static const liveness = '/identity/liveness';
  static const failed = '/identity/liveness/failed';
  static const review = '/identity/review';
  static const submitted = '/identity/submitted';
}

int identityStepIndex({
  required bool documentUploaded,
  required bool livenessPassed,
}) {
  if (livenessPassed) return 2;
  if (documentUploaded) return 1;
  return 0;
}
