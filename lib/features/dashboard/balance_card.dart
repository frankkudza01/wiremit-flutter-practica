import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/money.dart';
import 'package:wiremit_app/data/models/dashboard_models.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.balance});

  final MoneyBalance balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(WmTokens.space20),
      decoration: BoxDecoration(
        color: WmTokens.surface,
        borderRadius: BorderRadius.circular(WmTokens.radius16),
        boxShadow: const [
          BoxShadow(
            color: WmTokens.shadow,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Available balance', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: WmTokens.space8),
          Text(
            formatMoney(balance.amount, balance.currency),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
        ],
      ),
    );
  }
}