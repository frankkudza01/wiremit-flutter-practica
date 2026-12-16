import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final fill = context.palette.border.withValues(alpha: 0.45);
    return Semantics(
      label: 'Loading dashboard',
      child: ExcludeSemantics(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.screenPadding),
          children: [
            _Bone(width: 140, height: 24, color: fill),
            const SizedBox(height: AppTokens.space16),
            _Bone(width: double.infinity, height: 124, color: fill),
            const SizedBox(height: AppTokens.space16),
            _Bone(width: double.infinity, height: 76, color: fill),
            const SizedBox(height: AppTokens.space12),
            _Bone(width: double.infinity, height: 76, color: fill),
            const SizedBox(height: AppTokens.space24),
            _Bone(width: 120, height: 20, color: fill),
            const SizedBox(height: AppTokens.space12),
            for (var i = 0; i < 4; i++) ...[
              _Bone(width: double.infinity, height: 56, color: fill),
              const SizedBox(height: AppTokens.space12),
            ],
          ],
        ),
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppTokens.radius12),
        ),
      ),
    );
  }
}
