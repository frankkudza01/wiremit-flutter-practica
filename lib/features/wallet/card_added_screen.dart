import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';

class CardAddedScreen extends StatelessWidget {
  const CardAddedScreen({
    super.key,
    required this.walletLabel,
    required this.lastFour,
  });

  final String walletLabel;
  final String lastFour;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = context.palette;

    return Scaffold(
      appBar: AppBar(title: const Text('Card added')),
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
                  semanticLabel: 'Card added to $walletLabel',
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              Text('Card added to $walletLabel', style: text.titleLarge),
              const SizedBox(height: AppTokens.space8),
              Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(
                  status: WmStatus.active,
                  label: 'In $walletLabel',
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              Text(
                'Your Wiremit Visa ending in $lastFour is ready to use. '
                'Hold your phone near any contactless terminal to pay.',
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
