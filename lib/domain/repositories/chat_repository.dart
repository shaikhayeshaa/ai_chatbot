import 'package:ai_chatbot/domain/entities/chat_conversation.dart';
import 'package:ai_chatbot/domain/entities/chat_message.dart';

abstract class ChatRepository {
  Future<List<ChatConversation>> getStoredConversations();

  Future<void> saveConversations(List<ChatConversation> conversations);

  Stream<String> streamChatResponse(String prompt, List<ChatMessage> history);

  Future<ThemeModePreference> getThemeMode();

  Future<void> saveThemeMode(ThemeModePreference preference);
}

enum ThemeModePreference { system, light, dark }
