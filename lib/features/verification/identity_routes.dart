class IdentityRoutes {
  const IdentityRoutes._();

  static const document = '/identity/document';
  static const liveness = '/identity/liveness';
  static const failed = '/identity/liveness/failed';
}

int identityStepIndex({
  required bool documentUploaded,
  required bool livenessPassed,
}) {
  if (livenessPassed || documentUploaded) return 1;
  return 0;
}
