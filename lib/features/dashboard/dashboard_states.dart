import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/dashboard/transaction_tile.dart';

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final fill = context.palette.border;
    return ListView(
      padding: const EdgeInsets.all(AppTokens.screenPadding),
      children: [
        _Bone(fill: fill, width: 160, height: 28),
        const SizedBox(height: AppTokens.space16),
        _Bone(fill: fill, width: double.infinity, height: 112),
        const SizedBox(height: AppTokens.space16),
        _Bone(fill: fill, width: double.infinity, height: 72),
        const SizedBox(height: AppTokens.space16),
        _Bone(fill: fill, width: double.infinity, height: 180),
        const SizedBox(height: AppTokens.space24),
        for (var i = 0; i < 4; i++) ...[
          _Bone(fill: fill, width: double.infinity, height: ActivityRow.extent),
          const SizedBox(height: AppTokens.space8),
        ],
      ],
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({required this.fill, required this.width, required this.height});

  final Color fill;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppTokens.radius8),
        ),
      ),
    );
  }
}

class DashboardBannerBone extends StatelessWidget {
  const DashboardBannerBone({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: context.palette.border,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
      ),
    );
  }
}

class DashboardError extends StatelessWidget {
  const DashboardError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Could not load your dashboard',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Check the connection and try again.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.space16),
            WmButton(label: 'Try again', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

class EmptyActivity extends StatelessWidget {
  const EmptyActivity({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTokens.screenPadding),
      child: Text(
        'No activity yet',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
