import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/data/models/dashboard_models.dart';

class VirtualCardPreview extends StatelessWidget {
  const VirtualCardPreview({super.key, required this.card});

  final VirtualCard card;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.586,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(WmTokens.radius16),
          gradient: const LinearGradient(
            colors: [WmTokens.cardGradientStart, WmTokens.cardGradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(WmTokens.space20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Wiremit',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: WmTokens.textOnDark,
                    ),
              ),
              const Spacer(),
              Text(
                '•••• •••• •••• ${card.lastFour}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: WmTokens.textOnDark,
                      letterSpacing: 1.2,
                    ),
              ),
              const SizedBox(height: WmTokens.space12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    card.holderName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: WmTokens.textOnDark,
                        ),
                  ),
                  Text(
                    card.expiryLabel,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: WmTokens.textOnDark,
                        ),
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