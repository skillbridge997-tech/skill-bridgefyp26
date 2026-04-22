import 'package:http/http.dart' as http;
import 'dart:convert';

class GeminiService {
  final String apiKey;

  GeminiService({required this.apiKey});

  Future<String> sendMessage(String message) async {
    // USE THIS MODEL - it exists in your list
    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey'
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'text': '''You are a helpful FAQ assistant for a Student-Tutor educational app.
Help users with: app usage, finding tutors, course enrollment, payments, study tips.
Be friendly and concise. Keep responses under 150 words.

User question: $message'''
            }
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 1024,
      }
    });

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['candidates'] != null &&
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content'] != null &&
            data['candidates'][0]['content']['parts'] != null &&
            data['candidates'][0]['content']['parts'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'] ?? 'No response';
        }
        return 'Unexpected response format';
      } else {
        final errorData = jsonDecode(response.body);
        return 'Error: ${errorData['error']?['message'] ?? 'Unknown error'}';
      }
    } catch (e) {
      return 'Connection error: $e';
    }
  }
}