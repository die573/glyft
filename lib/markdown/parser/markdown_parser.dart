import 'package:glyft/markdown/domain/markdown_document.dart';
import 'package:glyft/markdown/parser/markdown_parse_failure.dart';
import 'package:markdown/markdown.dart' as md;

class MarkdownParser {
  const MarkdownParser();

  MarkdownDocument parse(String source) {
    try {
      final nodes = md.Document(extensionSet: md.ExtensionSet.gitHubWeb)
          .parse(source);
      return _MarkdownAstAdapter(source).adapt(nodes);
    } on Object catch (error) {
      throw MarkdownParseFailure(
        'This document could not be parsed as Markdown.',
        error,
      );
    }
  }
}

class _MarkdownAstAdapter {
  _MarkdownAstAdapter(this.source);

  final String source;
  final Map<String, int> _anchors = {};

  MarkdownDocument adapt(List<md.Node> nodes) {
    final blocks = nodes.expand(_adaptBlock).toList(growable: false);
    return MarkdownDocument(source: source, blocks: blocks);
  }

  Iterable<MarkdownBlock> _adaptBlock(md.Node node) sync* {
    if (node is md.Text) {
      if (node.text.trim().isNotEmpty) {
        yield UnsupportedBlock(tag: 'text', text: node.text);
      }
      return;
    }
    if (node is! md.Element) {
      yield UnsupportedBlock(tag: 'unknown', text: node.textContent);
      return;
    }

    final tag = node.tag;
    if (RegExp(r'^h[1-6]$').hasMatch(tag)) {
      final level = int.parse(tag.substring(1));
      final inlines = _adaptInlines(node.children);
      final preferred = node.generatedId ?? node.attributes['id'];
      yield HeadingBlock(
        level: level,
        inlines: inlines,
        anchor: _uniqueAnchor(preferred ?? _slug(node.textContent)),
      );
      return;
    }

    switch (tag) {
      case 'p':
        final inlines = _adaptInlines(node.children);
        if (inlines.length == 1 && inlines.single is ImageInline) {
          yield ImageBlock(inlines.single as ImageInline);
        } else {
          yield ParagraphBlock(inlines);
        }
      case 'pre':
        final child = node.children?.firstOrNull;
        final codeElement = child is md.Element && child.tag == 'code'
            ? child
            : null;
        final languageClass = codeElement?.attributes['class'];
        yield CodeBlock(
          code: codeElement?.textContent ?? node.textContent,
          language: languageClass?.startsWith('language-') == true
              ? languageClass!.substring('language-'.length)
              : null,
        );
      case 'blockquote':
        yield QuoteBlock(_adaptBlocks(node.children));
      case 'ul':
      case 'ol':
        yield _adaptList(node);
      case 'hr':
        yield const HorizontalRuleBlock();
      case 'table':
        yield _adaptTable(node);
      case 'img':
        yield ImageBlock(_adaptImage(node));
      default:
        final nestedBlocks = _adaptBlocks(node.children);
        if (nestedBlocks.isNotEmpty) {
          yield* nestedBlocks;
        } else if (node.textContent.trim().isNotEmpty) {
          yield UnsupportedBlock(tag: tag, text: node.textContent);
        }
    }
  }

  List<MarkdownBlock> _adaptBlocks(List<md.Node>? nodes) =>
      (nodes ?? const <md.Node>[]).expand(_adaptBlock).toList(growable: false);

  List<MarkdownInline> _adaptInlines(List<md.Node>? nodes) => [
    for (final node in nodes ?? const <md.Node>[]) ..._adaptInline(node),
  ];

  Iterable<MarkdownInline> _adaptInline(md.Node node) sync* {
    if (node is md.Text) {
      yield TextInline(node.text);
      return;
    }
    if (node is! md.Element) {
      if (node.textContent.isNotEmpty) yield TextInline(node.textContent);
      return;
    }

    final children = _adaptInlines(node.children);
    switch (node.tag) {
      case 'em':
        yield EmphasisInline(children);
      case 'strong':
        yield StrongInline(children);
      case 'del':
        yield StrikethroughInline(children);
      case 'code':
        yield CodeInline(node.textContent);
      case 'a':
        yield LinkInline(
          destination: node.attributes['href'] ?? '',
          title: node.attributes['title'],
          children: children,
        );
      case 'img':
        yield _adaptImage(node);
      case 'br':
        yield const LineBreakInline(hard: true);
      case 'input':
        yield TaskMarkerInline(node.attributes['checked'] == 'true');
      default:
        if (children.isNotEmpty) {
          yield* children;
        } else if (node.textContent.isNotEmpty) {
          yield TextInline(node.textContent);
        }
    }
  }

  ImageInline _adaptImage(md.Element node) => ImageInline(
    source: node.attributes['src'] ?? '',
    alt: node.attributes['alt'] ?? node.textContent,
    title: node.attributes['title'],
  );

  ListBlock _adaptList(md.Element node) {
    final ordered = node.tag == 'ol';
    final items = <MarkdownListItem>[];
    for (final child in node.children ?? const <md.Node>[]) {
      if (child is! md.Element || child.tag != 'li') continue;
      final blocks = _adaptBlocks(child.children);
      bool? checked;
      if (child.attributes['class']?.contains('task-list-item') == true) {
        final marker = _findTaskMarker(child);
        checked = marker?.attributes['checked'] == 'true';
      }
      items.add(MarkdownListItem(blocks: blocks, checked: checked));
    }
    return ListBlock(
      ordered: ordered,
      start: int.tryParse(node.attributes['start'] ?? '') ?? 1,
      items: items,
    );
  }

  md.Element? _findTaskMarker(md.Element element) {
    for (final child in element.children ?? const <md.Node>[]) {
      if (child is md.Element) {
        if (child.tag == 'input') return child;
        final nested = _findTaskMarker(child);
        if (nested != null) return nested;
      }
    }
    return null;
  }

  TableBlock _adaptTable(md.Element table) {
    var header = <List<MarkdownInline>>[];
    final rows = <List<List<MarkdownInline>>>[];
    for (final section in table.children ?? const <md.Node>[]) {
      if (section is! md.Element) continue;
      final sectionRows = section.tag == 'tr'
          ? <md.Element>[section]
          : [
              for (final child in section.children ?? const <md.Node>[])
                if (child is md.Element && child.tag == 'tr') child,
            ];
      for (final row in sectionRows) {
        final cells = [
          for (final child in row.children ?? const <md.Node>[])
            if (child is md.Element && (child.tag == 'th' || child.tag == 'td'))
              _adaptInlines(child.children),
        ];
        final isHeader =
            section.tag == 'thead' ||
            (row.children?.any(
                  (child) => child is md.Element && child.tag == 'th',
                ) ??
                false);
        if (isHeader && header.isEmpty) {
          header = cells;
        } else {
          rows.add(cells);
        }
      }
    }
    return TableBlock(header: header, rows: rows);
  }

  String _uniqueAnchor(String value) {
    final base = value.isEmpty ? 'section' : value;
    final count = _anchors.update(
      base,
      (current) => current + 1,
      ifAbsent: () => 0,
    );
    return count == 0 ? base : '$base-$count';
  }

  String _slug(String value) {
    final slug = value
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .trim()
        .replaceAll(RegExp(r'[\s_]+'), '-')
        .replaceAll(RegExp(r'-+'), '-');
    return slug;
  }
}
