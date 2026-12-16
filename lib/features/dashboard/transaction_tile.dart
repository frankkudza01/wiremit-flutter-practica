import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/money.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.item});

  final Activity item;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final amountColor = item.isCredit ? colors.success : colors.textPrimary;
    final when = _dayLabel(item.occurredAt.toLocal());
    return Semantics(
      label: '${item.name}, ${formatMoney(item.amount, item.currency)}, '
          '${item.status.name}, $when',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.space12),
          child: Row(
        children: [
          CircleAvatar(
            radius: AppTokens.space16,
            backgroundColor: colors.background,
            child: Icon(
              item.isCredit ? Icons.arrow_downward : Icons.arrow_upward,
              size: 18,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: Theme.of(context).textTheme.titleMedium),
                Text(when, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    formatMoney(item.amount, item.currency),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: amountColor),
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                StatusChip(status: _status(item.status)),
              ],
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }

  WmStatus _status(ActivityStatus status) {
    return switch (status) {
      ActivityStatus.pending => WmStatus.pending,
      ActivityStatus.paid => WmStatus.paid,
      ActivityStatus.active => WmStatus.active,
      ActivityStatus.failed => WmStatus.failed,
      ActivityStatus.cancelled => WmStatus.cancelled,
    };
  }

  String _dayLabel(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}
