import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/money.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/data/models/dashboard_models.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.item});

  final TransactionItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final amountColor = item.isCredit ? colors.success : colors.textPrimary;
    return Padding(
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
                Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                Text(item.subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Text(
            formatMoney(item.amount, item.currency),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: amountColor),
          ),
        ],
      ),
    );
  }
}
