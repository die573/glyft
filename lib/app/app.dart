import 'package:flutter/material.dart';
import 'package:glyft/app/theme.dart';
import 'package:glyft/documents/application/document_opener.dart';
import 'package:glyft/documents/infrastructure/recent_documents_store.dart';
import 'package:glyft/markdown/parser/markdown_parser.dart';
import 'package:glyft/reader/home_screen.dart';
import 'package:glyft/reader/reader_settings.dart';
import 'package:glyft/settings/settings_store.dart';

class GlyftApp extends StatefulWidget {
  const GlyftApp({super.key});

  @override
  State<GlyftApp> createState() => _GlyftAppState();
}

class _GlyftAppState extends State<GlyftApp> {
  final _settingsStore = SettingsStore();
  ReaderSettings _settings = const ReaderSettings();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _settingsStore.load();
    if (mounted) setState(() => _settings = settings);
  }

  Future<void> _changeSettings(ReaderSettings value) async {
    setState(() => _settings = value);
    await _settingsStore.save(value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glyft',
      debugShowCheckedModeBanner: false,
      theme: GlyftTheme.light(),
      darkTheme: GlyftTheme.dark(),
      themeMode: _settings.themeMode,
      home: HomeScreen(
        documentOpener: DocumentOpener(),
        parser: const MarkdownParser(),
        recentDocumentsStore: RecentDocumentsStore(),
        settings: _settings,
        onSettingsChanged: _changeSettings,
      ),
    );
  }
}
