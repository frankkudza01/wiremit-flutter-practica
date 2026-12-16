import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/widgets/wm_button.dart';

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
    return SizedBox(
      width: double.infinity,
      child: WmButton(label: label, onPressed: onPressed, loading: loading),
    );
  }
}
