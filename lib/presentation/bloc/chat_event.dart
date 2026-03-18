part of 'chat_bloc.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class LoadMessagesEvent extends ChatEvent {
  const LoadMessagesEvent();
}

class SendMessageEvent extends ChatEvent {
  const SendMessageEvent(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ReceiveStreamChunkEvent extends ChatEvent {
  const ReceiveStreamChunkEvent({required this.chunk});

  final String chunk;

  @override
  List<Object?> get props => [chunk];
}

class CompleteStreamEvent extends ChatEvent {
  const CompleteStreamEvent();
}

class ChatErrorEvent extends ChatEvent {
  const ChatErrorEvent(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class StartNewChatEvent extends ChatEvent {
  const StartNewChatEvent();
}

class SelectChatEvent extends ChatEvent {
  const SelectChatEvent(this.conversationId);

  final String conversationId;

  @override
  List<Object?> get props => [conversationId];
}

class DeleteChatEvent extends ChatEvent {
  const DeleteChatEvent(this.conversationId);

  final String conversationId;

  @override
  List<Object?> get props => [conversationId];
}
