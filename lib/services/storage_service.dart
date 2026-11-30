import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/character.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ---- Age gate ----
  static bool get ageVerified => _prefs.getBool('age_verified') ?? false;
  static Future<void> setAgeVerified() => _prefs.setBool('age_verified', true);

  // ---- Chat history ----
  static List<ChatMessage> loadChat(String characterId) {
    final raw = _prefs.getString('chat_$characterId');
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveChat(String characterId, List<ChatMessage> msgs) {
    final trimmed = msgs.length > AppConfig.maxSavedMessages
        ? msgs.sublist(msgs.length - AppConfig.maxSavedMessages)
        : msgs;
    return _prefs.setString(
        'chat_$characterId', jsonEncode(trimmed.map((m) => m.toJson()).toList()));
  }

  static Future<void> clearChat(String characterId) =>
      _prefs.remove('chat_$characterId');

  // ---- Reports ----
  /// Abhi reports phone mein save hoti hain. Live app ke liye inhein apne
  /// server / Firebase par bhejein taa ke aap review kar sakein.
  static Future<void> saveReport({
    required String characterId,
    required String message,
    required String reason,
  }) async {
    final list = _prefs.getStringList('reports') ?? [];
    list.add(jsonEncode({
      'character': characterId,
      'message': message,
      'reason': reason,
      'ts': DateTime.now().toIso8601String(),
    }));
    await _prefs.setStringList('reports', list);
  }
}
