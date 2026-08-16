import 'dart:convert';

import 'package:glyft/documents/domain/document_reference.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecentDocumentsStore {
  static const _recentsKey = 'recent_documents_v1';
  static const _positionsKey = 'reading_positions_v1';
  static const maxItems = 10;

  Future<List<DocumentReference>> loadRecents() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_recentsKey);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw) as List<Object?>;
      return [
        for (final item in decoded)
          if (item is Map<String, Object?>)
            DocumentReference.fromJson(item)
          else if (item is Map)
            DocumentReference.fromJson(Map<String, Object?>.from(item)),
      ];
    } on Object {
      return const [];
    }
  }

  Future<List<DocumentReference>> remember(DocumentReference reference) async {
    final existing = await loadRecents();
    final updated = [
      reference.copyWith(lastOpened: DateTime.now()),
      ...existing.where((item) => item.identity != reference.identity),
    ].take(maxItems).toList(growable: false);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _recentsKey,
      jsonEncode(updated.map((item) => item.toJson()).toList()),
    );
    return updated;
  }

  Future<void> remove(String identity) async {
    final updated = (await loadRecents())
        .where((item) => item.identity != identity)
        .toList(growable: false);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _recentsKey,
      jsonEncode(updated.map((item) => item.toJson()).toList()),
    );
  }

  Future<int?> loadPosition(String identity) async {
    final positions = await _loadPositions();
    return positions[identity];
  }

  Future<void> savePosition(String identity, int blockIndex) async {
    final positions = await _loadPositions();
    positions[identity] = blockIndex;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_positionsKey, jsonEncode(positions));
  }

  Future<Map<String, int>> _loadPositions() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_positionsKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      return decoded.map((key, value) => MapEntry(key, (value as num).toInt()));
    } on Object {
      return {};
    }
  }
}
