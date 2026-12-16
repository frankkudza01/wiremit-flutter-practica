import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/wallet/card_added_screen.dart';
import 'package:wiremit_app/providers.dart';

class WalletFlowScreen extends ConsumerStatefulWidget {
  const WalletFlowScreen({
    super.key,
    this.confirmDevice,
    this.openSettings = openAppSettings,
    this.resendSeconds = 45,
  });

  final Future<bool> Function()? confirmDevice;
  final Future<bool> Function() openSettings;
  final int resendSeconds;

  @override
  ConsumerState<WalletFlowScreen> createState() => _WalletFlowScreenState();
}

class _WalletFlowScreenState extends ConsumerState<WalletFlowScreen> {
  static const _maxAttempts = 3;

  var _accepted = false;
  var _busy = false;
  var _code = '';
  var _failedAttempts = 0;
  var _resendLeft = 0;
  String? _error;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(dashboardProvider);
    final wallet = ref.watch(walletAdapterProvider);
    final locked = _failedAttempts >= _maxAttempts;
    final canSubmit = _accepted && _code.length == 6 && !_busy && !locked;
    final text = Theme.of(context).textTheme;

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
                CardTile(
                  child: Row(
                    children: [
                      Icon(
                        Icons.credit_card_outlined,
                        color: context.palette.primary,
                      ),
                      const SizedBox(width: AppTokens.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${data.card.brand} ···· ${data.card.lastFour}',
                              style: text.titleMedium,
                            ),
                            Text(
                              '${data.card.holderName} · Expires ${data.card.expiryLabel}',
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.space24),
                if (locked) ...[
                  Text('Could not verify your card', style: text.titleLarge),
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    'You entered the wrong code three times. Check your '
                    'device wallet settings or try again later.',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: AppTokens.space24),
                  WmPrimaryButton(
                    label: 'Open settings',
                    onPressed: () => widget.openSettings(),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  WmSecondaryButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ] else ...[
                  Text("Confirm it's you", style: text.titleLarge),
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    'We sent a 6-digit code to +263 77 *** 4567.',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: AppTokens.space16),
                  CodeInput(
                    semanticsLabel: 'Wallet confirmation code',
                    onChanged: (value) => setState(() {
                      _code = value;
                      _error = null;
                    }),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  Align(
                    alignment: Alignment.center,
                    child: _resendLeft > 0
                        ? Text(
                            'Resend code in 0:${_resendLeft.toString().padLeft(2, '0')}',
                            style: text.bodySmall,
                          )
                        : TextButton(
                            onPressed: _resendCode,
                            child: const Text('Resend code'),
                          ),
                  ),
                  const SizedBox(height: AppTokens.space12),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _accepted,
                    activeColor: context.palette.primary,
                    onChanged: (v) => setState(() => _accepted = v ?? false),
                    title: const Text(
                      'I agree to the card terms for digital wallets',
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      _error!,
                      style: TextStyle(color: context.palette.error),
                    ),
                  ],
                  const SizedBox(height: AppTokens.space24),
                  WalletButton(
                    brand: wallet.walletLabel.contains('Apple')
                        ? WalletBrand.apple
                        : WalletBrand.google,
                    loading: _busy,
                    onPressed: canSubmit ? () => _provision(data.card) : null,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  WmButton(
                    label: 'Cancel',
                    kind: WmButtonKind.text,
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendLeft = widget.resendSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendLeft <= 1) {
        timer.cancel();
        setState(() => _resendLeft = 0);
      } else {
        setState(() => _resendLeft--);
      }
    });
  }

  void _resendCode() {
    setState(() => _error = null);
    _startResendTimer();
  }

  Future<void> _provision(IssuedCard card) async {
    if (_code == '000000') {
      setState(() {
        _failedAttempts++;
        _error = _failedAttempts >= _maxAttempts
            ? 'Wrong code entered three times.'
            : 'Invalid code. Try again (${_maxAttempts - _failedAttempts} left).';
      });
      return;
    }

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

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CardAddedScreen(
          walletLabel: adapter.walletLabel,
          lastFour: card.lastFour,
        ),
      ),
    );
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
