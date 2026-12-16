import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/wm_colors.dart';

class CardTile extends StatelessWidget {
  const CardTile({
    super.key,
    required this.child,
    this.onTap,
    this.semanticsLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = WmColors.of(context);
    final radius = BorderRadius.circular(colors.radius12);
    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: colors.touchTarget),
            child: Padding(
              padding: EdgeInsets.all(colors.gap * 4),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
