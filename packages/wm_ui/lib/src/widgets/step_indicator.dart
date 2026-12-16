import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/wm_colors.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.count,
    required this.index,
    this.onSelected,
  });

  final int count;
  final int index;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = WmColors.of(context);
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Semantics(
              button: onSelected != null,
              selected: i == index,
              label: 'Step ${i + 1} of $count',
              child: SizedBox(
                height: colors.touchTarget,
                child: InkWell(
                  onTap: onSelected == null ? null : () => onSelected!(i),
                  child: Center(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.symmetric(horizontal: colors.gap),
                      decoration: BoxDecoration(
                        color: i <= index ? colors.primary : colors.border,
                        borderRadius: BorderRadius.circular(colors.radiusPill),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
