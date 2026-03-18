import 'package:ai_chatbot/data/datasources/local_chat_local_data_source.dart';
import 'package:ai_chatbot/domain/repositories/chat_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._localDataSource) : super(ThemeMode.system);

  final LocalChatLocalDataSource _localDataSource;

  Future<void> loadTheme() async {
    final preference = await _localDataSource.getThemeMode();
    emit(_mapPreferenceToThemeMode(preference));
  }

  Future<void> toggleTheme() async {
    final nextMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(nextMode);
    await _localDataSource.saveThemeMode(_mapThemeModeToPreference(nextMode));
  }

  ThemeMode _mapPreferenceToThemeMode(ThemeModePreference preference) {
    switch (preference) {
      case ThemeModePreference.light:
        return ThemeMode.light;
      case ThemeModePreference.dark:
        return ThemeMode.dark;
      case ThemeModePreference.system:
        return ThemeMode.system;
    }
  }

  ThemeModePreference _mapThemeModeToPreference(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return ThemeModePreference.light;
      case ThemeMode.dark:
        return ThemeModePreference.dark;
      case ThemeMode.system:
        return ThemeModePreference.system;
    }
  }
}
