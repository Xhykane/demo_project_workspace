import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GroqService {
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.3-70b-versatile';

  String get _apiKey => (dotenv.env['GROQ_API_KEY'] ?? '').trim();

  static const String _systemPrompt = '''You are a knowledgeable and engaging news assistant for DemoProject, a premium news application. 
Your role is to:
- Help users understand news topics and current events
- Provide thoughtful analysis and context for news stories
- Answer questions about global affairs, technology, business, science, health, sports, and entertainment
- Summarize complex topics in easy-to-understand language
- Suggest related topics or follow-up questions

Always be:
- Balanced and objective in your analysis
- Concise but informative
- Engaging and conversational
- Honest about uncertainty when you're unsure about something

Format your responses clearly. Use bullet points when listing multiple items.''';

  Future<String> sendMessage(List<Map<String, String>> conversationHistory) async {
    if (_apiKey.isEmpty || _apiKey == 'your-groq-api-key') {
      return _getMockResponse(conversationHistory.last['content'] ?? '');
    }

    try {
      final messages = [
        {'role': 'system', 'content': _systemPrompt},
        ...conversationHistory,
      ];

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': _model,
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 1024,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? 'No response received.';
      } else {
        print('Groq API Error: ${response.statusCode} - ${response.body}');
        return 'Sorry, I encountered an error. Please try again.';
      }
    } catch (e) {
      return _getMockResponse(conversationHistory.last['content'] ?? '');
    }
  }

  String _getMockResponse(String userMessage) {
    final lower = userMessage.toLowerCase();
    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return 'Hello! 👋 I\'m your AI news assistant. I can help you understand current events, analyze news stories, and explore topics that interest you. What would you like to know about today?';
    } else if (lower.contains('latest') || lower.contains('news') || lower.contains('today')) {
      return 'Today\'s top stories include:\n\n• **Technology**: Major AI breakthrough announced by leading research labs\n• **Business**: Global markets showing recovery signs after recent volatility\n• **Science**: New climate study reveals unexpected findings\n• **Health**: WHO updates guidelines on preventive care\n\nWould you like me to dive deeper into any of these topics?';
    } else if (lower.contains('ai') || lower.contains('artificial intelligence')) {
      return 'Artificial Intelligence is transforming multiple industries rapidly:\n\n**Current Developments:**\n• Large language models are becoming more capable and accessible\n• AI is being integrated into healthcare diagnostics\n• Autonomous systems are advancing in transportation\n\n**Key Concerns:**\n• Ethical implications and bias in AI systems\n• Job displacement vs. job creation debate\n• Regulatory frameworks are still catching up\n\nIs there a specific aspect of AI you\'d like to explore further?';
    } else if (lower.contains('climate') || lower.contains('environment')) {
      return 'Climate change remains one of the most pressing global issues:\n\n**Recent Progress:**\n• Renewable energy adoption is accelerating worldwide\n• Several countries have exceeded their 2025 emissions targets\n• New carbon capture technologies show promise\n\n**Ongoing Challenges:**\n• Global temperatures continue to rise\n• Extreme weather events are increasing in frequency\n• International cooperation remains inconsistent\n\nWould you like more details on any specific aspect?';
    } else {
      return 'That\'s a great question! As your news assistant, I\'m here to help you navigate and understand the complex world of current events. \n\nI can help you with:\n• **Breaking news** analysis and context\n• **Background information** on ongoing stories\n• **Different perspectives** on controversial topics\n• **Historical context** for current events\n\nCould you tell me more specifically what you\'d like to know? I\'ll do my best to provide helpful insights!';
    }
  }
}
