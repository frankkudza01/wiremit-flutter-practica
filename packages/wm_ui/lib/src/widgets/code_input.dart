import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/wm_colors.dart';

class CodeInput extends StatefulWidget {
  const CodeInput({
    super.key,
    this.length = 6,
    this.onChanged,
    this.semanticsLabel = 'Verification code',
  });

  final int length;
  final ValueChanged<String>? onChanged;
  final String semanticsLabel;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final next = digits.length > widget.length
        ? digits.substring(0, widget.length)
        : digits;
    if (next != raw) {
      _controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
    setState(() {});
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = WmColors.of(context);
    final text = _controller.text;
    return Semantics(
      label: widget.semanticsLabel,
      textField: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: colors.touchTarget),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                for (var i = 0; i < widget.length; i++)
                  Expanded(
                    child: Container(
                      constraints: BoxConstraints(minHeight: colors.touchTarget),
                      margin: EdgeInsets.symmetric(horizontal: colors.gap),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(colors.radius8),
                        border: Border.all(
                          color: i == text.length
                              ? colors.primary
                              : colors.border,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          i < text.length ? text[i] : '',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            TextField(
              controller: _controller,
              focusNode: _focus,
              keyboardType: TextInputType.number,
              enableSuggestions: false,
              autocorrect: false,
              showCursor: false,
              style: const TextStyle(color: Colors.transparent),
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: _onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
