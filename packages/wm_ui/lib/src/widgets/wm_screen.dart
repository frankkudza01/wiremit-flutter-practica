import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/tokens.dart';

class WmScreen extends StatelessWidget {
  const WmScreen({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(WmTokens.space16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(padding: padding, child: child),
    );
  }
}
