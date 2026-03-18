import 'package:ai_chatbot/domain/entities/chat_conversation.dart';
import 'package:ai_chatbot/domain/repositories/chat_repository.dart';

class GetStoredMessages {
  const GetStoredMessages(this.repository);

  final ChatRepository repository;

  Future<List<ChatConversation>> call() {
    return repository.getStoredConversations();
  }
}
