import 'package:ai_chatbot/app.dart';
import 'package:ai_chatbot/data/datasources/gemini_remote_data_source.dart';
import 'package:ai_chatbot/data/datasources/local_chat_local_data_source.dart';
import 'package:ai_chatbot/data/repositories/chat_repository_impl.dart';
import 'package:ai_chatbot/domain/usecases/get_chat_response_stream.dart';
import 'package:ai_chatbot/domain/usecases/get_stored_messages.dart';
import 'package:ai_chatbot/domain/usecases/save_messages.dart';
import 'package:ai_chatbot/presentation/bloc/chat_bloc.dart';
import 'package:ai_chatbot/presentation/bloc/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('chat page renders chat layout controls', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final localDataSource = LocalChatLocalDataSource(preferences);
    final repository = ChatRepositoryImpl(
      localDataSource: localDataSource,
      remoteDataSource: GeminiRemoteDataSource(),
    );

    await tester.pumpWidget(
      MyApp(
        chatBloc: ChatBloc(
          getStoredMessages: GetStoredMessages(repository),
          getChatResponseStream: GetChatResponseStream(repository),
          saveMessages: SaveMessages(repository),
        )..add(const LoadMessagesEvent()),
        themeCubit: ThemeCubit(localDataSource)..loadTheme(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('New chat'), findsWidgets);
    expect(find.text('Send a message...'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
  });
}
