import 'package:material_ui/material_ui.dart';

class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.text,
    this.masked = false,
    this.style,
  });

  final String text;
  final bool masked;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final shown = masked ? text.replaceAll(RegExp(r'\d'), '•') : text;
    final base = style ?? Theme.of(context).textTheme.displayLarge;
    return Text(
      shown,
      style: base?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }
}
