import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyft/markdown/domain/markdown_document.dart';
import 'package:glyft/markdown/parser/markdown_parser.dart';
import 'package:glyft/markdown/rendering/blocks/markdown_block_view.dart';
import 'package:glyft/reader/reader_settings.dart';

void main() {
  const parser = MarkdownParser();
  const settings = ReaderSettings();

  Widget host(MarkdownBlock block) => MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: MarkdownBlockView(
          block: block,
          settings: settings,
          onLinkTap: (_) {},
        ),
      ),
    ),
  );

  testWidgets('renders nested inline formatting and headings', (tester) async {
    final document = parser.parse(
      '# Heading\n\nA **strong and *nested*** paragraph with `code`.',
    );

    await tester.pumpWidget(host(document.blocks[0]));
    expect(find.textContaining('Heading'), findsOneWidget);

    await tester.pumpWidget(host(document.blocks[1]));
    expect(find.textContaining('strong and nested'), findsOneWidget);
    expect(find.textContaining('code'), findsOneWidget);
  });

  testWidgets('renders lists, quotes, code copy, and tables', (tester) async {
    final document = parser.parse('''
> quote

- item
- [x] task

```dart
print('copied');
```

| A | B |
| - | - |
| 1 | 2 |
''');

    for (final block in document.blocks) {
      await tester.pumpWidget(host(block));
      await tester.pump();
    }

    final code = document.blocks.whereType<CodeBlock>().single;
    MethodCall? clipboardCall;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') clipboardCall = call;
          return null;
        });
    await tester.pumpWidget(host(code));
    expect(find.byTooltip('Copy code'), findsOneWidget);
    await tester.tap(find.byTooltip('Copy code'));
    await tester.pump();
    expect(clipboardCall?.method, 'Clipboard.setData');
    expect(clipboardCall?.arguments, {'text': code.code});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);

    final table = document.blocks.whereType<TableBlock>().single;
    await tester.pumpWidget(host(table));
    expect(find.textContaining('A'), findsOneWidget);
    expect(find.textContaining('2'), findsOneWidget);
  });

  testWidgets('missing image produces a readable placeholder', (tester) async {
    final image = parser.parse('![Diagram](missing.png)').blocks.single;
    await tester.pumpWidget(host(image));

    expect(find.text('Local image location is unavailable'), findsOneWidget);
  });

  testWidgets('unknown blocks render fallback text without crashing', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const UnsupportedBlock(tag: 'custom', text: 'fallback')),
    );

    expect(find.text('fallback'), findsOneWidget);
  });
}
