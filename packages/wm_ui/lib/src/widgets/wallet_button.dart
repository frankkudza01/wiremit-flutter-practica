import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/wm_colors.dart';

enum WalletBrand { apple, google }

class WalletButton extends StatelessWidget {
  const WalletButton({
    super.key,
    required this.brand,
    required this.onPressed,
    this.loading = false,
  });

  final WalletBrand brand;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = WmColors.of(context);
    final enabled = onPressed != null && !loading;
    final label = brand == WalletBrand.apple
        ? 'Add to Apple Wallet'
        : 'Add to Google Wallet';
    // Platform artwork is black or white. Theme tokens still set the height.
    final lightOnDark =
        brand == WalletBrand.google ||
        Theme.of(context).brightness == Brightness.light;
    final background = lightOnDark
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
    final foreground = lightOnDark
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF000000);
    final radius = brand == WalletBrand.google
        ? colors.touchTarget / 2
        : colors.radius8;

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: double.infinity,
            minHeight: colors.touchTarget,
          ),
          child: FilledButton.icon(
            onPressed: enabled ? onPressed : null,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              backgroundColor: background,
              foregroundColor: foreground,
              disabledBackgroundColor: colors.border,
              disabledForegroundColor: colors.textSecondary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radius),
              ),
            ),
            icon: loading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      value: MediaQuery.disableAnimationsOf(context)
                          ? 0.75
                          : null,
                      strokeWidth: 2,
                      color: foreground,
                    ),
                  )
                : Icon(Icons.account_balance_wallet, color: foreground),
            label: Text(label, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
