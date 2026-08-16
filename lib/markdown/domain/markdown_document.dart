sealed class MarkdownInline {
  const MarkdownInline();

  String get plainText;
}

final class TextInline extends MarkdownInline {
  const TextInline(this.text);

  final String text;

  @override
  String get plainText => text;
}

sealed class InlineContainer extends MarkdownInline {
  const InlineContainer(this.children);

  final List<MarkdownInline> children;

  @override
  String get plainText => children.map((child) => child.plainText).join();
}

final class EmphasisInline extends InlineContainer {
  const EmphasisInline(super.children);
}

final class StrongInline extends InlineContainer {
  const StrongInline(super.children);
}

final class StrikethroughInline extends InlineContainer {
  const StrikethroughInline(super.children);
}

final class CodeInline extends MarkdownInline {
  const CodeInline(this.code);

  final String code;

  @override
  String get plainText => code;
}

final class LinkInline extends InlineContainer {
  const LinkInline({
    required this.destination,
    required List<MarkdownInline> children,
    this.title,
  }) : super(children);

  final String destination;
  final String? title;
}

final class ImageInline extends MarkdownInline {
  const ImageInline({required this.source, required this.alt, this.title});

  final String source;
  final String alt;
  final String? title;

  @override
  String get plainText => alt;
}

final class LineBreakInline extends MarkdownInline {
  const LineBreakInline({required this.hard});

  final bool hard;

  @override
  String get plainText => '\n';
}

final class TaskMarkerInline extends MarkdownInline {
  const TaskMarkerInline(this.checked);

  final bool checked;

  @override
  String get plainText => checked ? '[x] ' : '[ ] ';
}

sealed class MarkdownBlock {
  const MarkdownBlock();

  String get plainText;
}

final class ParagraphBlock extends MarkdownBlock {
  const ParagraphBlock(this.inlines);

  final List<MarkdownInline> inlines;

  @override
  String get plainText => inlines.map((inline) => inline.plainText).join();
}

final class HeadingBlock extends MarkdownBlock {
  const HeadingBlock({
    required this.level,
    required this.inlines,
    required this.anchor,
  });

  final int level;
  final List<MarkdownInline> inlines;
  final String anchor;

  @override
  String get plainText => inlines.map((inline) => inline.plainText).join();
}

final class CodeBlock extends MarkdownBlock {
  const CodeBlock({required this.code, this.language});

  final String code;
  final String? language;

  @override
  String get plainText => code;
}

final class QuoteBlock extends MarkdownBlock {
  const QuoteBlock(this.blocks);

  final List<MarkdownBlock> blocks;

  @override
  String get plainText => blocks.map((block) => block.plainText).join('\n');
}

final class MarkdownListItem {
  const MarkdownListItem({required this.blocks, this.checked});

  final List<MarkdownBlock> blocks;
  final bool? checked;

  String get plainText => blocks.map((block) => block.plainText).join('\n');
}

final class ListBlock extends MarkdownBlock {
  const ListBlock({required this.ordered, required this.items, this.start = 1});

  final bool ordered;
  final int start;
  final List<MarkdownListItem> items;

  @override
  String get plainText => items.map((item) => item.plainText).join('\n');
}

final class HorizontalRuleBlock extends MarkdownBlock {
  const HorizontalRuleBlock();

  @override
  String get plainText => '';
}

final class TableBlock extends MarkdownBlock {
  const TableBlock({required this.header, required this.rows});

  final List<List<MarkdownInline>> header;
  final List<List<List<MarkdownInline>>> rows;

  @override
  String get plainText {
    final allRows = <List<List<MarkdownInline>>>[header, ...rows];
    return allRows
        .map(
          (row) => row
              .map((cell) => cell.map((inline) => inline.plainText).join())
              .join('\t'),
        )
        .join('\n');
  }
}

final class ImageBlock extends MarkdownBlock {
  const ImageBlock(this.image);

  final ImageInline image;

  @override
  String get plainText => image.plainText;
}

final class UnsupportedBlock extends MarkdownBlock {
  const UnsupportedBlock({required this.tag, required this.text});

  final String tag;
  final String text;

  @override
  String get plainText => text;
}

final class HeadingIndexEntry {
  const HeadingIndexEntry({
    required this.level,
    required this.text,
    required this.blockIndex,
    required this.anchor,
  });

  final int level;
  final String text;
  final int blockIndex;
  final String anchor;
}

final class MarkdownDocument {
  MarkdownDocument({required this.source, required this.blocks})
    : headings = [
        for (var index = 0; index < blocks.length; index++)
          if (blocks[index] case final HeadingBlock heading)
            HeadingIndexEntry(
              level: heading.level,
              text: heading.plainText,
              blockIndex: index,
              anchor: heading.anchor,
            ),
      ];

  final String source;
  final List<MarkdownBlock> blocks;
  final List<HeadingIndexEntry> headings;

  String get plainText => blocks.map((block) => block.plainText).join('\n\n');
}
