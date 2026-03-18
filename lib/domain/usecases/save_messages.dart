import 'package:ai_chatbot/domain/entities/chat_conversation.dart';
import 'package:ai_chatbot/domain/repositories/chat_repository.dart';

class SaveMessages {
  const SaveMessages(this.repository);

  final ChatRepository repository;

  Future<void> call(List<ChatConversation> conversations) {
    return repository.saveConversations(conversations);
  }
}
