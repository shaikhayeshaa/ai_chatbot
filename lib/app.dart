import 'package:ai_chatbot/core/theme/app_theme.dart';
import 'package:ai_chatbot/presentation/bloc/chat_bloc.dart';
import 'package:ai_chatbot/presentation/bloc/theme_cubit.dart';
import 'package:ai_chatbot/presentation/pages/chat_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.chatBloc, required this.themeCubit});

  final ChatBloc chatBloc;
  final ThemeCubit themeCubit;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ChatBloc>.value(value: chatBloc),
        BlocProvider<ThemeCubit>.value(value: themeCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'AI Chatbot',
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const ChatPage(),
          );
        },
      ),
    );
  }
}
