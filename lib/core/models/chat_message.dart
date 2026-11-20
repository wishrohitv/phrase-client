enum MessageRole { user, agent }

class ChatMessage {
  final String id;
  final String text;
  final MessageRole role;
  final DateTime timestamp;
  final bool isError;
  final String? messageUid; // For idempotent retries

  const ChatMessage({
    required this.id,
    required this.text,
    required this.role,
    required this.timestamp,
    this.isError = false,
    this.messageUid,
  });

  bool get isUser => role == MessageRole.user;
  bool get isAgent => role == MessageRole.agent;

  ChatMessage copyWith({
    String? id,
    String? text,
    MessageRole? role,
    DateTime? timestamp,
    bool? isError,
    String? messageUid,
  }) => ChatMessage(
    id: id ?? this.id,
    text: text ?? this.text,
    role: role ?? this.role,
    timestamp: timestamp ?? this.timestamp,
    isError: isError ?? this.isError,
    messageUid: messageUid ?? this.messageUid,
  );
}
