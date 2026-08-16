import 'package:flutter/material.dart';
import 'package:glyft/reader/reader_settings.dart';

class SourceView extends StatelessWidget {
  const SourceView({required this.source, required this.settings, super.key});

  final String source;
  final ReaderSettings settings;

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) {
      return const Center(child: Text('This Markdown document is empty.'));
    }
    return Scrollbar(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          settings.horizontalPadding,
          16,
          settings.horizontalPadding,
          72,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SelectableText(
            source,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: settings.fontSize * .85,
              height: settings.lineHeight,
            ),
          ),
        ),
      ),
    );
  }
}
