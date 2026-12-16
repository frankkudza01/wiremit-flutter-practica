import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/tokens.dart';

class WmPrimaryButton extends StatelessWidget {
  const WmPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return SizedBox(
      width: double.infinity,
      height: WmTokens.buttonHeight,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: WmTokens.primary,
          disabledBackgroundColor: WmTokens.surfaceMuted,
          foregroundColor: WmTokens.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(WmTokens.radius12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: WmTokens.iconMd,
                height: WmTokens.iconMd,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: WmTokens.onPrimary,
                ),
              )
            : Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
    );
  }
}