import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyft/documents/domain/document_reference.dart';
import 'package:glyft/documents/domain/document_type.dart';
import 'package:glyft/documents/infrastructure/recent_documents_store.dart';
import 'package:glyft/reader/reader_settings.dart';
import 'package:glyft/settings/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('recents are deduplicated, newest first, and capped', () async {
    final store = RecentDocumentsStore();
    for (var index = 0; index < 12; index++) {
      await store.remember(
        DocumentReference(
          displayName: 'doc-$index.md',
          identity: 'doc-$index',
          path: '/doc-$index.md',
          type: DocumentType.markdown,
        ),
      );
    }

    final capped = await store.loadRecents();
    expect(capped, hasLength(RecentDocumentsStore.maxItems));
    expect(capped.first.identity, 'doc-11');
    expect(capped.last.identity, 'doc-2');

    await store.remember(capped.last);
    final reordered = await store.loadRecents();
    expect(reordered.first.identity, 'doc-2');
    expect(reordered.where((item) => item.identity == 'doc-2'), hasLength(1));
  });

  test('reading position round-trips per document', () async {
    final store = RecentDocumentsStore();
    await store.savePosition('one', 73);
    await store.savePosition('two', 4);

    expect(await store.loadPosition('one'), 73);
    expect(await store.loadPosition('two'), 4);
    expect(await store.loadPosition('missing'), isNull);
  });

  test('settings store persists reader preferences', () async {
    const settings = ReaderSettings(
      themeMode: ThemeMode.dark,
      fontSize: 22,
      lineHeight: 1.7,
      horizontalPadding: 28,
      wrapCode: true,
    );
    final store = SettingsStore();
    await store.save(settings);

    final loaded = await store.load();
    expect(loaded.themeMode, ThemeMode.dark);
    expect(loaded.fontSize, 22);
    expect(loaded.lineHeight, 1.7);
    expect(loaded.horizontalPadding, 28);
    expect(loaded.wrapCode, isTrue);
  });
}
