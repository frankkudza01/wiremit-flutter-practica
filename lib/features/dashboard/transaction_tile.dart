import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';

class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.item});

  static const extent = 88.0;

  final Activity item;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final text = Theme.of(context).textTheme;
    return SizedBox(
      height: extent,
      child: Row(
        children: [
          Icon(
            item.isCredit ? Icons.south_west : Icons.north_east,
            size: AppTokens.space16,
            color: colors.textSecondary,
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                Text(item.whenLabel, style: text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(item.amountLabel, style: text.titleMedium),
              const SizedBox(height: AppTokens.space4),
              StatusChip(status: _chip(item.status)),
            ],
          ),
        ],
      ),
    );
  }
}

WmStatus _chip(ActivityStatus status) {
  return switch (status) {
    ActivityStatus.pending => WmStatus.pending,
    ActivityStatus.paid => WmStatus.paid,
    ActivityStatus.active => WmStatus.active,
    ActivityStatus.failed => WmStatus.failed,
    ActivityStatus.cancelled => WmStatus.cancelled,
  };
}
