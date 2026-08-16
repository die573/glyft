import 'dart:convert';
import 'dart:io';

import 'package:glyft/markdown/parser/markdown_parser.dart';
import 'package:path/path.dart' as path;

void main() {
  const parser = MarkdownParser();
  parser.parse(File('test/fixtures/comprehensive.md').readAsStringSync());

  const names = ['medium-100kb.md', 'large-1mb.md', 'large-5mb.md'];
  for (final name in names) {
    final file = File(path.join('test', 'generated_fixtures', name));

    final readWatch = Stopwatch()..start();
    final bytes = file.readAsBytesSync();
    readWatch.stop();

    final decodeWatch = Stopwatch()..start();
    final source = utf8.decode(bytes);
    decodeWatch.stop();

    final memoryBefore = ProcessInfo.currentRss;
    final parseWatch = Stopwatch()..start();
    final document = parser.parse(source);
    parseWatch.stop();
    final memoryAfter = ProcessInfo.currentRss;

    stdout.writeln(
      jsonEncode({
        'fixture': name,
        'bytes': bytes.length,
        'blocks': document.blocks.length,
        'read_ms': readWatch.elapsedMicroseconds / 1000,
        'decode_ms': decodeWatch.elapsedMicroseconds / 1000,
        'parse_ms': parseWatch.elapsedMicroseconds / 1000,
        'rss_delta_mb': (memoryAfter - memoryBefore) / (1024 * 1024),
      }),
    );
  }
}
