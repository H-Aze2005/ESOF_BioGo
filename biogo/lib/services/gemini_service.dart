import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  final String apiKey = 'AIzaSyBwdH6dcT6cpZ2B3azO74a3B_32a4trJx0';
  late final GenerativeModel _model;

  GeminiService() {
    if (apiKey.isEmpty) {
      throw Exception('API key cannot be empty');
    }
    _model = GenerativeModel(model: 'gemini-2.0-flash-lite', apiKey: apiKey);
  }

  Future<String> generateResponse(String prompt) async {
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'No response generated';
    } catch (e) {
      throw Exception('Failed to generate response: $e');
    }
  }
}