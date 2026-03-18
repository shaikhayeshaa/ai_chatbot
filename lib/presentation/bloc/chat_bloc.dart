import 'dart:async';

import 'package:ai_chatbot/core/constants/app_constants.dart';
import 'package:ai_chatbot/domain/entities/chat_conversation.dart';
import 'package:ai_chatbot/domain/entities/chat_message.dart';
import 'package:ai_chatbot/domain/usecases/get_chat_response_stream.dart';
import 'package:ai_chatbot/domain/usecases/get_stored_messages.dart';
import 'package:ai_chatbot/domain/usecases/save_messages.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required GetStoredMessages getStoredMessages,
    required GetChatResponseStream getChatResponseStream,
    required SaveMessages saveMessages,
  }) : _getStoredMessages = getStoredMessages,
       _getChatResponseStream = getChatResponseStream,
       _saveMessages = saveMessages,
       super(const ChatInitial(conversations: [], currentConversationId: '')) {
    on<LoadMessagesEvent>(_onLoadMessages);
    on<SendMessageEvent>(_onSendMessage);
    on<ReceiveStreamChunkEvent>(_onReceiveStreamChunk);
    on<CompleteStreamEvent>(_onCompleteStream);
    on<ChatErrorEvent>(_onChatError);
    on<StartNewChatEvent>(_onStartNewChat);
    on<SelectChatEvent>(_onSelectChat);
    on<DeleteChatEvent>(_onDeleteChat);
  }

  final GetStoredMessages _getStoredMessages;
  final GetChatResponseStream _getChatResponseStream;
  final SaveMessages _saveMessages;

  StreamSubscription<String>? _streamSubscription;
  String? _activeStreamingMessageId;
  String? _activeConversationId;

  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<ChatState> emit,
  ) async {
    try {
      final storedConversations = await _getStoredMessages();
      if (storedConversations.isEmpty) {
        final seededConversation = _createEmptyConversation();
        emit(
          ChatCompleted(
            conversations: [seededConversation],
            currentConversationId: seededConversation.id,
          ),
        );
        await _persistConversations([seededConversation]);
        return;
      }

      final sanitizedConversations = storedConversations
          .map(
            (conversation) => conversation.copyWith(
              messages: conversation.messages
                  .map((message) => message.copyWith(isStreaming: false))
                  .toList(),
            ),
          )
          .toList();

      emit(
        ChatCompleted(
          conversations: sanitizedConversations,
          currentConversationId: sanitizedConversations.first.id,
        ),
      );
    } catch (error) {
      emit(
        ChatError(
          conversations: state.conversations,
          currentConversationId: state.currentConversationId,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onStartNewChat(
    StartNewChatEvent event,
    Emitter<ChatState> emit,
  ) async {
    if (state.isBusy) {
      return;
    }

    final newConversation = _createEmptyConversation();
    final conversations = [newConversation, ...state.conversations];

    emit(
      ChatCompleted(
        conversations: conversations,
        currentConversationId: newConversation.id,
      ),
    );
    await _persistConversations(conversations);
  }

  Future<void> _onSelectChat(
    SelectChatEvent event,
    Emitter<ChatState> emit,
  ) async {
    if (state.isBusy) {
      return;
    }

    emit(
      ChatCompleted(
        conversations: state.conversations,
        currentConversationId: event.conversationId,
      ),
    );
  }

  Future<void> _onDeleteChat(
    DeleteChatEvent event,
    Emitter<ChatState> emit,
  ) async {
    if (state.isBusy) {
      return;
    }

    final remainingConversations = state.conversations
        .where((conversation) => conversation.id != event.conversationId)
        .toList();

    if (remainingConversations.isEmpty) {
      final newConversation = _createEmptyConversation();
      emit(
        ChatCompleted(
          conversations: [newConversation],
          currentConversationId: newConversation.id,
        ),
      );
      await _persistConversations([newConversation]);
      return;
    }

    final nextConversationId =
        state.currentConversationId == event.conversationId
        ? remainingConversations.first.id
        : state.currentConversationId;

    emit(
      ChatCompleted(
        conversations: remainingConversations,
        currentConversationId: nextConversationId,
      ),
    );
    await _persistConversations(remainingConversations);
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    final trimmed = event.message.trim();
    if (trimmed.isEmpty || state.currentConversation == null) {
      return;
    }

    await _streamSubscription?.cancel();

    final now = DateTime.now();
    final userMessage = ChatMessage(
      id: now.microsecondsSinceEpoch.toString(),
      text: trimmed,
      sender: MessageSender.user,
      timestamp: now,
    );
    final assistantMessage = ChatMessage(
      id: '${now.microsecondsSinceEpoch}-ai',
      text: '',
      sender: MessageSender.assistant,
      timestamp: now,
      isStreaming: true,
    );

    _activeStreamingMessageId = assistantMessage.id;
    _activeConversationId = state.currentConversationId;

    final updatedCurrentConversation = state.currentConversation!.copyWith(
      title: _buildConversationTitle(
        currentTitle: state.currentConversation!.title,
        firstUserMessage: trimmed,
      ),
      updatedAt: now,
      messages: [
        ...state.currentConversation!.messages,
        userMessage,
        assistantMessage,
      ],
    );

    final updatedConversations = _replaceConversation(
      updatedCurrentConversation,
    );

    emit(
      ChatLoading(
        conversations: updatedConversations,
        currentConversationId: updatedCurrentConversation.id,
      ),
    );
    await _persistConversations(updatedConversations);

    _streamSubscription =
        _getChatResponseStream(
          trimmed,
          updatedCurrentConversation.messages,
        ).listen(
          (chunk) => add(ReceiveStreamChunkEvent(chunk: chunk)),
          onDone: () => add(const CompleteStreamEvent()),
          onError: (Object error, StackTrace stackTrace) {
            add(ChatErrorEvent(error.toString()));
          },
        );
  }

  Future<void> _onReceiveStreamChunk(
    ReceiveStreamChunkEvent event,
    Emitter<ChatState> emit,
  ) async {
    final conversation = _activeConversation;
    final messageId = _activeStreamingMessageId;
    if (conversation == null || messageId == null) {
      return;
    }

    final updatedConversation = conversation.copyWith(
      updatedAt: DateTime.now(),
      messages: conversation.messages.map((message) {
        if (message.id != messageId) {
          return message;
        }

        return message.copyWith(
          text: '${message.text}${event.chunk}',
          isStreaming: true,
        );
      }).toList(),
    );

    final updatedConversations = _replaceConversation(updatedConversation);
    emit(
      ChatStreaming(
        conversations: updatedConversations,
        currentConversationId: state.currentConversationId,
      ),
    );
    await _persistConversations(updatedConversations);
  }

  Future<void> _onCompleteStream(
    CompleteStreamEvent event,
    Emitter<ChatState> emit,
  ) async {
    final conversation = _activeConversation;
    final messageId = _activeStreamingMessageId;
    if (conversation == null || messageId == null) {
      return;
    }

    final updatedConversation = conversation.copyWith(
      updatedAt: DateTime.now(),
      messages: conversation.messages.map((message) {
        if (message.id != messageId) {
          return message;
        }

        return message.copyWith(isStreaming: false);
      }).toList(),
    );

    _activeStreamingMessageId = null;
    _activeConversationId = null;
    final updatedConversations = _replaceConversation(updatedConversation);

    emit(
      ChatCompleted(
        conversations: updatedConversations,
        currentConversationId: state.currentConversationId,
      ),
    );
    await _persistConversations(updatedConversations);
  }

  Future<void> _onChatError(
    ChatErrorEvent event,
    Emitter<ChatState> emit,
  ) async {
    final conversation = _activeConversation;
    if (conversation == null) {
      emit(
        ChatError(
          conversations: state.conversations,
          currentConversationId: state.currentConversationId,
          errorMessage: event.message,
        ),
      );
      return;
    }

    final updatedConversation = conversation.copyWith(
      updatedAt: DateTime.now(),
      messages: conversation.messages.map((message) {
        if (!message.isStreaming) {
          return message;
        }

        return message.copyWith(
          text: message.text.isEmpty
              ? 'Something went wrong while streaming.'
              : message.text,
          isStreaming: false,
        );
      }).toList(),
    );

    _activeStreamingMessageId = null;
    _activeConversationId = null;
    final updatedConversations = _replaceConversation(updatedConversation);

    emit(
      ChatError(
        conversations: updatedConversations,
        currentConversationId: state.currentConversationId,
        errorMessage: event.message,
      ),
    );
    await _persistConversations(updatedConversations);
  }

  ChatConversation _createEmptyConversation() {
    final now = DateTime.now();
    return ChatConversation(
      id: now.microsecondsSinceEpoch.toString(),
      title: 'New chat',
      updatedAt: now,
      messages: [
        ChatMessage(
          id: '${now.microsecondsSinceEpoch}-intro',
          text: AppConstants.initialAssistantMessage,
          sender: MessageSender.assistant,
          timestamp: now,
        ),
      ],
    );
  }

  String _buildConversationTitle({
    required String currentTitle,
    required String firstUserMessage,
  }) {
    if (currentTitle != 'New chat') {
      return currentTitle;
    }

    final trimmed = firstUserMessage.trim();
    if (trimmed.length <= 32) {
      return trimmed;
    }

    return '${trimmed.substring(0, 32)}...';
  }

  List<ChatConversation> _replaceConversation(
    ChatConversation updatedConversation,
  ) {
    final conversations = state.conversations
        .map(
          (conversation) => conversation.id == updatedConversation.id
              ? updatedConversation
              : conversation,
        )
        .toList();

    conversations.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return conversations;
  }

  ChatConversation? get _activeConversation {
    final targetId = _activeConversationId ?? state.currentConversationId;
    for (final conversation in state.conversations) {
      if (conversation.id == targetId) {
        return conversation;
      }
    }
    return null;
  }

  Future<void> _persistConversations(List<ChatConversation> conversations) {
    final sanitizedConversations = conversations
        .map(
          (conversation) => conversation.copyWith(
            messages: conversation.messages
                .map((message) => message.copyWith(isStreaming: false))
                .toList(),
          ),
        )
        .toList();
    return _saveMessages(sanitizedConversations);
  }

  @override
  Future<void> close() async {
    await _streamSubscription?.cancel();
    return super.close();
  }
}
