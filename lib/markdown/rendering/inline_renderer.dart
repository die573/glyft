import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:glyft/markdown/domain/markdown_document.dart';
import 'package:glyft/markdown/rendering/blocks/image_block.dart';

class InlineRenderer {
  const InlineRenderer({
    required this.context,
    required this.baseStyle,
    required this.onLinkTap,
    this.documentBasePath,
    this.highlightQuery,
  });

  final BuildContext context;
  final TextStyle baseStyle;
  final ValueChanged<String> onLinkTap;
  final String? documentBasePath;
  final String? highlightQuery;

  List<InlineSpan> build(List<MarkdownInline> inlines) => [
    for (final inline in inlines) ..._buildInline(inline, baseStyle),
  ];

  Iterable<InlineSpan> _buildInline(
    MarkdownInline inline,
    TextStyle style,
  ) sync* {
    switch (inline) {
      case TextInline(:final text):
        yield* _highlightedText(text, style);
      case EmphasisInline(:final children):
        final childStyle = style.copyWith(fontStyle: FontStyle.italic);
        yield TextSpan(
          style: childStyle,
          children: _buildChildren(children, childStyle),
        );
      case StrongInline(:final children):
        final childStyle = style.copyWith(fontWeight: FontWeight.w700);
        yield TextSpan(
          style: childStyle,
          children: _buildChildren(children, childStyle),
        );
      case StrikethroughInline(:final children):
        final childStyle = style.copyWith(
          decoration: TextDecoration.lineThrough,
        );
        yield TextSpan(
          style: childStyle,
          children: _buildChildren(children, childStyle),
        );
      case CodeInline(:final code):
        final colors = Theme.of(context).colorScheme;
        yield TextSpan(
          text: code,
          style: style.copyWith(
            fontFamily: 'monospace',
            fontSize: style.fontSize == null ? null : style.fontSize! * .9,
            color: colors.onSurfaceVariant,
            backgroundColor: colors.surfaceContainerHighest,
          ),
        );
      case LinkInline(:final destination, :final children, :final title):
        final colors = Theme.of(context).colorScheme;
        final linkStyle = style.copyWith(
          color: colors.primary,
          decoration: TextDecoration.underline,
          decorationColor: colors.primary,
        );
        yield TextSpan(
          style: linkStyle,
          children: _buildChildren(children, linkStyle),
          recognizer: TapGestureRecognizer()
            ..onTap = () => onLinkTap(destination),
          semanticsLabel: title,
        );
      case ImageInline(:final source, :final alt, :final title):
        yield WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: MarkdownImageView(
              source: source,
              alt: alt,
              title: title,
              documentBasePath: documentBasePath,
            ),
          ),
        );
      case LineBreakInline():
        yield const TextSpan(text: '\n');
      case TaskMarkerInline():
        break;
    }
  }

  List<InlineSpan> _buildChildren(
    List<MarkdownInline> children,
    TextStyle style,
  ) => [for (final child in children) ..._buildInline(child, style)];

  Iterable<InlineSpan> _highlightedText(String text, TextStyle style) sync* {
    final query = highlightQuery?.trim();
    if (query == null || query.isEmpty) {
      yield TextSpan(text: text, style: style);
      return;
    }
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    var cursor = 0;
    while (cursor < text.length) {
      final index = lowerText.indexOf(lowerQuery, cursor);
      if (index < 0) {
        yield TextSpan(text: text.substring(cursor), style: style);
        break;
      }
      if (index > cursor) {
        yield TextSpan(text: text.substring(cursor, index), style: style);
      }
      yield TextSpan(
        text: text.substring(index, index + query.length),
        style: style.copyWith(
          backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
          color: Theme.of(context).colorScheme.onTertiaryContainer,
        ),
      );
      cursor = index + query.length;
    }
    if (text.isEmpty) yield TextSpan(text: text, style: style);
  }
}
