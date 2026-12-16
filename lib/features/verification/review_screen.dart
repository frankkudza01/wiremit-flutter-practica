import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/verification/identity_routes.dart';
import 'package:wiremit_app/providers.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  var _consent = false;
  var _submitting = false;
  var _leavingToFlow = false;

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingProvider);
    final text = Theme.of(context).textTheme;
    final colors = context.palette;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_leavingToFlow) {
          ref.read(onboardingProvider.notifier).abandonIdentity();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Review and submit')),
        body: onboarding.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (state) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTokens.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepIndicator(count: 3, index: 2),
                  const SizedBox(height: AppTokens.space16),
                  Text('Check your details', style: text.titleLarge),
                  const SizedBox(height: AppTokens.space16),
                  _ReviewCard(
                    title: 'Photo ID',
                    detail: state.documentName ?? 'Document captured',
                    actionLabel: 'Retake',
                    onAction: _retakeDocument,
                  ),
                  const SizedBox(height: AppTokens.space12),
                  _ReviewCard(
                    title: 'Liveness check',
                    detail: state.livenessPassed
                        ? 'Face scan complete'
                        : 'Not completed',
                    actionLabel: 'Redo',
                    onAction: _redoLiveness,
                  ),
                  const SizedBox(height: AppTokens.space16),
                  Container(
                    padding: const EdgeInsets.all(AppTokens.space12),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppTokens.radius12),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      'Captured files are encrypted with AES-GCM on your '
                      'device and deleted as soon as you submit or leave.',
                      style: text.bodySmall,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space16),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _consent,
                    activeColor: colors.primary,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: _submitting
                        ? null
                        : (v) => setState(() => _consent = v ?? false),
                    title: const Text(
                      'I confirm these details are mine and consent to '
                      'identity verification.',
                    ),
                  ),
                  const SizedBox(height: AppTokens.space24),
                  WmPrimaryButton(
                    label: 'Submit verification',
                    loading: _submitting,
                    onPressed: _consent && !_submitting ? _submit : null,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  WmSecondaryButton(
                    label: 'Cancel and delete files',
                    onPressed: _submitting ? null : _abandon,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _retakeDocument() async {
    _leavingToFlow = true;
    await Navigator.of(context).pushReplacementNamed(IdentityRoutes.document);
  }

  Future<void> _redoLiveness() async {
    _leavingToFlow = true;
    await Navigator.of(context).pushReplacementNamed(IdentityRoutes.liveness);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    _leavingToFlow = true;
    await ref.read(onboardingProvider.notifier).submitIdentity();
    if (!mounted) return;
    await Navigator.of(context).pushReplacementNamed(IdentityRoutes.submitted);
  }

  Future<void> _abandon() async {
    _leavingToFlow = true;
    await ref.read(onboardingProvider.notifier).abandonIdentity();
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.title,
    required this.detail,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String detail;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                const SizedBox(height: AppTokens.space4),
                Text(detail, style: text.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
