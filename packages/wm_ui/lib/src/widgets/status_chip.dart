import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/wm_colors.dart';

enum WmStatus { pending, paid, active, failed, cancelled }

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.label});

  final WmStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = WmColors.of(context);
    final ink = switch (status) {
      WmStatus.pending => colors.warning,
      WmStatus.paid || WmStatus.active => colors.success,
      WmStatus.failed => colors.error,
      WmStatus.cancelled => colors.textSecondary,
    };
    final text = label ?? status.name;
    return Semantics(
      label: text,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: colors.gap * 2,
          vertical: colors.gap,
        ),
        decoration: BoxDecoration(
          color: ink.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(colors.radiusPill),
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ink),
        ),
      ),
    );
  }
}
