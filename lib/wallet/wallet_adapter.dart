import 'dart:io';

import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';

class WalletProvisionResult {
  const WalletProvisionResult({
    required this.success,
    required this.walletName,
    this.message,
  });

  final bool success;
  final String walletName;
  final String? message;
}

abstract interface class WalletAdapter {
  String get walletLabel;

  Future<WalletProvisionResult> provision(IssuedCard card);
}

class PlatformWalletAdapter implements WalletAdapter {
  @override
  String get walletLabel {
    if (Platform.isIOS) return 'Apple Wallet';
    if (Platform.isAndroid) return 'Google Wallet';
    return 'Device wallet';
  }

  @override
  Future<WalletProvisionResult> provision(IssuedCard card) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return WalletProvisionResult(
      success: true,
      walletName: walletLabel,
      message: 'Card •••• ${card.lastFour} is ready in $walletLabel.',
    );
  }
}
