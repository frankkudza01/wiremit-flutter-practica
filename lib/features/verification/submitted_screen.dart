import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';

class SubmittedScreen extends StatelessWidget {
  const SubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = context.palette;

    return Scaffold(
      appBar: AppBar(title: const Text('Submitted')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTokens.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppTokens.space24),
              Align(
                alignment: Alignment.centerLeft,
                child: Icon(
                  Icons.check_circle_outline,
                  size: 48,
                  color: colors.success,
                  semanticLabel: 'Verification submitted',
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              Text('Verification submitted', style: text.titleLarge),
              const SizedBox(height: AppTokens.space8),
              const Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(status: WmStatus.pending, label: 'In review'),
              ),
              const SizedBox(height: AppTokens.space16),
              Text(
                'We received your ID and liveness check. Temporary capture '
                'files have been deleted from this device. We will update '
                'your dashboard status once the review is complete.',
                style: text.bodyMedium,
              ),
              const SizedBox(height: AppTokens.space32),
              WmPrimaryButton(
                label: 'Back to dashboard',
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
