import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/wm_colors.dart';

class CameraFrame extends StatelessWidget {
  const CameraFrame({
    super.key,
    this.child,
    this.label = 'Align your face in the frame',
  });

  final Widget? child;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = WmColors.of(context);
    return Semantics(
      label: label,
      child: CustomPaint(
        foregroundPainter: _FramePainter(colors),
        child: child ?? const SizedBox.expand(),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.colors);

  final WmColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * 0.72,
        height: size.height * 0.62,
      ),
      Radius.circular(colors.radius12),
    );
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = colors.background.withValues(alpha: 0.55),
    );
    canvas.drawRRect(hole, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
    canvas.drawRRect(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = colors.surface,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => oldDelegate.colors != colors;
}
