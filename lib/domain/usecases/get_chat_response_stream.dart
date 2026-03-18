import 'package:ai_chatbot/domain/entities/chat_message.dart';
import 'package:ai_chatbot/domain/repositories/chat_repository.dart';

class GetChatResponseStream {
  const GetChatResponseStream(this.repository);

  final ChatRepository repository;

  Stream<String> call(String prompt, List<ChatMessage> history) {
    return repository.streamChatResponse(prompt, history);
  }
}
