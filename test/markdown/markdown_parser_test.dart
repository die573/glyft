import 'package:flutter_test/flutter_test.dart';
import 'package:glyft/markdown/domain/markdown_document.dart';
import 'package:glyft/markdown/parser/markdown_parser.dart';

void main() {
  const parser = MarkdownParser();

  test('adapts representative GFM into the internal document model', () {
    final document = parser.parse('''
# Title

Text with **bold**, *italic*, ~~strike~~, `code`, and [link](https://example.com).

> quoted

1. first
2. second
   - nested

- [x] done
- [ ] todo

---

```dart
final answer = 42;
```

| A | B |
| - | - |
| 1 | 2 |

![alt](image.png)
''');

    expect(document.blocks.whereType<HeadingBlock>(), hasLength(1));
    expect(document.blocks.whereType<ParagraphBlock>(), isNotEmpty);
    expect(document.blocks.whereType<QuoteBlock>(), hasLength(1));
    expect(
      document.blocks.whereType<ListBlock>().length,
      greaterThanOrEqualTo(2),
    );
    expect(document.blocks.whereType<HorizontalRuleBlock>(), hasLength(1));
    expect(document.blocks.whereType<CodeBlock>().single.language, 'dart');
    expect(document.blocks.whereType<TableBlock>(), hasLength(1));
    expect(document.blocks.whereType<ImageBlock>(), hasLength(1));

    final paragraph = document.blocks.whereType<ParagraphBlock>().first;
    expect(paragraph.inlines.whereType<StrongInline>(), hasLength(1));
    expect(paragraph.inlines.whereType<EmphasisInline>(), hasLength(1));
    expect(paragraph.inlines.whereType<StrikethroughInline>(), hasLength(1));
    expect(paragraph.inlines.whereType<CodeInline>(), hasLength(1));
    expect(paragraph.inlines.whereType<LinkInline>(), hasLength(1));

    final taskList = document.blocks.whereType<ListBlock>().firstWhere(
      (list) => list.items.any((item) => item.checked != null),
    );
    expect(taskList.items.map((item) => item.checked), [true, false]);
  });

  test('extracts TOC entries and creates unique duplicate anchors', () {
    final document = parser.parse('''
# Same
## Same
Same
----
''');

    expect(document.headings.map((heading) => heading.level), [1, 2, 2]);
    expect(document.headings.map((heading) => heading.blockIndex), [0, 1, 2]);
    expect(
      document.headings.map((heading) => heading.anchor).toSet(),
      hasLength(3),
    );
    expect(document.headings.first.anchor, 'same');
  });

  test('preserves source and degrades unknown inline HTML safely', () {
    const source = 'Before <custom-tag>content</custom-tag> after';
    final document = parser.parse(source);

    expect(document.source, source);
    expect(document.plainText, contains('content'));
  });

  test('handles empty input', () {
    final document = parser.parse('');
    expect(document.blocks, isEmpty);
    expect(document.headings, isEmpty);
  });

  test('parses ten thousand paragraphs without changing the model shape', () {
    final source = List.generate(
      10000,
      (index) => 'Paragraph $index with **strong text**.',
    ).join('\n\n');
    final document = parser.parse(source);

    expect(document.blocks, hasLength(10000));
    expect(document.blocks.first, isA<ParagraphBlock>());
    expect(document.blocks.last.plainText, contains('9999'));
  });
}
