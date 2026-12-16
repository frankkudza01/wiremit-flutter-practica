import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/tokens.dart';

class WmSecondaryButton extends StatelessWidget {
  const WmSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: WmTokens.buttonHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: WmTokens.primary,
          side: const BorderSide(color: WmTokens.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(WmTokens.radius12),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: WmTokens.primary,
              ),
        ),
      ),
    );
  }
}