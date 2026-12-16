import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.child,
  });

  final double value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return CustomPaint(
      painter: _RingPainter(
        value: value,
        color: colors.primary,
        track: colors.border,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.color,
    required this.track,
  });

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - AppTokens.space4;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppTokens.space4
      ..color = track;
    canvas.drawCircle(center, radius, stroke);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppTokens.space4
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * value.clamp(0, 1),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.color != color ||
        oldDelegate.track != track;
  }
}
