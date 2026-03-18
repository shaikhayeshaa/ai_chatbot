import 'dart:convert';

import 'package:ai_chatbot/domain/entities/chat_message.dart';

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.text,
    required super.sender,
    required super.timestamp,
    super.isStreaming,
  });

  factory ChatMessageModel.fromEntity(ChatMessage message) {
    return ChatMessageModel(
      id: message.id,
      text: message.text,
      sender: message.sender,
      timestamp: message.timestamp,
      isStreaming: message.isStreaming,
    );
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      text: json['text'] as String,
      sender: MessageSender.values.byName(json['sender'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isStreaming: json['isStreaming'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'sender': sender.name,
      'timestamp': timestamp.toIso8601String(),
      'isStreaming': isStreaming,
    };
  }

  static String encodeList(List<ChatMessage> messages) {
    final jsonList = messages
        .map(ChatMessageModel.fromEntity)
        .map((message) => message.toJson())
        .toList();
    return jsonEncode(jsonList);
  }

  static List<ChatMessage> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => ChatMessageModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
