import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyft/markdown/parser/markdown_parser.dart';
import 'package:glyft/markdown/rendering/blocks/markdown_block_view.dart';
import 'package:glyft/markdown/rendering/markdown_document_view.dart';
import 'package:glyft/reader/reader_settings.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

void main() {
  testWidgets('large documents instantiate only viewport blocks', (
    tester,
  ) async {
    final source = List.generate(
      5000,
      (index) => 'Paragraph $index.',
    ).join('\n\n');
    final document = const MarkdownParser().parse(source);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownDocumentView(
            document: document,
            settings: const ReaderSettings(),
            onLinkTap: (_) {},
            itemScrollController: ItemScrollController(),
            itemPositionsListener: ItemPositionsListener.create(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final liveBlocks = find.byType(MarkdownBlockView).evaluate().length;
    expect(document.blocks, hasLength(5000));
    expect(liveBlocks, lessThan(50));
    expect(find.byKey(const ValueKey('markdown-block-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('markdown-block-4999')), findsNothing);
  });
}
