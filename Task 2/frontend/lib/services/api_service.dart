import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/faq.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5000'; // For Android emulator
  // static const String baseUrl = 'http://localhost:5000'; // For iOS simulator
  // static const String baseUrl = 'http://YOUR_IP:5000'; // For physical device

  Future<List<FAQ>> getFAQs() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/faqs'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> faqsJson = data['faqs'];
        return faqsJson.map((json) => FAQ.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load FAQs');
      }
    } catch (e) {
      throw Exception('Error fetching FAQs: $e');
    }
  }

  Future<Map<String, dynamic>> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'message': message}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to send message');
      }
    } catch (e) {
      throw Exception('Error sending message: $e');
    }
  }

  Future<void> saveChatHistory(List<ChatMessage> messages) async {
    try {
      final List<Map<String, dynamic>> messagesJson = messages.map((msg) {
        return {
          'text': msg.text,
          'isUser': msg.isUser,
          'timestamp': msg.timestamp.toIso8601String(),
          'similarityScore': msg.similarityScore,
        };
      }).toList();

      await http.post(
        Uri.parse('$baseUrl/chat/history'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'messages': messagesJson}),
      );
    } catch (e) {
      // ignore: avoid_print
      print('Error saving chat history: $e');
    }
  }
}