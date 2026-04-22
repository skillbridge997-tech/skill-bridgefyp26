import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:student_tutor_app/services/chat_service.dart';

/// Provider to manage chat state, especially unread message count for badges
class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  int _unreadCount = 0;
  bool _isLoading = false;
  String? _token;

  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  bool get hasUnread => _unreadCount > 0;

  /// Initialize the provider with auth token
  void initialize(String? token) {
    _token = token;
    if (token != null && token.isNotEmpty) {
      fetchUnreadCount();
      // Removed periodic refresh - unread count will be fetched on demand
    }
  }

  /// Fetch unread message count from API
  Future<void> fetchUnreadCount() async {
    if (_token == null || _token!.isEmpty) return;

    try {
      _isLoading = true;
      final count = await _chatService.getUnreadCount(_token!);
      _unreadCount = count;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('❌ Error fetching unread count: $e');
    } finally {
      _isLoading = false;
    }
  }

  /// Update unread count locally (after viewing messages)
  void decrementUnreadCount(int count) {
    _unreadCount = (_unreadCount - count).clamp(0, _unreadCount);
    notifyListeners();
  }

  /// Reset unread count to 0
  void clearUnreadCount() {
    _unreadCount = 0;
    notifyListeners();
  }

  /// Increment unread count (for new messages)
  void incrementUnreadCount([int count = 1]) {
    _unreadCount += count;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}

