import 'package:flutter_test/flutter_test.dart';
import 'package:glyft/documents/domain/document_type.dart';

void main() {
  group('DocumentType', () {
    test('accepts both Markdown extensions case-insensitively', () {
      expect(DocumentType.fromFileName('guide.md'), DocumentType.markdown);
      expect(
        DocumentType.fromFileName('README.MARKDOWN'),
        DocumentType.markdown,
      );
    });

    test('rejects similar and unrelated extensions', () {
      expect(DocumentType.fromFileName('guide.md.txt'), isNull);
      expect(DocumentType.fromFileName('notes.txt'), isNull);
      expect(DocumentType.fromFileName('markdown'), isNull);
    });
  });
}
