// filepath: biogo/test/gemini_service_test.dart
import 'package:biogo/services/gemini_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generateResponse returns a non-empty string for a valid prompt', () async {
    final geminiService = GeminiService(); // Ensure API key is set correctly for testing
    final response = await geminiService.generateResponse('Tell me a joke');
    expect(response, isNotEmpty);
  });
}