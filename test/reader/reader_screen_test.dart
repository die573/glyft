import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyft/documents/domain/document_reference.dart';
import 'package:glyft/documents/domain/document_type.dart';
import 'package:glyft/documents/infrastructure/recent_documents_store.dart';
import 'package:glyft/markdown/domain/markdown_document.dart';
import 'package:glyft/markdown/parser/markdown_parser.dart';
import 'package:glyft/reader/reader_screen.dart';
import 'package:glyft/reader/reader_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('reader toggles between rendered and source views', (
    tester,
  ) async {
    const opened = OpenedDocument(
      reference: DocumentReference(
        displayName: 'reader.md',
        identity: 'reader-test',
        type: DocumentType.markdown,
      ),
      source: '# Reader\n\nRendered **content**.',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          openedDocument: opened,
          parser: const MarkdownParser(),
          store: RecentDocumentsStore(),
          settings: const ReaderSettings(),
          onSettingsChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Reader'), findsWidgets);
    expect(find.byTooltip('Source view'), findsOneWidget);

    await tester.tap(find.byTooltip('Source view'));
    await tester.pumpAndSettle();

    expect(find.text(opened.source), findsOneWidget);
    expect(find.byTooltip('Rendered view'), findsOneWidget);
  });

  testWidgets('table of contents opens from parsed headings', (tester) async {
    const opened = OpenedDocument(
      reference: DocumentReference(
        displayName: 'toc.md',
        identity: 'toc-test',
        type: DocumentType.markdown,
      ),
      source: '# First\n\nText\n\n## Second\n\nMore',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          openedDocument: opened,
          parser: const MarkdownParser(),
          store: RecentDocumentsStore(),
          settings: const ReaderSettings(),
          onSettingsChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Table of contents'));
    await tester.pumpAndSettle();

    expect(find.text('Table of contents'), findsOneWidget);
    expect(find.text('First'), findsWidgets);
    expect(find.text('Second'), findsWidgets);
  });

  testWidgets('reader displays a useful parser error state', (tester) async {
    const opened = OpenedDocument(
      reference: DocumentReference(
        displayName: 'broken.md',
        identity: 'broken-test',
        type: DocumentType.markdown,
      ),
      source: '# Broken',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          openedDocument: opened,
          parser: const _FailingParser(),
          store: RecentDocumentsStore(),
          settings: const ReaderSettings(),
          onSettingsChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('This document could not be opened'), findsOneWidget);
    expect(find.textContaining('deliberate parser failure'), findsOneWidget);
    expect(find.text('Go back'), findsOneWidget);
  });
}

class _FailingParser extends MarkdownParser {
  const _FailingParser();

  @override
  MarkdownDocument parse(String source) {
    throw StateError('deliberate parser failure');
  }
}
