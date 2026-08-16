import 'package:glyft/markdown/domain/markdown_document.dart';

final class SearchMatch {
  const SearchMatch({
    required this.blockIndex,
    required this.start,
    required this.end,
  });

  final int blockIndex;
  final int start;
  final int end;
}

abstract final class DocumentSearch {
  static List<SearchMatch> find(
    MarkdownDocument document,
    String query, {
    bool includeCode = true,
  }) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return const [];

    final matches = <SearchMatch>[];
    for (
      var blockIndex = 0;
      blockIndex < document.blocks.length;
      blockIndex++
    ) {
      final block = document.blocks[blockIndex];
      if (!includeCode && block is CodeBlock) continue;
      final text = block.plainText.toLowerCase();
      var from = 0;
      while (from <= text.length - needle.length) {
        final match = text.indexOf(needle, from);
        if (match < 0) break;
        matches.add(
          SearchMatch(
            blockIndex: blockIndex,
            start: match,
            end: match + needle.length,
          ),
        );
        from = match + needle.length;
      }
    }
    return matches;
  }
}
