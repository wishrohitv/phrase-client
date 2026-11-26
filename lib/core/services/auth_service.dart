import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_tokens.dart';
import '../network/api_constants.dart';
import 'token_storage_fallback_io.dart'
    if (dart.library.js_interop) 'token_storage_fallback_web.dart';

/// Low-level token store — no Dio dependency so it can be used inside
/// the DioClient interceptor without a circular reference.
class TokenStorage {
  // v11 uses AES-GCM + RSA-OAEP key wrapping by default — the old
  // `encryptedSharedPreferences` flag was removed and is no longer needed.
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  /// `flutter_secure_storage` needs WebCrypto, which browsers only expose in
  /// secure contexts (HTTPS / localhost). On a plain-HTTP web origin we use a
  /// localStorage fallback instead of letting the plugin throw UnsupportedError.
  static bool get _useSecureStorage => !kIsWeb || canUseSecureStorage;

  static Future<String?> _read(String key) =>
      _useSecureStorage ? _storage.read(key: key) : insecureRead(key);

  static Future<void> _write(String key, String value) => _useSecureStorage
      ? _storage.write(key: key, value: value)
      : insecureWrite(key, value);

  static Future<void> _delete(String key) =>
      _useSecureStorage ? _storage.delete(key: key) : insecureDelete(key);

  static Future<void> save(AuthTokens tokens) async {
    await Future.wait([
      _write(ApiConstants.kAccessToken, tokens.accessToken),
      _write(ApiConstants.kRefreshToken, tokens.refreshToken),
      _write(ApiConstants.kUserId, tokens.userId.toString()),
    ]);
  }

  static Future<String?> accessToken() =>
      _read(ApiConstants.kAccessToken);

  static Future<String?> refreshToken() =>
      _read(ApiConstants.kRefreshToken);

  static Future<int?> userId() async {
    final v = await _read(ApiConstants.kUserId);
    return v != null ? int.tryParse(v) : null;
  }

  static Future<bool> hasTokens() async =>
      (await accessToken()) != null;

  static Future<void> clear() async {
    await Future.wait([
      _delete(ApiConstants.kAccessToken),
      _delete(ApiConstants.kRefreshToken),
      _delete(ApiConstants.kUserId),
    ]);
  }
}
