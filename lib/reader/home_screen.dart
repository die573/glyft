import 'package:flutter/material.dart';
import 'package:glyft/documents/application/document_opener.dart';
import 'package:glyft/documents/domain/document_reference.dart';
import 'package:glyft/documents/infrastructure/recent_documents_store.dart';
import 'package:glyft/markdown/parser/markdown_parser.dart';
import 'package:glyft/reader/reader_screen.dart';
import 'package:glyft/reader/reader_settings.dart';
import 'package:glyft/reader/reader_settings_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.documentOpener,
    required this.parser,
    required this.recentDocumentsStore,
    required this.settings,
    required this.onSettingsChanged,
    super.key,
  });

  final DocumentOpener documentOpener;
  final MarkdownParser parser;
  final RecentDocumentsStore recentDocumentsStore;
  final ReaderSettings settings;
  final ValueChanged<ReaderSettings> onSettingsChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _recents = <DocumentReference>[];
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _loadRecents();
  }

  Future<void> _loadRecents() async {
    final recents = await widget.recentDocumentsStore.loadRecents();
    if (mounted) setState(() => _recents = recents);
  }

  Future<void> _pickDocument() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final document = await widget.documentOpener.pick();
      if (document != null && mounted) await _openReader(document);
    } on Object catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openRecent(DocumentReference reference) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final document = await widget.documentOpener.reopen(reference);
      if (mounted) await _openReader(document);
    } on Object catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openReader(OpenedDocument document) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => ReaderScreen(
          openedDocument: document,
          parser: widget.parser,
          store: widget.recentDocumentsStore,
          settings: widget.settings,
          onSettingsChanged: widget.onSettingsChanged,
        ),
      ),
    );
    await _loadRecents();
  }

  Future<void> _removeRecent(DocumentReference reference) async {
    await widget.recentDocumentsStore.remove(reference.identity);
    await _loadRecents();
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.toString()),
        action: SnackBarAction(label: 'Dismiss', onPressed: () {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Glyft'),
        actions: [
          IconButton(
            tooltip: 'Appearance',
            onPressed: () => showReaderSettingsSheet(
              context,
              settings: widget.settings,
              onChanged: widget.onSettingsChanged,
            ),
            icon: const Icon(Icons.text_fields),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.auto_stories_outlined,
                        size: 40,
                        color: colors.onPrimaryContainer,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Your Markdown,\nmade readable.',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Open a local .md or .markdown file. Parsing and '
                        'rendering stay on this device.',
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: colors.onPrimaryContainer),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _busy ? null : _pickDocument,
                        icon: _busy
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.file_open_outlined),
                        label: const Text('Open Markdown file'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Recent documents',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            if (_recents.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.history,
                          size: 42,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Documents you open will appear here.',
                          style: TextStyle(color: colors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                sliver: SliverList.builder(
                  itemCount: _recents.length,
                  itemBuilder: (context, index) {
                    final recent = _recents[index];
                    return ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.description_outlined),
                      ),
                      title: Text(
                        recent.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(_recentLabel(recent)),
                      enabled: !_busy,
                      onTap: () => _openRecent(recent),
                      trailing: IconButton(
                        tooltip: 'Remove from recents',
                        onPressed: () => _removeRecent(recent),
                        icon: const Icon(Icons.close),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _pickDocument,
        tooltip: 'Open Markdown file',
        icon: const Icon(Icons.add),
        label: const Text('Open'),
      ),
    );
  }

  String _recentLabel(DocumentReference reference) {
    final opened = reference.lastOpened;
    if (opened == null) return 'Previously opened';
    final local = opened.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return (StringBuffer('Opened ')
          ..write(local.year)
          ..write('-')
          ..write(twoDigits(local.month))
          ..write('-')
          ..write(twoDigits(local.day))
          ..write(' ')
          ..write(twoDigits(local.hour))
          ..write(':')
          ..write(twoDigits(local.minute)))
        .toString();
  }
}
