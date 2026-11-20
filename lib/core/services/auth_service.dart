import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_tokens.dart';
import '../network/api_constants.dart';

/// Low-level token store — no Dio dependency so it can be used inside
/// the DioClient interceptor without a circular reference.
class TokenStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<void> save(AuthTokens tokens) async {
    await Future.wait([
      _storage.write(key: ApiConstants.kAccessToken, value: tokens.accessToken),
      _storage.write(
          key: ApiConstants.kRefreshToken, value: tokens.refreshToken),
      _storage.write(
          key: ApiConstants.kUserId, value: tokens.userId.toString()),
    ]);
  }

  static Future<String?> accessToken() =>
      _storage.read(key: ApiConstants.kAccessToken);

  static Future<String?> refreshToken() =>
      _storage.read(key: ApiConstants.kRefreshToken);

  static Future<int?> userId() async {
    final v = await _storage.read(key: ApiConstants.kUserId);
    return v != null ? int.tryParse(v) : null;
  }

  static Future<bool> hasTokens() async =>
      (await accessToken()) != null;

  static Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: ApiConstants.kAccessToken),
      _storage.delete(key: ApiConstants.kRefreshToken),
      _storage.delete(key: ApiConstants.kUserId),
    ]);
  }
}
