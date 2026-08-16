import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyft/documents/domain/document_reference.dart';
import 'package:glyft/documents/domain/document_type.dart';
import 'package:glyft/reader/reader_settings.dart';

void main() {
  test('document reference serializes all reopen metadata', () {
    final opened = DateTime.utc(2026, 8, 16, 12, 30);
    final reference = DocumentReference(
      displayName: 'guide.md',
      identity: '/docs/guide.md',
      path: '/docs/guide.md',
      type: DocumentType.markdown,
      lastOpened: opened,
    );

    final restored = DocumentReference.fromJson(reference.toJson());
    expect(restored.displayName, reference.displayName);
    expect(restored.identity, reference.identity);
    expect(restored.path, reference.path);
    expect(restored.type, DocumentType.markdown);
    expect(restored.lastOpened, opened);
  });

  test('reader settings serialize and tolerate missing values', () {
    const settings = ReaderSettings(
      themeMode: ThemeMode.dark,
      fontSize: 21,
      lineHeight: 1.8,
      horizontalPadding: 32,
      wrapCode: true,
    );

    final restored = ReaderSettings.fromJson(settings.toJson());
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.fontSize, 21);
    expect(restored.lineHeight, 1.8);
    expect(restored.horizontalPadding, 32);
    expect(restored.wrapCode, isTrue);

    expect(ReaderSettings.fromJson(const {}).themeMode, ThemeMode.system);
  });
}
