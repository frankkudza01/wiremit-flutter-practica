import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/wallet/virtual_card_preview.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/providers.dart';

class WalletFlowScreen extends ConsumerStatefulWidget {
  const WalletFlowScreen({super.key, this.confirmDevice});

  final Future<bool> Function()? confirmDevice;

  @override
  ConsumerState<WalletFlowScreen> createState() => _WalletFlowScreenState();
}

class _WalletFlowScreenState extends ConsumerState<WalletFlowScreen> {
  var _accepted = false;
  var _busy = false;
  var _code = '';
  String? _error;

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(dashboardProvider);
    final wallet = ref.watch(walletAdapterProvider);
    final canSubmit = _accepted && _code.length == 6 && !_busy;

    return Scaffold(
      appBar: AppBar(title: Text('Add to ${wallet.walletLabel}')),
      body: dash.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTokens.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VirtualCardPreview(card: data.card),
                const SizedBox(height: AppTokens.space24),
                Text(
                  'Your virtual card will appear in ${wallet.walletLabel}. '
                  'Enter the 6-digit code sent to your phone to confirm.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppTokens.space16),
                CodeInput(
                  semanticsLabel: 'Wallet confirmation code',
                  onChanged: (value) => setState(() {
                    _code = value;
                    _error = null;
                  }),
                ),
                const SizedBox(height: AppTokens.space16),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _accepted,
                  activeColor: context.palette.primary,
                  onChanged: (v) => setState(() => _accepted = v ?? false),
                  title: const Text('I agree to the card terms'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppTokens.space8),
                  Text(_error!, style: TextStyle(color: context.palette.error)),
                ],
                const SizedBox(height: AppTokens.space24),
                WalletButton(
                  brand: wallet.walletLabel.contains('Apple')
                      ? WalletBrand.apple
                      : WalletBrand.google,
                  loading: _busy,
                  onPressed: canSubmit ? () => _provision(data.card) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _provision(IssuedCard card) async {
    setState(() {
      _busy = true;
      _error = null;
    });

    final ok = widget.confirmDevice != null
        ? await widget.confirmDevice!()
        : await _confirmWithBiometrics();
    if (!ok) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Authentication was cancelled.';
        });
      }
      return;
    }

    final adapter = ref.read(walletAdapterProvider);
    final result = await adapter.provision(card);
    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _busy = false;
        _error = result.message ?? 'Could not add card.';
      });
      return;
    }

    await ref.read(onboardingProvider.notifier).markWalletProvisioned();
    if (!mounted) return;

    setState(() => _busy = false);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Card added'),
        content: Text(result.message ?? 'Done.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<bool> _confirmWithBiometrics() async {
    final auth = LocalAuthentication();
    final canCheck =
        await auth.canCheckBiometrics || await auth.isDeviceSupported();
    if (!canCheck) return true;
    return auth.authenticate(
      localizedReason: 'Confirm adding your Wiremit card',
      options: const AuthenticationOptions(biometricOnly: false),
    );
  }
}
