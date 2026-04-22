/// Model for a chat user (the other person in the conversation)
class ChatUser {
  final String id;
  final String fullName;
  final String? image;
  final String? email;
  final String? phone;

  ChatUser({
    required this.id,
    required this.fullName,
    this.image,
    this.email,
    this.phone,
  });

  factory ChatUser.fromJson(Map<String, dynamic> json) {
    return ChatUser(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      fullName: json['fullName']?.toString() ?? json['name']?.toString() ?? 'Unknown',
      image: json['image']?.toString() ?? json['profilePicUrl']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'image': image,
      'email': email,
      'phone': phone,
    };
  }

  /// Get initials from full name for avatar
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

/// Model for last message preview in chat list
class LastMessagePreview {
  final String content;
  final String sender;
  final DateTime createdAt;

  LastMessagePreview({
    required this.content,
    required this.sender,
    required this.createdAt,
  });

  factory LastMessagePreview.fromJson(Map<String, dynamic> json) {
    return LastMessagePreview(
      content: json['content']?.toString() ?? '',
      sender: (json['sender'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'sender': sender,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

/// Model for a chat in the chat list
class Chat {
  final String chatId;
  final ChatUser user;
  final LastMessagePreview? lastMessage;
  final int unreadCount;
  final DateTime updatedAt;

  Chat({
    required this.chatId,
    required this.user,
    this.lastMessage,
    this.unreadCount = 0,
    required this.updatedAt,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      chatId: (json['chatId'] ?? json['_id'] ?? json['id'] ?? '').toString(),
      user: ChatUser.fromJson(json['user'] ?? {}),
      lastMessage: json['lastMessage'] != null
          ? LastMessagePreview.fromJson(json['lastMessage'])
          : null,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chatId': chatId,
      'user': user.toJson(),
      'lastMessage': lastMessage?.toJson(),
      'unreadCount': unreadCount,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get hasUnreadMessages => unreadCount > 0;

  bool get isToday {
    final now = DateTime.now();
    return updatedAt.year == now.year &&
        updatedAt.month == now.month &&
        updatedAt.day == now.day;
  }

  /// Format the last message time for display
  String get formattedTime {
    final now = DateTime.now();
    final diff = now.difference(updatedAt);

    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${updatedAt.day}/${updatedAt.month}/${updatedAt.year}';
    }
  }

  // Legacy compatibility getters
  String get id => chatId;
  String get userId => user.id;
  String get userName => user.fullName;
  String? get profilePicUrl => user.image;
  DateTime get lastMessageTime => updatedAt;
  String get userRole => ''; // Not provided by new API
}

