import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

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
    final accent = switch (tone) {
      BannerTone.info => WmTokens.primary,
      BannerTone.warning => WmTokens.warning,
      BannerTone.success => WmTokens.success,
    };
    return Material(
      color: WmTokens.surface,
      borderRadius: BorderRadius.circular(WmTokens.radius12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(WmTokens.radius12),
        child: Padding(
          padding: const EdgeInsets.all(WmTokens.space16),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(WmTokens.radius8),
                ),
              ),
              const SizedBox(width: WmTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: WmTokens.space4),
                    Text(body, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: WmTokens.space8),
              Text(
                actionLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: accent,
                      fontSize: 14,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum BannerTone { info, warning, success }