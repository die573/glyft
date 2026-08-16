import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:glyft/markdown/domain/markdown_document.dart';
import 'package:glyft/markdown/rendering/blocks/image_block.dart';
import 'package:glyft/markdown/rendering/inline_renderer.dart';
import 'package:glyft/reader/reader_settings.dart';

class MarkdownBlockView extends StatelessWidget {
  const MarkdownBlockView({
    required this.block,
    required this.settings,
    required this.onLinkTap,
    this.documentBasePath,
    this.highlightQuery,
    this.nestingDepth = 0,
    super.key,
  });

  final MarkdownBlock block;
  final ReaderSettings settings;
  final ValueChanged<String> onLinkTap;
  final String? documentBasePath;
  final String? highlightQuery;
  final int nestingDepth;

  @override
  Widget build(BuildContext context) {
    final bodyStyle = Theme.of(context).textTheme.bodyLarge!
        .copyWith(fontSize: settings.fontSize, height: settings.lineHeight);
    final content = switch (block) {
      ParagraphBlock(:final inlines) => _selectable(
        context,
        inlines,
        bodyStyle,
      ),
      HeadingBlock(:final level, :final inlines) => _heading(
        context,
        level,
        inlines,
      ),
      CodeBlock(:final code, :final language) => _CodeBlockView(
        code: code,
        language: language,
        wrap: settings.wrapCode,
      ),
      QuoteBlock(:final blocks) => _quote(context, blocks),
      ListBlock() => _list(context, block as ListBlock),
      HorizontalRuleBlock() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Divider(),
      ),
      TableBlock() => _table(context, block as TableBlock),
      ImageBlock(:final image) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: MarkdownImageView(
          source: image.source,
          alt: image.alt,
          title: image.title,
          documentBasePath: documentBasePath,
        ),
      ),
      UnsupportedBlock(:final text) =>
        text.trim().isEmpty
            ? const SizedBox.shrink()
            : _selectable(context, [TextInline(text)], bodyStyle),
    };
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: content);
  }

  Widget _selectable(
    BuildContext context,
    List<MarkdownInline> inlines,
    TextStyle style,
  ) {
    final renderer = InlineRenderer(
      context: context,
      baseStyle: style,
      onLinkTap: onLinkTap,
      documentBasePath: documentBasePath,
      highlightQuery: highlightQuery,
    );
    return SelectableText.rich(
      TextSpan(style: style, children: renderer.build(inlines)),
    );
  }

  Widget _heading(
    BuildContext context,
    int level,
    List<MarkdownInline> inlines,
  ) {
    final theme = Theme.of(context).textTheme;
    final style =
        switch (level) {
          1 => theme.headlineLarge,
          2 => theme.headlineMedium,
          3 => theme.headlineSmall,
          4 => theme.titleLarge,
          5 => theme.titleMedium,
          _ => theme.titleSmall,
        }!.copyWith(
          height: 1.2,
          fontWeight: level <= 2 ? FontWeight.w700 : FontWeight.w600,
          fontSize: switch (level) {
            1 => settings.fontSize * 2,
            2 => settings.fontSize * 1.65,
            3 => settings.fontSize * 1.4,
            4 => settings.fontSize * 1.2,
            5 => settings.fontSize * 1.08,
            _ => settings.fontSize,
          },
        );
    return Padding(
      padding: EdgeInsets.only(top: level == 1 ? 12 : 8, bottom: 4),
      child: Semantics(
        header: true,
        child: _selectable(context, inlines, style),
      ),
    );
  }

  Widget _quote(BuildContext context, List<MarkdownBlock> blocks) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(left: BorderSide(color: colors.primary, width: 4)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in blocks)
            MarkdownBlockView(
              block: child,
              settings: settings,
              onLinkTap: onLinkTap,
              documentBasePath: documentBasePath,
              highlightQuery: highlightQuery,
              nestingDepth: nestingDepth + 1,
            ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, ListBlock list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < list.items.length; index++)
          _listItem(list, index),
      ],
    );
  }

  Widget _listItem(ListBlock list, int index) {
    final item = list.items[index];
    return Padding(
      padding: EdgeInsets.only(left: nestingDepth == 0 ? 2 : 8, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: item.checked == null ? 28 : 34,
            child: item.checked != null
                ? IgnorePointer(
                    child: Checkbox(
                      value: item.checked,
                      onChanged: (_) {},
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      list.ordered
                          ? (StringBuffer(
                              list.start + index,
                            )..write('.')).toString()
                          : '•',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: settings.fontSize,
                        height: settings.lineHeight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in item.blocks)
                  MarkdownBlockView(
                    block: child,
                    settings: settings,
                    onLinkTap: onLinkTap,
                    documentBasePath: documentBasePath,
                    highlightQuery: highlightQuery,
                    nestingDepth: nestingDepth + 1,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _table(BuildContext context, TableBlock table) {
    final allRows = [table.header, ...table.rows];
    final columnCount = allRows.fold<int>(
      0,
      (largest, row) => row.length > largest ? row.length : largest,
    );
    if (columnCount == 0) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder.all(color: colors.outlineVariant),
        children: [
          for (var rowIndex = 0; rowIndex < allRows.length; rowIndex++)
            TableRow(
              decoration: rowIndex == 0 && table.header.isNotEmpty
                  ? BoxDecoration(color: colors.surfaceContainerHighest)
                  : null,
              children: [
                for (var column = 0; column < columnCount; column++)
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: column >= allRows[rowIndex].length
                        ? const SizedBox.shrink()
                        : _selectable(
                            context,
                            allRows[rowIndex][column],
                            Theme.of(context).textTheme.bodyMedium!.copyWith(
                              fontSize: settings.fontSize * .9,
                              height: settings.lineHeight,
                              fontWeight:
                                  rowIndex == 0 && table.header.isNotEmpty
                                  ? FontWeight.w700
                                  : null,
                            ),
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CodeBlockView extends StatelessWidget {
  const _CodeBlockView({
    required this.code,
    required this.language,
    required this.wrap,
  });

  final String code;
  final String? language;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final codeText = SelectableText(
      code,
      style: TextStyle(
        fontFamily: 'monospace',
        fontSize: 14,
        height: 1.45,
        color: colors.onSurface,
      ),
    );
    return Semantics(
      label: language == null ? 'Code block' : '$language code block',
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      language?.isNotEmpty == true ? language! : 'code',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy code',
                    visualDensity: VisualDensity.compact,
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: code));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Code copied')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_outlined, size: 19),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: wrap
                  ? codeText
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: codeText,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
