import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../services/groq_service.dart';

class ChatProvider extends ChangeNotifier {
  final GroqService _groqService = GroqService();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  ChatProvider() {
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    _messages.add(ChatMessage.assistant(
      'Hello! 👋 I\'m your AI news assistant, powered by Groq. I can help you understand current events, analyze news stories, and explore topics you\'re curious about.\n\nWhat would you like to discuss today?',
    ));
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty || _isLoading) return;

    // Add user message
    _messages.add(ChatMessage.user(content));

    // Add loading indicator
    _isLoading = true;
    _messages.add(ChatMessage.loading());
    notifyListeners();

    try {
      // Build conversation history
      final history = _messages
          .where((m) => !m.isLoading)
          .map((m) => {
                'role': m.isUser ? 'user' : 'assistant',
                'content': m.content,
              })
          .toList();

      // Get response from Groq
      final response = await _groqService.sendMessage(history);

      // Remove loading indicator and add response
      _messages.removeWhere((m) => m.isLoading);
      _messages.add(ChatMessage.assistant(response));
    } catch (e) {
      _messages.removeWhere((m) => m.isLoading);
      _messages.add(ChatMessage.assistant(
        'Sorry, I encountered an error. Please check your connection and try again.',
      ));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _messages.clear();
    _addWelcomeMessage();
    notifyListeners();
  }
}
