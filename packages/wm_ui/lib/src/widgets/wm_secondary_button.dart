import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/widgets/wm_button.dart';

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
      child: WmButton(
        label: label,
        onPressed: onPressed,
        kind: WmButtonKind.secondary,
      ),
    );
  }
}
