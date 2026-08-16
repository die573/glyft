import 'dart:convert';

import 'package:glyft/reader/reader_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  static const _key = 'reader_settings_v1';

  Future<ReaderSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return const ReaderSettings();
    try {
      return ReaderSettings.fromJson(
        Map<String, Object?>.from(jsonDecode(raw) as Map),
      );
    } on Object {
      return const ReaderSettings();
    }
  }

  Future<void> save(ReaderSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(settings.toJson()));
  }
}
