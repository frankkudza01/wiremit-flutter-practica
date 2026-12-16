import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/money.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.balance,
    this.hidden = false,
    this.onToggleHidden,
  });

  final Money balance;
  final bool hidden;
  final VoidCallback? onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final text = Theme.of(context).textTheme;
    final formatted = formatMoney(balance.amount, balance.currency);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.screenPadding),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Available balance', style: text.bodyMedium),
              ),
              if (onToggleHidden != null)
                IconButton(
                  tooltip: hidden ? 'Show balance' : 'Hide balance',
                  onPressed: onToggleHidden,
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppTokens.space4),
          Semantics(
            label: hidden
                ? 'Available balance hidden'
                : 'Available balance $formatted',
            child: ExcludeSemantics(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AmountText(
                  text: hidden ? '${balance.currency} ••••••' : formatted,
                  style: text.displayLarge,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text('Updated just now', style: text.bodySmall),
        ],
      ),
    );
  }
}
