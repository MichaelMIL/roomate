enum MessageStatus { sending, sent, read }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.imageUrl,
    this.status = MessageStatus.sent,
    this.isMine = false,
  });

  final String id;
  final String threadId;
  final String senderId;
  final String text;
  final DateTime sentAt;
  final String? imageUrl;
  final MessageStatus status;
  final bool isMine;

  ChatMessage copyWith({
    MessageStatus? status,
    String? text,
  }) {
    return ChatMessage(
      id: id,
      threadId: threadId,
      senderId: senderId,
      text: text ?? this.text,
      sentAt: sentAt,
      imageUrl: imageUrl,
      status: status ?? this.status,
      isMine: isMine,
    );
  }
}

class ChatThread {
  const ChatThread({
    required this.id,
    required this.otherUserId,
    required this.lastMessagePreview,
    required this.lastMessageAt,
    this.unreadCount = 0,
  });

  final String id;
  final String otherUserId;
  final String lastMessagePreview;
  final DateTime lastMessageAt;
  final int unreadCount;

  ChatThread copyWith({
    String? lastMessagePreview,
    DateTime? lastMessageAt,
    int? unreadCount,
  }) {
    return ChatThread(
      id: id,
      otherUserId: otherUserId,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
