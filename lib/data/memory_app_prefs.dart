import 'package:wiremit_app/data/app_prefs.dart';

class MemoryAppPrefs implements AppPrefs {
  final _store = <String, String>{};

  @override
  Future<bool> isWalletProvisioned() async =>
      _store[AppPrefs.walletProvisioned] == 'true';

  @override
  Future<void> setWalletProvisioned(bool value) async {
    _store[AppPrefs.walletProvisioned] = value ? 'true' : 'false';
  }

  @override
  Future<bool> isDocumentUploaded() async =>
      _store[AppPrefs.documentUploaded] == 'true';

  @override
  Future<void> setDocumentUploaded(bool value, {String? fileName}) async {
    _store[AppPrefs.documentUploaded] = value ? 'true' : 'false';
    if (fileName != null) _store[AppPrefs.documentName] = fileName;
  }

  @override
  Future<String?> documentFileName() async => _store[AppPrefs.documentName];

  @override
  Future<bool> isLivenessPassed() async =>
      _store[AppPrefs.livenessPassed] == 'true';

  @override
  Future<void> setLivenessPassed(bool value) async {
    _store[AppPrefs.livenessPassed] = value ? 'true' : 'false';
  }

  @override
  Future<IdentityStatus> getIdentityStatus() async {
    final raw = _store[AppPrefs.identityStatus];
    return IdentityStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => IdentityStatus.notStarted,
    );
  }

  @override
  Future<void> setIdentityStatus(IdentityStatus status) async {
    _store[AppPrefs.identityStatus] = status.name;
  }

  @override
  Future<bool> isBalanceHidden() async =>
      _store[AppPrefs.balanceHidden] == 'true';

  @override
  Future<void> setBalanceHidden(bool value) async {
    _store[AppPrefs.balanceHidden] = value ? 'true' : 'false';
  }
}