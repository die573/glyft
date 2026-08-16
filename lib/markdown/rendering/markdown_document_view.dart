import 'package:flutter/material.dart';
import 'package:glyft/markdown/domain/markdown_document.dart';
import 'package:glyft/markdown/rendering/blocks/markdown_block_view.dart';
import 'package:glyft/reader/reader_settings.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class MarkdownDocumentView extends StatelessWidget {
  const MarkdownDocumentView({
    required this.document,
    required this.settings,
    required this.onLinkTap,
    required this.itemScrollController,
    required this.itemPositionsListener,
    this.documentBasePath,
    this.highlightQuery,
    this.highlightBlockIndex,
    this.initialBlockIndex = 0,
    super.key,
  });

  final MarkdownDocument document;
  final ReaderSettings settings;
  final ValueChanged<String> onLinkTap;
  final String? documentBasePath;
  final String? highlightQuery;
  final int? highlightBlockIndex;
  final int initialBlockIndex;
  final ItemScrollController itemScrollController;
  final ItemPositionsListener itemPositionsListener;

  @override
  Widget build(BuildContext context) {
    if (document.blocks.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'This Markdown document is empty.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ScrollablePositionedList.builder(
      itemCount: document.blocks.length,
      initialScrollIndex: initialBlockIndex.clamp(
        0,
        document.blocks.length - 1,
      ),
      itemScrollController: itemScrollController,
      itemPositionsListener: itemPositionsListener,
      padding: EdgeInsets.fromLTRB(
        settings.horizontalPadding,
        12,
        settings.horizontalPadding,
        72,
      ),
      itemBuilder: (context, index) => RepaintBoundary(
        child: MarkdownBlockView(
          key: ValueKey('markdown-block-$index'),
          block: document.blocks[index],
          settings: settings,
          onLinkTap: onLinkTap,
          documentBasePath: documentBasePath,
          highlightQuery:
              highlightBlockIndex == null || highlightBlockIndex == index
              ? highlightQuery
              : null,
        ),
      ),
    );
  }
}
