import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/wallet/virtual_card_preview.dart';
import 'package:wiremit_app/features/wallet/wallet_flow_screen.dart';
import 'package:wiremit_app/providers.dart';

class CardDetailsScreen extends ConsumerStatefulWidget {
  const CardDetailsScreen({
    super.key,
    this.confirmDevice,
    this.revealDuration = const Duration(seconds: 30),
  });

  final Future<bool> Function()? confirmDevice;
  final Duration revealDuration;

  @override
  ConsumerState<CardDetailsScreen> createState() => _CardDetailsScreenState();
}

class _CardDetailsScreenState extends ConsumerState<CardDetailsScreen>
    with WidgetsBindingObserver {
  var _revealed = false;
  var _secondsLeft = 0;
  var _frozen = false;
  var _contactless = true;
  var _online = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _revealed) {
      _hideDetails();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(dashboardProvider);
    final onboarding = ref.watch(onboardingProvider);
    final wallet = ref.watch(walletAdapterProvider);
    final text = Theme.of(context).textTheme;
    final colors = context.palette;

    return Scaffold(
      appBar: AppBar(title: const Text('Your card')),
      body: dash.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final inWallet = onboarding.valueOrNull?.walletProvisioned ?? false;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTokens.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VirtualCardPreview(
                    card: data.card,
                    revealed: _revealed,
                    secondsLeft: _revealed ? _secondsLeft : null,
                  ),
                  const SizedBox(height: AppTokens.space16),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: _frozen
                              ? Icons.lock_open_outlined
                              : Icons.ac_unit_outlined,
                          label: _frozen ? 'Unfreeze' : 'Freeze',
                          onTap: () => setState(() => _frozen = !_frozen),
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                      Expanded(
                        child: _QuickAction(
                          icon: _revealed
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          label: _revealed ? 'Hide details' : 'Show details',
                          onTap: _revealed ? _hideDetails : _revealDetails,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.tune_outlined,
                          label: 'Limits',
                          onTap: _showLimits,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space16),
                  if (!inWallet)
                    WalletButton(
                      brand: wallet.walletLabel.contains('Apple')
                          ? WalletBrand.apple
                          : WalletBrand.google,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const WalletFlowScreen(),
                          ),
                        );
                      },
                    )
                  else
                    CardTile(
                      semanticsLabel: 'Card is in ${wallet.walletLabel}',
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: colors.success,
                          ),
                          const SizedBox(width: AppTokens.space12),
                          Expanded(
                            child: Text(
                              'In ${wallet.walletLabel}',
                              style: text.titleMedium,
                            ),
                          ),
                          StatusChip(
                            status: WmStatus.active,
                            label: 'In ${wallet.walletLabel}',
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppTokens.space24),
                  Text('Card settings', style: text.titleMedium),
                  const SizedBox(height: AppTokens.space12),
                  CardTile(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('Status', style: text.bodyMedium),
                        ),
                        const SizedBox(width: AppTokens.space8),
                        StatusChip(
                          status:
                              _frozen ? WmStatus.cancelled : WmStatus.active,
                          label: _frozen ? 'Frozen' : 'Active',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Contactless payments'),
                    value: _contactless,
                    onChanged: (v) => setState(() => _contactless = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Online payments'),
                    value: _online,
                    onChanged: (v) => setState(() => _online = v),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _revealDetails() async {
    final ok = widget.confirmDevice != null
        ? await widget.confirmDevice!()
        : await _confirmWithBiometrics();
    if (!ok || !mounted) return;
    _hideTimer?.cancel();
    setState(() {
      _revealed = true;
      _secondsLeft = widget.revealDuration.inSeconds;
    });
    _hideTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        _hideDetails();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _hideDetails() {
    _hideTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _revealed = false;
      _secondsLeft = 0;
    });
  }

  Future<bool> _confirmWithBiometrics() async {
    final auth = LocalAuthentication();
    final canCheck =
        await auth.canCheckBiometrics || await auth.isDeviceSupported();
    if (!canCheck) return true;
    return auth.authenticate(
      localizedReason: 'Confirm to view your card details',
      options: const AuthenticationOptions(biometricOnly: false),
    );
  }

  void _showLimits() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.screenPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Card limits', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: AppTokens.space12),
              const ListRow(title: 'Daily contactless', subtitle: 'USD 500.00'),
              const ListRow(title: 'Daily online', subtitle: 'USD 2,000.00'),
              const SizedBox(height: AppTokens.space12),
              WmSecondaryButton(
                label: 'Close',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius12),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radius12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTokens.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space8,
                vertical: AppTokens.space12,
              ),
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: colors.textPrimary),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
