import 'package:ai_chatbot/core/constants/app_constants.dart';
import 'package:ai_chatbot/presentation/bloc/chat_bloc.dart';
import 'package:ai_chatbot/presentation/bloc/theme_cubit.dart';
import 'package:ai_chatbot/presentation/widgets/chat_input_bar.dart';
import 'package:ai_chatbot/presentation/widgets/chat_message_bubble.dart';
import 'package:ai_chatbot/presentation/widgets/chat_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: isDarkMode ? Colors.black : Colors.white,
      statusBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDarkMode ? Brightness.dark : Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        drawer: BlocBuilder<ChatBloc, ChatState>(
          builder: (context, state) {
            return ChatSidebar(
              conversations: state.conversations,
              currentConversationId: state.currentConversationId,
              onNewChat: () {
                context.read<ChatBloc>().add(const StartNewChatEvent());
                Navigator.of(context).maybePop();
              },
              onSelectChat: (conversationId) {
                context.read<ChatBloc>().add(SelectChatEvent(conversationId));
                Navigator.of(context).maybePop();
              },
              onDeleteChat: (conversationId) {
                context.read<ChatBloc>().add(DeleteChatEvent(conversationId));
              },
              onClose: () => Navigator.of(context).maybePop(),
              isDrawer: true,
            );
          },
        ),
        body: SafeArea(
          child: BlocConsumer<ChatBloc, ChatState>(
            listener: (context, state) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!_scrollController.hasClients) {
                  return;
                }

                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent + 120,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                );
              });

              if (state is ChatError && state.errorMessage != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
              }
            },
            builder: (context, state) {
              final isDesktop = MediaQuery.sizeOf(context).width >= 920;

              return Row(
                children: [
                  if (isDesktop)
                    ChatSidebar(
                      conversations: state.conversations,
                      currentConversationId: state.currentConversationId,
                      onNewChat: () => context.read<ChatBloc>().add(
                        const StartNewChatEvent(),
                      ),
                      onSelectChat: (conversationId) => context
                          .read<ChatBloc>()
                          .add(SelectChatEvent(conversationId)),
                      onDeleteChat: (conversationId) => context
                          .read<ChatBloc>()
                          .add(DeleteChatEvent(conversationId)),
                      onClose: () {},
                      isDrawer: false,
                    ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.surface,
                            theme.scaffoldBackgroundColor,
                            theme.colorScheme.surfaceContainerLowest,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Column(
                        children: [
                          _ChatHeader(
                            showMenuButton: !isDesktop,
                            title:
                                state.currentConversation?.title ??
                                AppConstants.appTitle,
                          ),
                          Expanded(
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                              itemCount: state.messages.length,
                              itemBuilder: (context, index) {
                                final message = state.messages[index];
                                return ChatMessageBubble(message: message);
                              },
                            ),
                          ),
                          if (state.isBusy)
                            const LinearProgressIndicator(minHeight: 2),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                            child: ChatInputBar(
                              controller: _controller,
                              isBusy: state.isBusy,
                              onSend: () => _sendMessage(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _sendMessage(BuildContext context) {
    final text = _controller.text;
    if (text.trim().isEmpty) {
      return;
    }

    context.read<ChatBloc>().add(SendMessageEvent(text));
    _controller.clear();
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.showMenuButton, required this.title});

  final bool showMenuButton;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.86),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        child: Row(
          children: [
            if (showMenuButton)
              Builder(
                builder: (context) {
                  return IconButton(
                    tooltip: 'Open chats',
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(Icons.menu_rounded),
                  );
                },
              ),
            if (showMenuButton) const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'New chat',
              onPressed: () =>
                  context.read<ChatBloc>().add(const StartNewChatEvent()),
              icon: const Icon(Icons.edit_square),
            ),
            IconButton(
              tooltip: 'Toggle theme',
              onPressed: () => context.read<ThemeCubit>().toggleTheme(),
              icon: BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, mode) {
                  return Icon(
                    mode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
