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
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final localDataSource = LocalChatLocalDataSource(preferences);
  final remoteDataSource = GeminiRemoteDataSource();
  final repository = ChatRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
  );

  runApp(
    MyApp(
      chatBloc: ChatBloc(
        getStoredMessages: GetStoredMessages(repository),
        getChatResponseStream: GetChatResponseStream(repository),
        saveMessages: SaveMessages(repository),
      )..add(const LoadMessagesEvent()),
      themeCubit: ThemeCubit(localDataSource)..loadTheme(),
    ),
  );
}
