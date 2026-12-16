import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/money.dart';
import 'package:wiremit_app/data/models/dashboard_models.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.item});

  final TransactionItem item;

  @override
  Widget build(BuildContext context) {
    final amountColor = item.isCredit ? WmTokens.success : WmTokens.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WmTokens.space12),
      child: Row(
        children: [
          CircleAvatar(
            radius: WmTokens.radius12,
            backgroundColor: WmTokens.surfaceMuted,
            child: Icon(
              item.isCredit ? Icons.arrow_downward : Icons.arrow_upward,
              size: WmTokens.iconSm,
              color: WmTokens.textSecondary,
            ),
          ),
          const SizedBox(width: WmTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                Text(item.subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Text(
            formatMoney(item.amount, item.currency),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: amountColor,
                  fontSize: 15,
                ),
          ),
        ],
      ),
    );
  }
}