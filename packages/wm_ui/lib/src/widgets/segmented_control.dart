import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/wm_colors.dart';

class SegmentedControl extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.index,
    required this.onChanged,
  });

  final List<String> segments;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = WmColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(colors.radiusPill),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < segments.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                label: segments[i],
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: colors.touchTarget),
                  child: TextButton(
                    onPressed: () => onChanged(i),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      foregroundColor: i == index
                          ? colors.onPrimary
                          : colors.textPrimary,
                      backgroundColor: i == index
                          ? colors.primary
                          : Colors.transparent,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      segments[i],
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
