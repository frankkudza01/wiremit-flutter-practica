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
    return Semantics(
      label: 'Wiremit virtual card ending in ${card.lastFour}, '
          'cardholder ${card.holderName}, expires ${card.expiryLabel}',
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 190),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Wiremit',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: onCard),
              ),
              const SizedBox(height: AppTokens.space24),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '•••• •••• •••• ${card.lastFour}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: onCard,
                        letterSpacing: 1.2,
                      ),
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      card.holderName,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: onCard),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space8),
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
      ),
      ),
    );
  }
}
