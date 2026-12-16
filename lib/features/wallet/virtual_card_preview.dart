import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';

class VirtualCardPreview extends StatelessWidget {
  const VirtualCardPreview({super.key, required this.card});

  final IssuedCard card;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final onCard = Theme.of(context).colorScheme.onPrimary;
    return AspectRatio(
      aspectRatio: 1.586,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.radius12),
          gradient: LinearGradient(
            colors: [colors.primaryPressed, colors.primary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Wiremit',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: onCard),
              ),
              const Spacer(),
              Text(
                '•••• •••• •••• ${card.lastFour}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: onCard,
                      letterSpacing: 1.2,
                    ),
              ),
              const SizedBox(height: AppTokens.space12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    card.holderName,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: onCard),
                  ),
                  Text(
                    card.expiryLabel,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: onCard),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
