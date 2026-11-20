import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/auth_tokens.dart';
import '../services/auth_service.dart';
import 'api_constants.dart';
import 'api_response.dart';

/// Singleton Dio instance shared across all services.
class DioClient {
  DioClient._();
  static final DioClient _instance = DioClient._();
  static DioClient get instance => _instance;

  /// Called when the refresh token is missing/expired so the app can route
  /// the user back to the login screen.
  static void Function()? onSessionExpired;

  late final Dio dio = _buildDio();

  Dio _buildDio() {
    final d = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 90),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        // Accept everything so the interceptor can inspect 401 before throwing.
        // We deliberately throw ourselves for 4xx/5xx after auth handling.
        validateStatus: (status) => status != null,
      ),
    );
    d.interceptors.add(_AuthInterceptor(d));
    return d;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Auth interceptor
// ─────────────────────────────────────────────────────────────────────────────
class _AuthInterceptor extends Interceptor {
  final Dio _dio;
  Future<bool>? _refreshInFlight;

  _AuthInterceptor(this._dio);

  // ── Attach token ──────────────────────────────────────────────────────────

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await TokenStorage.accessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  // ── Inspect every response ────────────────────────────────────────────────

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    final status = response.statusCode ?? 0;
    final options = response.requestOptions;

    // 401 → try silent refresh + retry once
    if (status == 401 && options.extra['auth_retried'] != true) {
      options.extra['auth_retried'] = true;
      final refreshed = await _refreshTokens();
      if (refreshed) {
        try {
          final token = await TokenStorage.accessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          final retried = await _dio.fetch(options);
          handler.resolve(retried);
          return;
        } catch (e) {
          handler.reject(_wrap(e, options));
          return;
        }
      }

      await TokenStorage.clear();
      DioClient.onSessionExpired?.call();
      handler.reject(
        DioException(
          requestOptions: options,
          response: response,
          type: DioExceptionType.badResponse,
          error: const ApiException(
            'Session expired. Please sign in again.',
            401,
          ),
        ),
      );
      return;
    }

    // 4xx / 5xx → reject with a clean ApiException so callers only catch one type
    if (status >= 400) {
      final body = await _readBody(response.data);
      final msg = ApiResponse.errorMessage(body, status);
      handler.reject(
        DioException(
          requestOptions: options,
          response: response,
          type: DioExceptionType.badResponse,
          error: ApiException(msg, status),
        ),
      );
      return;
    }

    handler.next(response);
  }

  // ── Clean up network errors ───────────────────────────────────────────────

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Already wrapped by onResponse path above — pass through
    if (err.error is ApiException) {
      handler.next(err);
      return;
    }

    // Connection/timeout errors
    final msg = switch (err.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out.',
      DioExceptionType.receiveTimeout => 'Server took too long to respond.',
      DioExceptionType.connectionError =>
        'Cannot reach the server. Check your connection.',
      _ => ApiResponse.errorMessage(
        err.response?.data,
        err.response?.statusCode,
      ),
    };

    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: ApiException(msg, err.response?.statusCode),
      ),
    );
  }

  // ── Silent token refresh ──────────────────────────────────────────────────

  /// Refreshes once even when several requests fail concurrently.
  Future<bool> _refreshTokens() {
    final existing = _refreshInFlight;
    if (existing != null) return existing;

    final future = _performRefresh();
    _refreshInFlight = future;
    return future.whenComplete(() => _refreshInFlight = null);
  }

  Future<bool> _performRefresh() async {
    try {
      final refresh = await TokenStorage.refreshToken();
      if (refresh == null) return false;

      // Use a plain Dio to avoid re-entering this interceptor
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          validateStatus: (s) => s != null,
        ),
      );
      final res = await refreshDio.post(
        ApiConstants.refreshToken,
        options: Options(
          headers: {
            'X-Refresh-Token': 'Bearer $refresh',
            'Content-Type': 'application/json',
          },
        ),
      );

      if ((res.statusCode ?? 0) < 300) {
        final parsed = ApiResponse.fromDioData(res.data);
        final dataMap = parsed.data;
        if (dataMap is! Map) return false;

        final tokens = AuthTokens.fromJson(
          Map<String, dynamic>.from(dataMap),
        );
        await TokenStorage.save(tokens);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Streamed responses (`ResponseType.stream`) carry a [ResponseBody] on
  /// errors too, so decode it before extracting the message.
  Future<dynamic> _readBody(dynamic data) async {
    if (data is ResponseBody) {
      try {
        final chunks = <int>[];
        await for (final chunk in data.stream) {
          chunks.addAll(chunk);
        }
        return utf8.decode(chunks, allowMalformed: true);
      } catch (_) {
        return null;
      }
    }
    return data;
  }

  DioException _wrap(Object e, RequestOptions options) {
    if (e is DioException) return e;
    return DioException(
      requestOptions: options,
      type: DioExceptionType.unknown,
      error: e is ApiException
          ? e
          : ApiException(e.toString().replaceFirst('Exception: ', '')),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Typed exception surfaced to the UI layer
// ─────────────────────────────────────────────────────────────────────────────
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}
