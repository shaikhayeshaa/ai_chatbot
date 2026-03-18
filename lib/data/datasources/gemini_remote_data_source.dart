import 'dart:async';
import 'dart:convert';

import 'package:ai_chatbot/core/constants/app_constants.dart';
import 'package:ai_chatbot/domain/entities/chat_message.dart';
import 'package:http/http.dart' as http;

class GeminiRemoteDataSource {
  GeminiRemoteDataSource({
    http.Client? client,
    this.apiKey = AppConstants.geminiApiKey,
    this.model = AppConstants.geminiModel,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String apiKey;
  final String model;

  Stream<String> streamChatResponse(
    String prompt,
    List<ChatMessage> history,
  ) async* {
    if (apiKey.isEmpty) {
      throw Exception('Gemini API key is missing.');
    }

    final request =
        http.Request(
            'POST',
            Uri.parse(
              '${AppConstants.geminiBaseUrl}/models/$model:streamGenerateContent?alt=sse',
            ),
          )
          ..headers.addAll({
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          })
          ..body = jsonEncode({
            'contents': _buildContents(prompt, history),
            'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 1024},
          });

    final response = await _client.send(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = await response.stream.bytesToString();
      throw Exception('Gemini request failed (${response.statusCode}): $body');
    }

    final eventBuffer = StringBuffer();

    await for (final line
        in response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
      if (line.isEmpty) {
        final payload = eventBuffer.toString().trim();
        eventBuffer.clear();

        if (payload.isEmpty) {
          continue;
        }

        final parsedText = _extractTextFromEvent(payload);
        if (parsedText.isNotEmpty) {
          yield parsedText;
        }
        continue;
      }

      if (line.startsWith('data:')) {
        eventBuffer.writeln(line.substring(5).trimLeft());
      }
    }

    final trailingPayload = eventBuffer.toString().trim();
    if (trailingPayload.isNotEmpty) {
      final parsedText = _extractTextFromEvent(trailingPayload);
      if (parsedText.isNotEmpty) {
        yield parsedText;
      }
    }
  }

  List<Map<String, dynamic>> _buildContents(
    String prompt,
    List<ChatMessage> history,
  ) {
    final contents = history
        .where((message) => message.text.trim().isNotEmpty)
        .map(
          (message) => {
            'role': message.sender == MessageSender.user ? 'user' : 'model',
            'parts': [
              {'text': message.text.trim()},
            ],
          },
        )
        .toList();

    if (contents.isEmpty) {
      contents.add({
        'role': 'user',
        'parts': [
          {'text': prompt.trim()},
        ],
      });
    }

    return contents;
  }

  String _extractTextFromEvent(String payload) {
    if (payload == '[DONE]') {
      return '';
    }

    final decoded = jsonDecode(payload) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      return '';
    }

    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) {
      return '';
    }

    return parts
        .map((part) => (part as Map<String, dynamic>)['text'] as String? ?? '')
        .join();
  }
}
