/// Model for a message sender
class MessageSender {
  final String id;
  final String fullName;
  final String? image;

  MessageSender({
    required this.id,
    required this.fullName,
    this.image,
  });

  factory MessageSender.fromJson(Map<String, dynamic> json) {
    return MessageSender(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      fullName: json['fullName']?.toString() ?? json['name']?.toString() ?? 'Unknown',
      image: json['image']?.toString() ?? json['profilePicUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'image': image,
    };
  }

  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }
}

/// Model for a chat message
class ChatMessage {
  final String id;
  final MessageSender sender;
  final String content;
  final DateTime createdAt;
  final DateTime? readAt;

  ChatMessage({
    required this.id,
    required this.sender,
    required this.content,
    required this.createdAt,
    this.readAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    // Handle sender as either string ID or object
    MessageSender messageSender;
    if (json['sender'] is Map) {
      messageSender = MessageSender.fromJson(json['sender']);
    } else {
      messageSender = MessageSender(
        id: (json['sender'] ?? json['senderId'] ?? '').toString(),
        fullName: json['senderName']?.toString() ?? 'Unknown',
        image: null,
      );
    }

    return ChatMessage(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      sender: messageSender,
      content: json['content']?.toString() ?? json['message']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : (json['timestamp'] != null
              ? DateTime.parse(json['timestamp'].toString())
              : DateTime.now()),
      readAt: json['readAt'] != null ? DateTime.parse(json['readAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'sender': sender.toJson(),
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
    };
  }

  bool get isRead => readAt != null;

  /// Check if this message was sent by the given user ID
  bool isSentBy(String userId) => sender.id == userId;

  /// Format the message time for display
  String get formattedTime {
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Format date for message grouping
  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(createdAt.year, createdAt.month, createdAt.day);

    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }

  // Legacy compatibility getters
  String get chatId => '';
  String get senderId => sender.id;
  String get senderName => sender.fullName;
  String get message => content;
  DateTime get timestamp => createdAt;
}

/// Response model for messages endpoint with pagination
class MessagesResponse {
  final String chatId;
  final MessageSender otherUser;
  final List<ChatMessage> messages;
  final int totalMessages;
  final int currentPage;
  final bool hasMore;

  MessagesResponse({
    required this.chatId,
    required this.otherUser,
    required this.messages,
    required this.totalMessages,
    required this.currentPage,
    required this.hasMore,
  });

  factory MessagesResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return MessagesResponse(
      chatId: (data['chatId'] ?? '').toString(),
      otherUser: MessageSender.fromJson(data['otherUser'] ?? {}),
      messages: (data['messages'] as List<dynamic>?)
              ?.map((m) => ChatMessage.fromJson(m))
              .toList() ??
          [],
      totalMessages: (data['totalMessages'] as num?)?.toInt() ?? 0,
      currentPage: (data['currentPage'] as num?)?.toInt() ?? 1,
      hasMore: data['hasMore'] ?? false,
    );
  }
}

