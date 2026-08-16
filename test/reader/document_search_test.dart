import 'package:flutter_test/flutter_test.dart';
import 'package:glyft/markdown/parser/markdown_parser.dart';
import 'package:glyft/reader/search/document_search.dart';

void main() {
  const parser = MarkdownParser();

  test('search is case-insensitive and returns every containing block', () {
    final document = parser.parse('''
# Flutter

Flutter is portable. flutter is productive.

```text
FLUTTER in code
```
''');

    final matches = DocumentSearch.find(document, 'flutter');
    expect(matches, hasLength(4));
    expect(matches.map((match) => match.blockIndex).toSet(), {0, 1, 2});
  });

  test('search can exclude code and empty queries return nothing', () {
    final document = parser.parse('Text\n\n```\nText\n```');

    expect(
      DocumentSearch.find(document, 'text', includeCode: false),
      hasLength(1),
    );
    expect(DocumentSearch.find(document, '  '), isEmpty);
  });
}
