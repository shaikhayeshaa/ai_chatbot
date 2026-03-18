import 'package:ai_chatbot/data/datasources/gemini_remote_data_source.dart';
import 'package:ai_chatbot/data/datasources/local_chat_local_data_source.dart';
import 'package:ai_chatbot/domain/entities/chat_conversation.dart';
import 'package:ai_chatbot/domain/entities/chat_message.dart';
import 'package:ai_chatbot/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  final LocalChatLocalDataSource localDataSource;
  final GeminiRemoteDataSource remoteDataSource;

  @override
  Future<List<ChatConversation>> getStoredConversations() {
    return localDataSource.getStoredConversations();
  }

  @override
  Future<void> saveConversations(List<ChatConversation> conversations) {
    return localDataSource.saveConversations(conversations);
  }

  @override
  Stream<String> streamChatResponse(String prompt, List<ChatMessage> history) {
    return remoteDataSource.streamChatResponse(prompt, history);
  }

  @override
  Future<ThemeModePreference> getThemeMode() {
    return localDataSource.getThemeMode();
  }

  @override
  Future<void> saveThemeMode(ThemeModePreference preference) {
    return localDataSource.saveThemeMode(preference);
  }
}
