import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/auth_tokens.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';
import 'auth_service.dart';

/// One parsed SSE event from `POST /chat/{uid}/message`.
class SseEvent {
  /// Incremental text (final full text on `cached`).
  final String? content;

  /// `loading` | `success` | `error` | `cached`
  final String status;

  /// Set on the final success event — the agent message UID.
  final String? messageUid;

  const SseEvent({this.content, required this.status, this.messageUid});

  bool get isCached => status == 'cached';

  factory SseEvent.fromJson(Map<String, dynamic> json) => SseEvent(
    // Backend emits `content`; `chunk` kept for older builds.
    content: (json['content'] ?? json['chunk']) as String?,
    status: (json['status'] ?? 'loading').toString(),
    messageUid: json['message_uid']?.toString(),
  );
}

class ChatApiService {
  final Dio _dio = DioClient.instance.dio;

  // ── Chat sessions ──────────────────────────────────────────────────────────

  /// `GET /chat?after_uid=..&after_date=..&limit=..`
  ///
  /// Backend response: `{data: {items: [...], has_more, after_uid, after_date}}`
  Future<Page<ChatSession>> getChats({
    String? afterUid,
    double? afterDate,
    int limit = 30,
  }) async {
    final params = <String, dynamic>{'limit': limit};
    if (afterUid != null) params['after_uid'] = afterUid;
    if (afterDate != null) params['after_date'] = afterDate;
    final response = await _dio.get(
      ApiConstants.chats,
      queryParameters: params,
    );
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is! Map) return Page.empty<ChatSession>();
    return Page.fromJson<ChatSession>(
      Map<String, dynamic>.from(data),
      ChatSession.fromJson,
    );
  }

  /// `POST /chat` with `{message_uid, content}`.
  ///
  /// The backend answers with a redirect (`307`, or `303` in older builds) and
  /// a `Location` header such as `/api/chat/<uid>/message`, not with a JSON
  /// body. We therefore disable redirect-following and read the UID from the
  /// header.
  Future<String> createChat({
    required String messageUid,
    required String content,
  }) async {
    final response = await _dio.post(
      ApiConstants.chats,
      data: {'message_uid': messageUid, 'content': content},
      options: Options(
        followRedirects: false,
        // A 303 See Other is the documented success response, so accept
        // redirects as valid rather than letting Dio wrap them as errors.
        validateStatus: (status) => status != null && status < 400,
      ),
    );

    final location =
        response.headers.value('location') ??
        response.headers.value('Location') ??
        '';
    final uid = _uidFromLocation(location);
    if (uid != null) return uid;

    // Defensive: if the backend ever starts returning a JSON body instead.
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is Map && data['uid'] != null) return data['uid'].toString();

    throw const ApiException(
      'Chat was created but the server did not return its identifier.',
    );
  }

  /// `DELETE /chat/{uid}`
  Future<void> deleteChat(String uid) async {
    await _dio.delete(ApiConstants.chatById(uid));
  }

  // ── Messages ───────────────────────────────────────────────────────────────

  /// `GET /chat/{uid}/message?after_uid=..&after_date=..&limit=..`
  Future<Page<Map<String, dynamic>>> getMessages(
    String chatUid, {
    String? afterUid,
    double? afterDate,
    int limit = 50,
  }) async {
    final params = <String, dynamic>{'limit': limit};
    if (afterUid != null) params['after_uid'] = afterUid;
    if (afterDate != null) params['after_date'] = afterDate;
    final response = await _dio.get(
      ApiConstants.chatMessages(chatUid),
      queryParameters: params,
    );
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is! Map) return Page.empty<Map<String, dynamic>>();
    return Page.fromJson<Map<String, dynamic>>(
      Map<String, dynamic>.from(data),
      (json) => json,
    );
  }

  // ── SSE streaming ──────────────────────────────────────────────────────────

  /// `POST /chat/{uid}/message` and parse the text/event-stream response.
  ///
  /// Backend SSE payloads:
  ///   data: {"content": "…", "status": "loading"}
  ///   data: {"content": "…", "status": "cached"}   (cached full answer)
  ///   data: {"status": "success", "message_uid": "…"}
  ///   data: {"content": "…", "status": "error"}
  Stream<SseEvent> sendMessage({
    required String chatUid,
    required String messageUid,
    required String content,
  }) async* {
    final token = await TokenStorage.accessToken();

    final response = await _dio.post<ResponseBody>(
      ApiConstants.chatMessages(chatUid),
      data: {'message_uid': messageUid, 'content': content},
      options: Options(
        responseType: ResponseType.stream,
        headers: {
          'Accept': 'text/event-stream',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        receiveTimeout: const Duration(minutes: 5),
      ),
    );

    final stream = response.data?.stream;
    if (stream == null) {
      throw const ApiException('The assistant returned an empty response.');
    }

    var buffer = '';

    // Decode through a streaming UTF-8 decoder so multi-byte characters split
    // across network packets are not corrupted.
    await for (final text in const Utf8Decoder().bind(stream)) {
      buffer += text;

      // Normalise line endings, then split complete SSE events.
      var boundary = _findEventBoundary(buffer);
      while (boundary != -1) {
        final rawEvent = buffer.substring(0, boundary);
        final boundaryLength = buffer.startsWith('\r\n\r\n', boundary) ? 4 : 2;
        buffer = buffer.substring(boundary + boundaryLength);
        final event = _parseEvent(rawEvent);
        if (event != null) {
          yield event;
          if (event.status == 'success' || event.status == 'error') return;
        }
        boundary = _findEventBoundary(buffer);
      }
    }

    // Flush a trailing event that was not terminated by a blank line.
    final trailing = _parseEvent(buffer);
    if (trailing != null) yield trailing;
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  int _findEventBoundary(String buffer) {
    final lf = buffer.indexOf('\n\n');
    final crlf = buffer.indexOf('\r\n\r\n');
    if (lf == -1) return crlf;
    if (crlf == -1) return lf;
    return lf < crlf ? lf : crlf;
  }

  SseEvent? _parseEvent(String rawEvent) {
    for (final line in rawEvent.split(RegExp(r'\r?\n'))) {
      final trimmed = line.trim();
      if (!trimmed.startsWith('data:')) continue;
      final payload = trimmed.substring(5).trim();
      if (payload.isEmpty || payload == '[DONE]') continue;
      try {
        final json = jsonDecode(payload);
        if (json is Map) {
          return SseEvent.fromJson(Map<String, dynamic>.from(json));
        }
      } catch (_) {
        // Ignore malformed keep-alive frames.
      }
    }
    return null;
  }

  String? _uidFromLocation(String location) {
    if (location.isEmpty) return null;
    // `/api/chat/<uid>/message`
    final match = RegExp(
      r'/chat/([0-9a-fA-F-]{8,})/message',
    ).firstMatch(location);
    if (match != null) return match.group(1);

    final segments = location.split('/').where((s) => s.isNotEmpty).toList();
    final messageIndex = segments.indexOf('message');
    if (messageIndex >= 2) return segments[messageIndex - 1];
    return null;
  }
}
