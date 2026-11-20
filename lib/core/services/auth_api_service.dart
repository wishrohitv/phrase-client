import 'package:dio/dio.dart';

import '../models/auth_tokens.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';
import 'auth_service.dart';

class AuthApiService {
  final Dio _dio = DioClient.instance.dio;

  // ── Register ─────────────────────────────────────────────────────────────
  /// `POST /auth/register` → `{data: {user_id}, message}` (201)
  Future<int> register({
    required String email,
    required String password,
    String? name,
    String nativeLanguage = 'en',
  }) async {
    final res = await _dio.post(
      ApiConstants.register,
      data: {
        'email': email,
        'password': password,
        if (name != null && name.isNotEmpty) 'name': name,
        'native_language': nativeLanguage,
      },
    );

    final data = ApiResponse.fromDioData(res.data).data;
    if (data is! Map) {
      throw const ApiException(
        'Unexpected response from server during registration.',
      );
    }

    final userId = data['user_id'];
    if (userId == null) {
      throw const ApiException(
        'Registration succeeded but no user ID was returned.',
      );
    }
    return (userId as num).toInt();
  }

  // ── Login ────────────────────────────────────────────────────────────────
  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );

    final data = ApiResponse.fromDioData(res.data).data;
    if (data is! Map) {
      throw const ApiException('Unexpected response from server during login.');
    }

    final tokens = AuthTokens.fromJson(Map<String, dynamic>.from(data));
    if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
      throw const ApiException('Login response missing tokens.');
    }

    await TokenStorage.save(tokens);
    return tokens;
  }

  // ── Logout ───────────────────────────────────────────────────────────────
  /// The backend requires the refresh token either as a cookie or the
  /// `X-Refresh-Token` header. Without it every logout fails with 400 and the
  /// session stays valid forever.
  Future<void> logout({bool allDevices = false}) async {
    final refresh = await TokenStorage.refreshToken();
    try {
      if (refresh != null) {
        await _dio.post(
          ApiConstants.logout,
          queryParameters: allDevices ? {'all_devices': true} : null,
          options: Options(
            // The backend stores the raw JWT and compares it verbatim on
            // logout (unlike /refresh-token, which expects a Bearer scheme).
            headers: {'X-Refresh-Token': refresh},
          ),
        );
      }
    } catch (_) {
      // Best-effort — always clear locally regardless of server response
    } finally {
      await TokenStorage.clear();
    }
  }

  // ── OTP / e-mail verification ─────────────────────────────────────────────
  /// `POST /auth/otp` with `{email}`.
  ///
  /// NOTE: the backend currently returns 200 even for an already-verified
  /// account (it returns a `BadRequestException` object instead of raising it),
  /// so the client cannot distinguish that case reliably.
  Future<void> generateOtp(String email) async {
    await _dio.post(ApiConstants.generateOtp, data: {'email': email});
  }

  /// `POST /auth/otp-validate` with `{email, otp}`.
  Future<void> validateOtp(String email, int otp) async {
    await _dio.post(
      ApiConstants.validateOtp,
      data: {'email': email, 'otp': otp},
    );
  }

  // ── Password reset ───────────────────────────────────────────────────────
  /// `POST /auth/request-reset-password` with `{email}`.
  Future<void> requestPasswordReset(String email) async {
    await _dio.post(
      ApiConstants.requestResetPassword,
      data: {'email': email},
    );
  }

  /// `POST /auth/verify-reset-password` with `{email, otp, password}`.
  Future<void> verifyPasswordReset({
    required String email,
    required int otp,
    required String password,
  }) async {
    await _dio.post(
      ApiConstants.verifyResetPassword,
      data: {'email': email, 'otp': otp, 'password': password},
    );
  }
}
