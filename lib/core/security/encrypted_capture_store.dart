import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class KeyVault {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}

class SecureKeyVault implements KeyVault {
  SecureKeyVault({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class MemoryKeyVault implements KeyVault {
  final _data = <String, String>{};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);
}

class EncryptedCaptureStore {
  EncryptedCaptureStore({
    required KeyVault vault,
    Directory? directory,
    AesGcm? cipher,
  })  : _vault = vault,
        _directory = directory,
        _cipher = cipher ?? AesGcm.with256bits();

  static const _keyName = 'wiremit_capture_aes_key';
  static const _nonceLength = 12;
  static const _macLength = 16;

  final KeyVault _vault;
  final Directory? _directory;
  final AesGcm _cipher;
  final _files = <String, File>{};
  final _memory = <String, Uint8List>{};

  bool get hasFiles => _files.isNotEmpty || _memory.isNotEmpty;

  Future<File?> save(String slot, Uint8List plaintext) async {
    final secretKey = await _key();
    final box = await _cipher.encrypt(plaintext, secretKey: secretKey);
    final payload = BytesBuilder(copy: false)
      ..add(box.nonce)
      ..add(box.mac.bytes)
      ..add(box.cipherText);
    final encrypted = payload.takeBytes();

    if (kIsWeb) {
      _memory[slot] = encrypted;
      return null;
    }

    final dir = _dir();
    final safeSlot = slot.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File('${dir.path}/$safeSlot.enc');
    file.writeAsBytesSync(encrypted, flush: true);
    _files[slot] = file;
    return file;
  }

  Future<Uint8List?> read(String slot) async {
    final Uint8List raw;
    if (kIsWeb) {
      final bytes = _memory[slot];
      if (bytes == null) return null;
      raw = bytes;
    } else {
      final file = _files[slot];
      if (file == null || !file.existsSync()) return null;
      raw = file.readAsBytesSync();
    }
    if (raw.length < _nonceLength + _macLength) {
      throw const FormatException('Corrupt encrypted capture.');
    }
    final nonce = raw.sublist(0, _nonceLength);
    final mac = Mac(raw.sublist(_nonceLength, _nonceLength + _macLength));
    final cipherText = raw.sublist(_nonceLength + _macLength);
    final box = SecretBox(cipherText, nonce: nonce, mac: mac);
    final secretKey = await _key();
    final plain = await _cipher.decrypt(box, secretKey: secretKey);
    return Uint8List.fromList(plain);
  }

  Future<void> deleteSlot(String slot) async {
    _memory.remove(slot);
    final file = _files.remove(slot);
    if (file != null && file.existsSync()) {
      file.deleteSync();
    }
  }

  Future<void> clear() async {
    _memory.clear();
    final pending = _files.values.toList();
    _files.clear();
    for (final file in pending) {
      if (file.existsSync()) {
        file.deleteSync();
      }
    }
  }

  Future<SecretKey> _key() async {
    final stored = await _vault.read(_keyName);
    if (stored != null) {
      return SecretKey(base64Decode(stored));
    }
    final fresh = await _cipher.newSecretKey();
    final raw = await fresh.extractBytes();
    await _vault.write(_keyName, base64Encode(raw));
    return fresh;
  }

  Directory _dir() {
    final base = _directory ??
        Directory('${Directory.systemTemp.path}/wiremit_captures');
    if (!base.existsSync()) {
      base.createSync(recursive: true);
    }
    return base;
  }
}
