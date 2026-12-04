class ChatMessage {
  const ChatMessage({
    this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    required this.status,
    required this.createdAt,
  });

  static const String roleUser = 'user';
  static const String roleModel = 'model';
  static const String statusSent = 'sent';
  static const String statusFailed = 'failed';

  final int? id;
  final int sessionId;
  final String role;
  final String content;
  final String status;
  final int createdAt;

  bool get isUser => role == roleUser;
  bool get isFailed => status == statusFailed;

  DateTime get time => DateTime.fromMillisecondsSinceEpoch(createdAt);

  ChatMessage copyWith({int? id, String? status}) => ChatMessage(
        id: id ?? this.id,
        sessionId: sessionId,
        role: role,
        content: content,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  factory ChatMessage.fromMap(Map<String, Object?> m) => ChatMessage(
        id: (m['id'] as num).toInt(),
        sessionId: (m['session_id'] as num).toInt(),
        role: m['role'] as String,
        content: m['content'] as String,
        status: m['status'] as String,
        createdAt: (m['created_at'] as num).toInt(),
      );
}
