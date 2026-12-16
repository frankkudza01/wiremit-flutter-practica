import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme_mode.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/data/app_prefs.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/debug/component_gallery_screen.dart';
import 'package:wiremit_app/features/dashboard/action_banner.dart';
import 'package:wiremit_app/features/dashboard/balance_card.dart';
import 'package:wiremit_app/features/dashboard/transaction_tile.dart';
import 'package:wiremit_app/features/verification/verification_hub_screen.dart';
import 'package:wiremit_app/features/wallet/wallet_flow_screen.dart';
import 'package:wiremit_app/providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardProvider);
    final onboarding = ref.watch(onboardingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wiremit'),
        actions: const [_ThemeMenu()],
      ),
      body: dash.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load dashboard\n$e')),
        data: (data) {
          return onboarding.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Could not load profile\n$e')),
            data: (state) => _DashboardBody(data: data, onboarding: state),
          );
        },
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
  const _DashboardBody({required this.data, required this.onboarding});

  final Dashboard data;
  final OnboardingState onboarding;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppTokens.screenPadding),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Hi, ${data.customer.greetingName}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTokens.screenPadding),
              BalanceCard(balance: data.balance),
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
              const SizedBox(height: AppTokens.space12),
              if (!onboarding.walletProvisioned)
                ActionBanner(
                  title: 'Add card to wallet',
                  body: 'Pay in stores with your Wiremit virtual card.',
                  actionLabel: 'Add',
                  onTap: () => _openWallet(context),
                ),
              const SizedBox(height: AppTokens.space24),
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
              Text('Recent activity',
                  style: Theme.of(context).textTheme.titleMedium),
            ]),
          ),
        ),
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

  void _openWallet(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const WalletFlowScreen()),
    );
  }

  void _openVerification(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const VerificationHubScreen()),
    );
  }
}
