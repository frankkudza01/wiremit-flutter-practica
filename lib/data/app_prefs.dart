import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum IdentityStatus { notStarted, inReview, verified }

abstract interface class AppPrefs {
  static const walletProvisioned = 'wallet_provisioned';
  static const documentUploaded = 'kyc_document_uploaded';
  static const livenessPassed = 'kyc_liveness_passed';
  static const documentName = 'kyc_document_name';
  static const identityStatus = 'kyc_identity_status';
  static const balanceHidden = 'dashboard_balance_hidden';

  Future<bool> isWalletProvisioned();
  Future<void> setWalletProvisioned(bool value);

  Future<bool> isDocumentUploaded();
  Future<void> setDocumentUploaded(bool value, {String? fileName});
  Future<String?> documentFileName();

  Future<bool> isLivenessPassed();
  Future<void> setLivenessPassed(bool value);

  Future<IdentityStatus> getIdentityStatus();
  Future<void> setIdentityStatus(IdentityStatus status);

  Future<bool> isBalanceHidden();
  Future<void> setBalanceHidden(bool value);
}

class SecureAppPrefs implements AppPrefs {
  SecureAppPrefs({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<bool> isWalletProvisioned() => _readBool(AppPrefs.walletProvisioned);

  @override
  Future<void> setWalletProvisioned(bool value) =>
      _writeBool(AppPrefs.walletProvisioned, value);

  @override
  Future<bool> isDocumentUploaded() => _readBool(AppPrefs.documentUploaded);

  @override
  Future<void> setDocumentUploaded(bool value, {String? fileName}) async {
    await _writeBool(AppPrefs.documentUploaded, value);
    if (fileName != null) {
      await _storage.write(key: AppPrefs.documentName, value: fileName);
    }
  }

  @override
  Future<String?> documentFileName() =>
      _storage.read(key: AppPrefs.documentName);

  @override
  Future<bool> isLivenessPassed() => _readBool(AppPrefs.livenessPassed);

  @override
  Future<void> setLivenessPassed(bool value) =>
      _writeBool(AppPrefs.livenessPassed, value);

  @override
  Future<IdentityStatus> getIdentityStatus() async {
    final raw = await _storage.read(key: AppPrefs.identityStatus);
    return IdentityStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => IdentityStatus.notStarted,
    );
  }

  @override
  Future<void> setIdentityStatus(IdentityStatus status) =>
      _storage.write(key: AppPrefs.identityStatus, value: status.name);

  @override
  Future<bool> isBalanceHidden() => _readBool(AppPrefs.balanceHidden);

  @override
  Future<void> setBalanceHidden(bool value) =>
      _writeBool(AppPrefs.balanceHidden, value);

  Future<bool> _readBool(String key) async {
    final raw = await _storage.read(key: key);
    return raw == 'true';
  }

  Future<void> _writeBool(String key, bool value) =>
      _storage.write(key: key, value: value ? 'true' : 'false');
}