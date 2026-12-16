import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/money.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/dashboard/action_banner.dart';
import 'package:wiremit_app/features/dashboard/balance_card.dart';
import 'package:wiremit_app/features/dashboard/balance_visibility.dart';
import 'package:wiremit_app/features/dashboard/dashboard_states.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/dashboard/transaction_tile.dart';
import 'package:wiremit_app/features/verification/verification_hub_screen.dart';
import 'package:wiremit_app/features/wallet/virtual_card_preview.dart';
import 'package:wiremit_app/features/wallet/wallet_flow_screen.dart';
import 'package:wiremit_app/providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardProvider);
    if (dash.hasError && !dash.hasValue) {
      return DashboardError(
        onRetry: () => ref.invalidate(dashboardProvider),
      );
    }
    final data = dash.valueOrNull;
    if (data == null) return const DashboardSkeleton();
    return _DashboardFeed(data: data);
  }
}

class _DashboardFeed extends ConsumerWidget {
  const _DashboardFeed({required this.data});

  final Dashboard data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(balanceHiddenProvider).value ?? false;
    final onboarding = ref.watch(onboardingProvider).value;
    final wallet = ref.watch(walletAdapterProvider).walletLabel;
    final inWallet = onboarding?.walletProvisioned ?? false;

    return RefreshIndicator(
      onRefresh: () => _refresh(context, ref),
      child: NestedScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: _Header(
                data: data,
                hidden: hidden,
                onToggle: () {
                  ref.read(balanceHiddenProvider.notifier).setHidden(!hidden);
                },
                identityVerified: onboarding?.identityVerified ?? false,
                identityKnown: onboarding != null,
                inWallet: inWallet,
                walletLabel: wallet,
              ),
            ),
          ];
        },
        body: data.activity.isEmpty
            ? const _KeepRefreshable()
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.screenPadding,
                  0,
                  AppTokens.screenPadding,
                  AppTokens.space24,
                ),
                itemExtent: ActivityRow.extent,
                itemCount: data.activity.length,
                itemBuilder: (context, index) =>
                    ActivityRow(item: data.activity[index]),
              ),
      ),
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(dashboardProvider.notifier).refresh();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not refresh')),
      );
    }
  }
}

class _KeepRefreshable extends StatelessWidget {
  const _KeepRefreshable();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [SizedBox(height: AppTokens.space24)],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.data,
    required this.hidden,
    required this.onToggle,
    required this.identityVerified,
    required this.identityKnown,
    required this.inWallet,
    required this.walletLabel,
  });

  final Dashboard data;
  final bool hidden;
  final VoidCallback onToggle;
  final bool identityVerified;
  final bool identityKnown;
  final bool inWallet;
  final String walletLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.screenPadding,
        AppTokens.space16,
        AppTokens.screenPadding,
        AppTokens.space8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hi, ${data.customer.greetingName}', style: text.titleLarge),
          const SizedBox(height: AppTokens.space16),
          BalanceCard(
            label: formatMoney(data.balance.amount, data.balance.currency),
            hidden: hidden,
            onToggle: onToggle,
          ),
          const SizedBox(height: AppTokens.space16),
          if (!identityKnown)
            const DashboardBannerBone()
          else if (!identityVerified)
            ActionBanner(
              title: 'Verify your identity',
              body: 'Upload an ID and complete a quick liveness check.',
              actionLabel: 'Start',
              tone: BannerTone.warning,
              onTap: () => _openVerification(context),
            )
          else
            ActionBanner(
              title: 'Identity verified',
              body: 'You can send and receive without limits.',
              actionLabel: 'View',
              tone: BannerTone.success,
              onTap: () => _openVerification(context),
            ),
          const SizedBox(height: AppTokens.space24),
          Text('Your card', style: text.titleMedium),
          const SizedBox(height: AppTokens.space12),
          VirtualCardPreview(card: data.card),
          const SizedBox(height: AppTokens.space12),
          Text(
            inWallet ? 'Ready in $walletLabel' : 'Not in $walletLabel yet',
            style: text.bodyMedium,
          ),
          if (!inWallet) ...[
            const SizedBox(height: AppTokens.space12),
            ActionBanner(
              title: 'Add card to wallet',
              body: 'Pay in stores with your Wiremit virtual card.',
              actionLabel: 'Add',
              onTap: () => _openWallet(context),
            ),
          ],
          const SizedBox(height: AppTokens.space24),
          Text('Recent activity', style: text.titleMedium),
          if (data.activity.isEmpty) const EmptyActivity(),
        ],
      ),
    );
  }

  void _openWallet(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const WalletFlowScreen()),
    );
  }

  void _openVerification(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const VerificationHubScreen(),
      ),
    );
  }
}
