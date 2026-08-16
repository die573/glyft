import 'dart:io';

import 'package:path/path.dart' as path;

void main(List<String> arguments) {
  final directory = Directory('test/generated_fixtures')
    ..createSync(recursive: true);
  _writeSize(directory, 'medium-100kb.md', 100 * 1024);
  _writeSize(directory, 'large-1mb.md', 1024 * 1024);
  _writeSize(directory, 'large-5mb.md', 5 * 1024 * 1024);

  final headings = List.generate(
    5000,
    (index) => '## Heading $index\n\nText $index.',
  ).join('\n\n');
  File(path.join(directory.path, 'many-headings.md'))
      .writeAsStringSync(headings);

  final codeLines = List.filled(20000, 'very-long-code-line ' * 8).join('\n');
  File(path.join(directory.path, 'huge-code-block.md')).writeAsStringSync(
    (StringBuffer('```text\n')
          ..write(codeLines)
          ..write('\n```\n'))
        .toString(),
  );
}

void _writeSize(Directory directory, String name, int targetBytes) {
  const paragraph =
      '## Generated section\n\nA representative paragraph with **formatting**, '
      '[a link](https://example.com), and `inline code`.\n\n';
  final buffer = StringBuffer();
  while (buffer.length < targetBytes) {
    buffer.write(paragraph);
  }
  File(path.join(directory.path, name)).writeAsStringSync(buffer.toString());
}
