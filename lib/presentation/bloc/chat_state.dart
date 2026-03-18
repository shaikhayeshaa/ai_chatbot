part of 'chat_bloc.dart';

sealed class ChatState extends Equatable {
  const ChatState({
    required this.conversations,
    required this.currentConversationId,
    this.errorMessage,
  });

  final List<ChatConversation> conversations;
  final String currentConversationId;
  final String? errorMessage;

  ChatConversation? get currentConversation {
    for (final conversation in conversations) {
      if (conversation.id == currentConversationId) {
        return conversation;
      }
    }
    return conversations.isEmpty ? null : conversations.first;
  }

  List<ChatMessage> get messages => currentConversation?.messages ?? [];

  bool get isBusy => this is ChatLoading || this is ChatStreaming;

  @override
  List<Object?> get props => [
    conversations,
    currentConversationId,
    errorMessage,
  ];
}

class ChatInitial extends ChatState {
  const ChatInitial({
    required super.conversations,
    required super.currentConversationId,
  });
}

class ChatLoading extends ChatState {
  const ChatLoading({
    required super.conversations,
    required super.currentConversationId,
  });
}

class ChatStreaming extends ChatState {
  const ChatStreaming({
    required super.conversations,
    required super.currentConversationId,
  });
}

class ChatCompleted extends ChatState {
  const ChatCompleted({
    required super.conversations,
    required super.currentConversationId,
  });
}

class ChatError extends ChatState {
  const ChatError({
    required super.conversations,
    required super.currentConversationId,
    required String super.errorMessage,
  });
}
