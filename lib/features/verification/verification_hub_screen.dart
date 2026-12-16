import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/features/verification/document_upload_screen.dart';
import 'package:wiremit_app/features/verification/liveness_screen.dart';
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
        data: (s) => WmScreen(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.identityVerified
                    ? 'You are verified for this session.'
                    : 'Complete both steps to unlock full wallet features.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: WmTokens.space24),
              _StepTile(
                title: 'Photo ID',
                subtitle: s.documentUploaded
                    ? (s.documentName ?? 'Document on file')
                    : 'Upload passport or national ID',
                done: s.documentUploaded,
                onTap: s.documentUploaded
                    ? null
                    : () => _open(context, const DocumentUploadScreen()),
              ),
              const SizedBox(height: WmTokens.space12),
              _StepTile(
                title: 'Liveness',
                subtitle: s.livenessPassed ? 'Check passed' : 'Short guided face scan',
                done: s.livenessPassed,
                enabled: s.documentUploaded,
                onTap: s.livenessPassed
                    ? null
                    : () => _open(context, const LivenessScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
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
    final icon = done
        ? const Icon(Icons.check_circle, color: WmTokens.success)
        : Icon(Icons.radio_button_unchecked, color: WmTokens.textSecondary.withValues(alpha: 0.6));
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: WmTokens.surface,
        borderRadius: BorderRadius.circular(WmTokens.radius12),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(WmTokens.radius12),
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