import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';

class ActionBanner extends StatelessWidget {
  const ActionBanner({
    super.key,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onTap,
    this.tone = BannerTone.info,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onTap;
  final BannerTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final accent = switch (tone) {
      BannerTone.info => colors.primary,
      BannerTone.warning => colors.warning,
      BannerTone.success => colors.success,
    };
    return Semantics(
      button: true,
      label: '$title. $body. $actionLabel',
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius12),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radius12),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.space16),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: AppTokens.touchTarget,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: AppTokens.space4),
                        Text(body,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  Text(
                    actionLabel,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: accent),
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

enum BannerTone { info, warning, success }
