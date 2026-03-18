import 'package:ai_chatbot/core/constants/app_constants.dart';
import 'package:ai_chatbot/data/models/chat_conversation_model.dart';
import 'package:ai_chatbot/domain/entities/chat_conversation.dart';
import 'package:ai_chatbot/domain/repositories/chat_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalChatLocalDataSource {
  const LocalChatLocalDataSource(this.preferences);

  final SharedPreferences preferences;

  Future<List<ChatConversation>> getStoredConversations() async {
    final raw = preferences.getString(AppConstants.chatStorageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    return ChatConversationModel.decodeList(raw);
  }

  Future<void> saveConversations(List<ChatConversation> conversations) async {
    await preferences.setString(
      AppConstants.chatStorageKey,
      ChatConversationModel.encodeList(conversations),
    );
  }

  Future<ThemeModePreference> getThemeMode() async {
    final value = preferences.getString(AppConstants.themeStorageKey);
    if (value == null) {
      return ThemeModePreference.system;
    }

    return ThemeModePreference.values.byName(value);
  }

  Future<void> saveThemeMode(ThemeModePreference preference) async {
    await preferences.setString(AppConstants.themeStorageKey, preference.name);
  }
}
