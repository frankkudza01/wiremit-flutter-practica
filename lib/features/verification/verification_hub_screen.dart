import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/data/app_prefs.dart';
import 'package:wiremit_app/features/verification/identity_routes.dart';
import 'package:wiremit_app/providers.dart';

class VerificationHubScreen extends ConsumerWidget {
  const VerificationHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Identity verification')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (s) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTokens.screenPadding),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StepIndicator(
                count: 3,
                index: identityStepIndex(
                  documentUploaded: s.documentUploaded,
                  livenessPassed: s.livenessPassed,
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              Text(
                switch (s.identityStatus) {
                  IdentityStatus.verified => 'You are verified for this session.',
                  IdentityStatus.inReview =>
                    'Your verification is in review. We will update your status soon.',
                  IdentityStatus.notStarted =>
                    'Complete all steps to unlock full wallet features.',
                },
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppTokens.space24),
              _StepTile(
                title: 'Photo ID',
                subtitle: s.documentUploaded
                    ? (s.documentName ?? 'Document on file')
                    : 'Upload passport or national ID',
                done: s.documentUploaded,
                onTap: s.identityStatus == IdentityStatus.notStarted
                    ? () => _open(context, IdentityRoutes.document)
                    : null,
              ),
              const SizedBox(height: AppTokens.space12),
              _StepTile(
                title: 'Liveness',
                subtitle: s.livenessPassed
                    ? 'Check passed'
                    : 'Short guided face scan',
                done: s.livenessPassed,
                enabled: s.documentUploaded,
                onTap: s.identityStatus == IdentityStatus.notStarted
                    ? () => _open(context, IdentityRoutes.liveness)
                    : null,
              ),
              const SizedBox(height: AppTokens.space12),
              _StepTile(
                title: 'Review and submit',
                subtitle: switch (s.identityStatus) {
                  IdentityStatus.verified => 'Verified',
                  IdentityStatus.inReview => 'Submitted for review',
                  IdentityStatus.notStarted => 'Confirm details and consent',
                },
                done: s.identityStatus != IdentityStatus.notStarted,
                enabled: s.documentUploaded && s.livenessPassed,
                onTap: s.identityStatus == IdentityStatus.notStarted
                    ? () => _open(context, IdentityRoutes.review)
                    : null,
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  void _open(BuildContext context, String route) {
    Navigator.of(context).pushNamed(route);
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.title,
    required this.subtitle,
    required this.done,
    this.enabled = true,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final bool done;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final icon = done
        ? Icon(Icons.check_circle, color: colors.success)
        : Icon(Icons.radio_button_unchecked, color: colors.textSecondary);
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radius12),
          ),
          leading: icon,
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(subtitle),
          trailing: done ? null : const Icon(Icons.chevron_right),
          onTap: enabled ? onTap : null,
        ),
      ),
    );
  }
}
