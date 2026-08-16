import 'dart:async';

import 'package:flutter/material.dart';
import 'package:glyft/documents/application/document_opener.dart';
import 'package:glyft/documents/domain/document_reference.dart';
import 'package:glyft/documents/infrastructure/recent_documents_store.dart';
import 'package:glyft/markdown/domain/markdown_document.dart';
import 'package:glyft/markdown/parser/markdown_parser.dart';
import 'package:glyft/markdown/rendering/markdown_document_view.dart';
import 'package:glyft/reader/reader_settings.dart';
import 'package:glyft/reader/reader_settings_sheet.dart';
import 'package:glyft/reader/search/document_search.dart';
import 'package:glyft/reader/source_view.dart';
import 'package:glyft/reader/toc/table_of_contents_sheet.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:url_launcher/url_launcher.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    required this.openedDocument,
    required this.parser,
    required this.store,
    required this.settings,
    required this.onSettingsChanged,
    super.key,
  });

  final OpenedDocument openedDocument;
  final MarkdownParser parser;
  final RecentDocumentsStore store;
  final ReaderSettings settings;
  final ValueChanged<ReaderSettings> onSettingsChanged;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final _itemScrollController = ItemScrollController();
  final _itemPositionsListener = ItemPositionsListener.create();
  final _searchController = TextEditingController();

  late ReaderSettings _settings;
  MarkdownDocument? _document;
  Object? _error;
  var _sourceMode = false;
  var _searching = false;
  var _searchMatches = <SearchMatch>[];
  var _searchIndex = 0;
  var _visibleBlock = 0;
  var _initialBlock = 0;
  Timer? _positionTimer;

  @override
  void initState() {
    super.initState();
    _settings = widget.settings;
    _itemPositionsListener.itemPositions.addListener(_positionsChanged);
    _searchController.addListener(_runSearch);
    _load();
  }

  Future<void> _load() async {
    try {
      final initial = await widget.store.loadPosition(
        widget.openedDocument.reference.identity,
      );
      final parsed = await Future<MarkdownDocument>(
        () => widget.parser.parse(widget.openedDocument.source),
      );
      await widget.store.remember(widget.openedDocument.reference);
      if (!mounted) return;
      setState(() {
        _document = parsed;
        _initialBlock = (initial ?? 0).clamp(
          0,
          parsed.blocks.isEmpty ? 0 : parsed.blocks.length - 1,
        );
        _visibleBlock = _initialBlock;
      });
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  void _positionsChanged() {
    final visible =
        _itemPositionsListener.itemPositions.value
            .where((position) => position.itemTrailingEdge > 0)
            .toList()
          ..sort((a, b) => a.itemLeadingEdge.compareTo(b.itemLeadingEdge));
    if (visible.isEmpty || visible.first.index == _visibleBlock) return;
    setState(() => _visibleBlock = visible.first.index);
    _positionTimer?.cancel();
    _positionTimer = Timer(const Duration(milliseconds: 600), _savePosition);
  }

  Future<void> _savePosition() => widget.store.savePosition(
    widget.openedDocument.reference.identity,
    _visibleBlock,
  );

  void _runSearch() {
    final document = _document;
    if (document == null) return;
    final matches = DocumentSearch.find(document, _searchController.text);
    setState(() {
      _searchMatches = matches;
      _searchIndex = 0;
    });
    if (matches.isNotEmpty) _jumpTo(matches.first.blockIndex);
  }

  void _moveSearch(int delta) {
    if (_searchMatches.isEmpty) return;
    setState(() {
      _searchIndex =
          (_searchIndex + delta + _searchMatches.length) %
          _searchMatches.length;
    });
    _jumpTo(_searchMatches[_searchIndex].blockIndex);
  }

  Future<void> _jumpTo(int index) async {
    if (!_itemScrollController.isAttached) return;
    await _itemScrollController.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      alignment: .08,
    );
  }

  Future<void> _openToc() async {
    final document = _document;
    if (document == null || document.headings.isEmpty) return;
    final target = await showTableOfContents(context, document.headings);
    if (target != null) await _jumpTo(target);
  }

  Future<void> _handleLink(String destination) async {
    if (destination.startsWith('#')) {
      final anchor = Uri.decodeComponent(destination.substring(1));
      final heading = _document?.headings
          .where((item) => item.anchor == anchor)
          .firstOrNull;
      if (heading != null) {
        await _jumpTo(heading.blockIndex);
        return;
      }
      _message('That section was not found in this document.');
      return;
    }

    final uri = Uri.tryParse(destination);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      _message('Only HTTP and HTTPS links can be opened safely.');
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) _message('No application could open this link.');
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _closeSearch() {
    _searchController.clear();
    setState(() => _searching = false);
  }

  @override
  void dispose() {
    _positionTimer?.cancel();
    unawaited(_savePosition());
    _searchController
      ..removeListener(_runSearch)
      ..dispose();
    _itemPositionsListener.itemPositions.removeListener(_positionsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final document = _document;
    final progress = document == null || document.blocks.length <= 1
        ? 0.0
        : _visibleBlock / (document.blocks.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search this document',
                  border: InputBorder.none,
                ),
              )
            : Text(
                widget.openedDocument.reference.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        actions: _searching
            ? [
                Center(
                  child: Text(
                    _searchMatches.isEmpty
                        ? '0 / 0'
                        : [
                            _searchIndex + 1,
                            '/',
                            _searchMatches.length,
                          ].join(' '),
                  ),
                ),
                IconButton(
                  tooltip: 'Previous result',
                  onPressed: _searchMatches.isEmpty
                      ? null
                      : () => _moveSearch(-1),
                  icon: const Icon(Icons.keyboard_arrow_up),
                ),
                IconButton(
                  tooltip: 'Next result',
                  onPressed: _searchMatches.isEmpty
                      ? null
                      : () => _moveSearch(1),
                  icon: const Icon(Icons.keyboard_arrow_down),
                ),
                IconButton(
                  tooltip: 'Close search',
                  onPressed: _closeSearch,
                  icon: const Icon(Icons.close),
                ),
              ]
            : [
                IconButton(
                  tooltip: 'Table of contents',
                  onPressed: document?.headings.isNotEmpty == true
                      ? _openToc
                      : null,
                  icon: const Icon(Icons.toc),
                ),
                IconButton(
                  tooltip: 'Search',
                  onPressed: document == null
                      ? null
                      : () => setState(() => _searching = true),
                  icon: const Icon(Icons.search),
                ),
                IconButton(
                  tooltip: _sourceMode ? 'Rendered view' : 'Source view',
                  onPressed: document == null
                      ? null
                      : () => setState(() => _sourceMode = !_sourceMode),
                  icon: Icon(
                    _sourceMode ? Icons.auto_stories_outlined : Icons.code,
                  ),
                ),
                IconButton(
                  tooltip: 'Reader settings',
                  onPressed: () => showReaderSettingsSheet(
                    context,
                    settings: _settings,
                    onChanged: widget.onSettingsChanged,
                  ),
                  icon: const Icon(Icons.text_fields),
                ),
              ],
      ),
      body: Column(
        children: [
          Expanded(child: _body(document)),
          if (!_sourceMode && document != null)
            LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 2),
        ],
      ),
    );
  }

  Widget _body(MarkdownDocument? document) {
    if (_error != null) {
      return _ReaderError(
        message: _error.toString(),
        onBack: () => Navigator.maybePop(context),
      );
    }
    if (document == null) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (_sourceMode) {
      return SourceView(
        source: widget.openedDocument.source,
        settings: _settings,
      );
    }
    return MarkdownDocumentView(
      document: document,
      settings: _settings,
      documentBasePath: DocumentOpener.localBasePath(
        widget.openedDocument.reference,
      ),
      onLinkTap: _handleLink,
      itemScrollController: _itemScrollController,
      itemPositionsListener: _itemPositionsListener,
      initialBlockIndex: _initialBlock,
      highlightQuery: _searchController.text,
      highlightBlockIndex: _searchMatches.isEmpty
          ? null
          : _searchMatches[_searchIndex].blockIndex,
    );
  }
}

class _ReaderError extends StatelessWidget {
  const _ReaderError({required this.message, required this.onBack});

  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            Text(
              'This document could not be opened',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(onPressed: onBack, child: const Text('Go back')),
          ],
        ),
      ),
    );
  }
}
