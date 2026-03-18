import 'dart:convert';

import 'package:ai_chatbot/data/models/chat_message_model.dart';
import 'package:ai_chatbot/domain/entities/chat_conversation.dart';

class ChatConversationModel extends ChatConversation {
  const ChatConversationModel({
    required super.id,
    required super.title,
    required super.messages,
    required super.updatedAt,
  });

  factory ChatConversationModel.fromEntity(ChatConversation conversation) {
    return ChatConversationModel(
      id: conversation.id,
      title: conversation.title,
      messages: conversation.messages,
      updatedAt: conversation.updatedAt,
    );
  }

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    return ChatConversationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      messages: (json['messages'] as List<dynamic>)
          .map(
            (item) => ChatMessageModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'messages': messages
          .map(ChatMessageModel.fromEntity)
          .map((message) => message.toJson())
          .toList(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static String encodeList(List<ChatConversation> conversations) {
    return jsonEncode(
      conversations
          .map(ChatConversationModel.fromEntity)
          .map((conversation) => conversation.toJson())
          .toList(),
    );
  }

  static List<ChatConversation> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) =>
              ChatConversationModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }
}
