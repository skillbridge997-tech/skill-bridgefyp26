import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/chat_model.dart';
import '../models/chat_message_model.dart';
import '../utils/constants.dart';

class ChatService {
  final String _baseUrl = kApiBaseUrl;
  static const Duration _timeoutDuration = Duration(seconds: 30);

  // Helper method for headers
  Map<String, String> _getHeaders({required String token}) {
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  // Helper method to log requests
  void _logRequest(String method, String url, [Map<String, dynamic>? data]) {
    if (kDebugMode) {
      print('🌐 Chat API $method: $url');
      if (data != null) {
        print('📤 Request Data: ${json.encode(data)}');
      }
    }
  }

  // Helper method to log responses
  void _logResponse(String method, int statusCode, dynamic body) {
    if (kDebugMode) {
      print('📥 Chat API $method Response: $statusCode');
      if (body.toString().length < 500) {
        print('📄 Response Body: $body');
      } else {
        print('📄 Response Body: ${body.toString().substring(0, 500)}...');
      }
    }
  }

  /// Get all chats for the current user
  /// GET /api/chats
  Future<List<Chat>> getChats(String token) async {
    final url = Uri.parse('$_baseUrl/api/chats');
    _logRequest('GET', url.toString());

    try {
      final response = await http
          .get(url, headers: _getHeaders(token: token))
          .timeout(_timeoutDuration);

      _logResponse('GET', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final chatsData = responseData['data'] ?? responseData;

        if (chatsData is List) {
          return chatsData.map((chat) => Chat.fromJson(chat)).toList();
        }
        return [];
      } else {
        final error = json.decode(response.body);
        throw HttpException(error['message'] ?? 'Failed to load chats');
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to load chats: ${e.toString()}');
    }
  }

  /// Get messages for a specific chat with pagination
  /// GET /api/chats/:chatId/messages?page=1&limit=50
  Future<MessagesResponse> getMessages(
    String chatId,
    String token, {
    int page = 1,
    int limit = 50,
  }) async {
    final url = Uri.parse('$_baseUrl/api/chats/$chatId/messages?page=$page&limit=$limit');
    _logRequest('GET', url.toString());

    try {
      final response = await http
          .get(url, headers: _getHeaders(token: token))
          .timeout(_timeoutDuration);

      _logResponse('GET', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return MessagesResponse.fromJson(responseData);
      } else {
        final error = json.decode(response.body);
        throw HttpException(error['message'] ?? 'Failed to load messages');
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to load messages: ${e.toString()}');
    }
  }

  /// Send a message in a chat
  /// POST /api/chats/:chatId/messages
  Future<ChatMessage> sendMessage(
    String chatId,
    String content,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/chats/$chatId/messages');
    final data = {'content': content};
    _logRequest('POST', url.toString(), data);

    try {
      final response = await http
          .post(
            url,
            headers: _getHeaders(token: token),
            body: json.encode(data),
          )
          .timeout(_timeoutDuration);

      _logResponse('POST', response.statusCode, response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        final messageData = responseData['data'] ?? responseData;
        return ChatMessage.fromJson(messageData);
      } else {
        final error = json.decode(response.body);
        throw HttpException(error['message'] ?? 'Failed to send message');
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to send message: ${e.toString()}');
    }
  }

  /// Get unread message count for badge
  /// GET /api/chats/unread-count
  Future<int> getUnreadCount(String token) async {
    final url = Uri.parse('$_baseUrl/api/chats/unread-count');
    _logRequest('GET', url.toString());

    try {
      final response = await http
          .get(url, headers: _getHeaders(token: token))
          .timeout(_timeoutDuration);

      _logResponse('GET', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final data = responseData['data'] ?? responseData;
        return (data['unreadCount'] as num?)?.toInt() ?? 0;
      } else {
        return 0;
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error fetching unread count: $e');
      return 0;
    }
  }
}

