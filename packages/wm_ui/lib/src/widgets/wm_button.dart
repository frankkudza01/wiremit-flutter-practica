import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/wm_colors.dart';

enum WmButtonKind { primary, secondary, text }

class WmButton extends StatelessWidget {
  const WmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = WmButtonKind.primary,
    this.loading = false,
    this.semanticsLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final WmButtonKind kind;
  final bool loading;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = WmColors.of(context);
    final enabled = onPressed != null && !loading;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final child = loading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              value: reduceMotion ? 0.75 : null,
              strokeWidth: 2,
              color: kind == WmButtonKind.primary
                  ? colors.onPrimary
                  : colors.primary,
            ),
          )
        : Text(label);

    final button = switch (kind) {
      WmButtonKind.primary => FilledButton(
        onPressed: enabled ? onPressed : null,
        style: _filled(colors),
        child: child,
      ),
      WmButtonKind.secondary => OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: _outline(colors),
        child: child,
      ),
      WmButtonKind.text => TextButton(
        onPressed: enabled ? onPressed : null,
        style: _text(colors),
        child: child,
      ),
    };

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel ?? label,
      child: ExcludeSemantics(child: button),
    );
  }

  ButtonStyle _filled(WmColors colors) {
    return FilledButton.styleFrom(
      minimumSize: Size.fromHeight(colors.buttonHeight),
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      disabledBackgroundColor: colors.border,
      disabledForegroundColor: colors.textSecondary,
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
      shape: const StadiumBorder(),
    ).copyWith(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.border;
        if (states.contains(WidgetState.pressed)) return colors.primaryPressed;
        return colors.primary;
      }),
    );
  }

  ButtonStyle _outline(WmColors colors) {
    return OutlinedButton.styleFrom(
      minimumSize: Size.fromHeight(colors.buttonHeight),
      foregroundColor: colors.primary,
      disabledForegroundColor: colors.textSecondary,
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
      side: BorderSide(color: colors.primary),
      shape: const StadiumBorder(),
    );
  }

  ButtonStyle _text(WmColors colors) {
    return TextButton.styleFrom(
      minimumSize: Size(colors.touchTarget, colors.touchTarget),
      foregroundColor: colors.primary,
      disabledForegroundColor: colors.textSecondary,
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    );
  }
}
