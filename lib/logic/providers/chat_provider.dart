import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../data/models/message_model.dart';

class ChatSession {
  final String id;
  final String title;
  final DateTime createdAt;

  ChatSession({required this.id, required this.title, required this.createdAt});

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'].toString(),
      title: json['title'] ?? 'Nova Conversa',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class ChatProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<ChatSession> _sessions = [];
  List<MessageModel> _messages = [];
  bool _isLoading = false;
  bool _isTyping = false;
  String? _sessionId;

  List<ChatSession> get sessions => _sessions;
  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isTyping => _isTyping;
  String? get sessionId => _sessionId;

  Future<void> fetchSessions(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.get('/chat/sessions/$userId');
      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        _sessions = data.map((s) => ChatSession.fromJson(s)).toList();
      }
    } catch (e) {
      print('Error fetching sessions: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> createSession(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.post('/chat/sessions/empty', data: {'userId': userId});
      if (response.data['success'] == true) {
        _sessionId = response.data['session_id'].toString();
        _messages = [];
        await fetchSessions(userId);
      }
    } catch (e) {
      print('Error creating session: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMessages(String sessionId) async {
    _sessionId = sessionId;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.get('/chat/messages/$sessionId');
      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        _messages = data.map((m) => MessageModel.fromJson(m)).toList();
      }
    } catch (e) {
      print('Error loading messages: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> sendMessage(String content, {String? imageBase64}) async {
    if (_sessionId == null) return;

    final userMsg = MessageModel(
      role: 'user',
      content: content,
      createdAt: DateTime.now(),
    );
    _messages.add(userMsg);
    _isTyping = true;
    notifyListeners();

    try {
      final response = await _apiClient.post('/chat/messages/$_sessionId', data: {
        'role': 'user',
        'content': content,
        'image_base64': imageBase64,
      });

      if (response.data['success'] == true) {
        final assistantMsg = MessageModel.fromJson(response.data['data']['message']);
        _messages.add(assistantMsg);
      } else if (response.data['answer'] != null) {
        _messages.add(MessageModel(
          role: 'assistant',
          content: response.data['answer'],
          createdAt: DateTime.now(),
        ));
      }
    } catch (e) {
      print('Error sending message: $e');
    }

    _isTyping = false;
    notifyListeners();
  }

  Future<void> deleteSession(String sessionId, int userId) async {
    try {
      await _apiClient.delete('/chat/sessions/$sessionId');
      _sessions.removeWhere((s) => s.id == sessionId);
      if (_sessionId == sessionId) {
        _sessionId = null;
        _messages = [];
      }
      notifyListeners();
    } catch (e) {
      print('Error deleting session: $e');
    }
  }

  void clearSession() {
    _sessionId = null;
    _messages = [];
    notifyListeners();
  }
}
