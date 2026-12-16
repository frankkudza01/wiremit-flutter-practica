import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/theme_mode.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/data/app_prefs.dart';
import 'package:wiremit_app/features/dashboard/action_banner.dart';
import 'package:wiremit_app/features/dashboard/balance_card.dart';
import 'package:wiremit_app/features/dashboard/dashboard_skeleton.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/dashboard/transaction_tile.dart';
import 'package:wiremit_app/features/debug/component_gallery_screen.dart';
import 'package:wiremit_app/features/verification/verification_hub_screen.dart';
import 'package:wiremit_app/features/wallet/card_details_screen.dart';
import 'package:wiremit_app/providers.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(dashboardProvider);
    final onboarding = ref.watch(onboardingProvider);
    final walletLabel = ref.watch(walletAdapterProvider).walletLabel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wiremit'),
        actions: const [_ThemeMenu()],
      ),
      body: dash.when(
        loading: () => const DashboardSkeleton(),
        error: (e, _) => _DashboardError(
          message: '$e',
          onRetry: () => ref.invalidate(dashboardProvider),
        ),
        data: (data) {
          return onboarding.when(
            loading: () => const DashboardSkeleton(),
            error: (e, _) => _DashboardError(
              message: '$e',
              onRetry: () => ref.invalidate(onboardingProvider),
            ),
            data: (state) => RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(dashboardProvider);
                await ref.read(onboardingProvider.notifier).refresh();
              },
              child: _DashboardBody(
                data: data,
                onboarding: state,
                walletLabel: walletLabel,
                onToggleBalance: () =>
                    ref.read(onboardingProvider.notifier).toggleBalanceHidden(),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) {
          if (index == 1) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CardDetailsScreen(),
              ),
            );
            return;
          }
          if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const VerificationHubScreen(),
              ),
            );
            return;
          }
          setState(() => _tab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.credit_card_outlined),
            label: 'Cards',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Could not load dashboard',
              style: text.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              message,
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.space24),
            WmPrimaryButton(label: 'Try again', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

class _ThemeMenu extends ConsumerWidget {
  const _ThemeMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    return PopupMenuButton<ThemeMode>(
      tooltip: 'Theme',
      initialValue: mode,
      onSelected: (next) => ref.read(themeModeProvider.notifier).setMode(next),
      itemBuilder: (context) => const [
        PopupMenuItem(value: ThemeMode.system, child: Text('System')),
        PopupMenuItem(value: ThemeMode.light, child: Text('Light')),
        PopupMenuItem(value: ThemeMode.dark, child: Text('Dark')),
      ],
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.data,
    required this.onboarding,
    required this.walletLabel,
    required this.onToggleBalance,
  });

  final Dashboard data;
  final OnboardingState onboarding;
  final String walletLabel;
  final VoidCallback onToggleBalance;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = context.palette;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppTokens.screenPadding),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text('Hi, ${data.customer.greetingName}', style: text.titleLarge),
              const SizedBox(height: AppTokens.space16),
              BalanceCard(
                balance: data.balance,
                hidden: onboarding.balanceHidden,
                onToggleHidden: onToggleBalance,
              ),
              const SizedBox(height: AppTokens.space16),
              switch (onboarding.identityStatus) {
                IdentityStatus.notStarted => ActionBanner(
                    title: 'Verify your identity',
                    body: 'Not started · Upload an ID and complete liveness.',
                    actionLabel: 'Start',
                    tone: BannerTone.warning,
                    onTap: () => _openVerification(context),
                  ),
                IdentityStatus.inReview => ActionBanner(
                    title: 'Identity in review',
                    body: 'In review · We are checking your details.',
                    actionLabel: 'View',
                    tone: BannerTone.info,
                    onTap: () => _openVerification(context),
                  ),
                IdentityStatus.verified => ActionBanner(
                    title: 'Identity verified',
                    body: 'Verified · You can send and receive without limits.',
                    actionLabel: 'View',
                    tone: BannerTone.success,
                    onTap: () => _openVerification(context),
                  ),
              },
              const SizedBox(height: AppTokens.space24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Your card', style: text.titleMedium),
                  TextButton(
                    onPressed: () => _openCardDetails(context),
                    child: const Text('Manage'),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              CardTile(
                semanticsLabel: onboarding.walletProvisioned
                    ? '${data.card.brand} ending in ${data.card.lastFour}, In $walletLabel'
                    : '${data.card.brand} ending in ${data.card.lastFour}, Not in wallet',
                onTap: () => _openCardDetails(context),
                child: Row(
                  children: [
                    Icon(Icons.credit_card_outlined, color: colors.primary),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data.card.brand, style: text.titleMedium),
                          Text('···· ${data.card.lastFour}',
                              style: text.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppTokens.space8),
                    StatusChip(
                      status: onboarding.walletProvisioned
                          ? WmStatus.active
                          : WmStatus.cancelled,
                      label: onboarding.walletProvisioned
                          ? 'In $walletLabel'
                          : 'Not in wallet',
                    ),
                  ],
                ),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: AppTokens.space12),
                ListRow(
                  title: 'Component gallery',
                  subtitle: 'Debug only',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ComponentGalleryScreen(),
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: AppTokens.space24),
              Text('Recent activity', style: text.titleMedium),
            ]),
          ),
        ),
        if (data.activity.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.screenPadding,
              vertical: AppTokens.space24,
            ),
            sliver: SliverToBoxAdapter(
              child: Text(
                'No recent activity yet.',
                style: text.bodyMedium,
              ),
            ),
          )
        else
          SliverPadding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppTokens.screenPadding),
            sliver: SliverList.builder(
              itemCount: data.activity.length,
              itemBuilder: (context, index) {
                return TransactionTile(item: data.activity[index]);
              },
            ),
          ),
      ],
    );
  }

  void _openCardDetails(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CardDetailsScreen()),
    );
  }

  void _openVerification(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const VerificationHubScreen()),
    );
  }
}
