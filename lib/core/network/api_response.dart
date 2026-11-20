import 'dart:convert';

/// Wraps every response from the Phrase backend.
///
/// Success shape  : `{"data": <any>, "message": "..."}`
/// Bare shape     : `[ ... ]`  (`/billing/pricing`, `/users/subscription`)
/// Error shape    : `{"detail": {"error": "..."}}` (FastAPI HTTPException)
///                  `{"detail": "plain string"}`   (FastAPI default)
///                  `{"detail": [{"loc": [...], "msg": "..."}]}` (422 validation)
class ApiResponse {
  final dynamic data;
  final String message;

  const ApiResponse({required this.data, required this.message});

  // ── Parse ────────────────────────────────────────────────────────────────

  /// Decodes a Dio response body.
  ///
  /// The backend's `Success` helper returns `Response` with
  /// `content = json.dumps(...)` but no explicit `Content-Type: application/json`
  /// header, so Dio may hand us a raw String instead of a Map.
  /// This handles both cases plus bare-list responses.
  factory ApiResponse.fromDioData(dynamic rawData) {
    final dynamic decoded = _decode(rawData);

    if (decoded is Map) {
      final body = Map<String, dynamic>.from(decoded);
      return ApiResponse(
        data: body['data'],
        message: (body['message'] as String?) ?? '',
      );
    }

    // Bare list / scalar (endpoints that do not use SuccessSchema)
    if (decoded is List) {
      return ApiResponse(data: decoded, message: '');
    }

    if (rawData is String && rawData.isNotEmpty) {
      return ApiResponse(data: null, message: rawData);
    }

    return const ApiResponse(data: null, message: 'Empty response');
  }

  // ── Extract error message ────────────────────────────────────────────────

  /// Returns a human-readable error string from any backend error body.
  ///
  /// Handles:
  ///   {"detail": {"error": "Email already registered"}}
  ///   {"detail": "plain string"}
  ///   {"detail": [{"loc": ["body", "email"], "msg": "..."}]}
  ///   {"message": "..."}
  ///   raw string
  static String errorMessage(dynamic rawData, [int? statusCode]) {
    try {
      final decoded = _decode(rawData);

      if (decoded is Map) {
        final body = Map<String, dynamic>.from(decoded);
        final detail = body['detail'];

        // FastAPI HTTPException → {"detail": {"error": "..."}}
        if (detail is Map) {
          final nested = detail['error'] ?? detail['message'];
          if (nested != null && nested.toString().isNotEmpty) {
            return nested.toString();
          }
        }
        if (detail is String && detail.isNotEmpty) return detail;

        // FastAPI request-validation errors → {"detail": [{loc, msg}, ...]}
        if (detail is List) {
          final messages = detail
              .map((entry) {
                if (entry is String) return entry;
                if (entry is Map) {
                  final msg = entry['msg']?.toString();
                  final loc = entry['loc'];
                  final field = loc is List && loc.isNotEmpty
                      ? loc.where((p) => p != 'body' && p != 'query').join('.')
                      : null;
                  if (msg == null) return null;
                  return field != null && field.isNotEmpty
                      ? '$field: $msg'
                      : msg;
                }
                return entry?.toString();
              })
              .whereType<String>()
              .where((m) => m.isNotEmpty)
              .toList();
          if (messages.isNotEmpty) return messages.join('\n');
        }

        // Our Success wrapper reused for errors sometimes puts it in "message"
        final msg = body['message'];
        if (msg is String && msg.isNotEmpty) return msg;

        return _fallback(statusCode);
      }

      if (decoded is String && decoded.isNotEmpty) return decoded;

      return _fallback(statusCode);
    } catch (_) {
      return _fallback(statusCode);
    }
  }

  // ── Internals ────────────────────────────────────────────────────────────

  static dynamic _decode(dynamic rawData) {
    if (rawData is String) {
      if (rawData.isEmpty) return null;
      try {
        return jsonDecode(rawData);
      } catch (_) {
        return rawData;
      }
    }
    return rawData;
  }

  static String _fallback(int? code) => switch (code) {
    400 => 'The request could not be completed.',
    401 => 'Your session has expired. Please sign in again.',
    403 => 'You do not have permission to do that.',
    404 => 'The requested item could not be found.',
    409 => 'This action conflicts with the current state.',
    422 => 'Some of the submitted values are invalid.',
    500 => 'The server encountered an error. Please try again.',
    503 => 'A required service is temporarily unavailable.',
    _ => code != null ? 'Request failed (HTTP $code)' : 'Request failed',
  };
}
