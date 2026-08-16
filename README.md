# Glyft

Glyft is an offline-first Markdown reader built with Flutter. It opens local `.md` and `.markdown` files, parses them into an AST, adapts that AST to an app-owned document model, and renders the model with native Flutter widgets.

It does not use a WebView, convert the document to HTML, require an account, or require a backend.

## Current features

- Android system file picker with strict UTF-8 decoding
- GitHub-flavored Markdown parsing
- native headings, paragraphs, emphasis, strong, strikethrough, inline code, links, images, lists, task lists, quotes, code blocks, rules, tables, and line breaks
- read-only rendered and source modes
- selectable prose and code
- code-block language labels, horizontal scrolling, wrapping preference, and copy action
- system, light, and dark themes
- font size, line height, page padding, and code wrapping settings
- AST-derived table of contents with exact indexed jumps
- case-insensitive in-document search with next/previous navigation and match highlighting
- recent documents and approximate block-level reading-position restoration
- relative local images and readable missing/remote-image placeholders
- lazy block construction for large documents
- typed, user-facing file and parse failures
- no required network access

## Supported platforms

Android is the primary target. The architecture and most code are portable to iOS and desktop, but those platforms have not been release-tested. The Android application id is `dev.glyft.reader`.

## Run

Requirements:

- Flutter 3.47.0 stable or a compatible newer stable SDK
- Dart 3.13.0 or the Dart version bundled with Flutter
- an Android SDK and an emulator or physical device

```powershell
flutter pub get
flutter run
```

## Verify

```powershell
dart format .
flutter analyze
flutter test
```

Generate the large fixtures and rerun the local parser benchmark:

```powershell
dart run tool/generate_large_fixtures.dart
dart run tool/benchmark_parser.dart
```

Build an APK:

```powershell
flutter build apk --release
```

A development-signed release APK is produced at
`build/app/outputs/flutter-apk/app-release.apk`. It can be installed directly on
an Android phone for testing. Configure a private upload key before distributing
through an app store.

Release APKs and other build outputs are intentionally excluded from Git. Attach
the APK separately to a GitHub Release instead of committing it to the source
repository.

## Project layout

```text
lib/
  app/             application shell and themes
  documents/       file references, opening, failures, and recents
  markdown/        normalized model, parser adapter, and renderers
  reader/          home, reader UI, source mode, TOC, search, settings
  settings/        local settings persistence
test/              unit, widget, regression, and fixture tests
tool/              fixture generation and parser benchmarking
```

Large benchmark fixtures are generated locally and are not committed:

```powershell
dart run tool/generate_large_fixtures.dart
```

## Known limitations

- Reopening depends on the path supplied by the system picker. Some Android providers expose only temporary/cache-backed paths, so the user may need to choose the file again.
- Remote images are deliberately not fetched. Glyft shows their alt text and URL so reading remains offline and avoids unprompted tracking requests.
- Relative links to other Markdown files are displayed but are not followed yet.
- Only explicit HTTP/HTTPS links launch externally. Other URI schemes are rejected.
- Very large parsing still happens on the main isolate. The 5 MB generated fixture took about 5.8 seconds on the documented Windows host; an isolate should be added only after profile-mode device measurements justify it.
- Source mode uses one selectable text widget and is not lazy.
- Syntax highlighting, code line numbers, Markdown editing, math, Mermaid, and full-screen images are outside v1.
- Inline HTML is never executed; unsupported content falls back to readable text.
- The release build currently uses Flutter's development signing configuration. Configure a private upload key before Play Store distribution.
- A physical-device accessibility, airplane-mode, and performance pass still requires a configured Android device.
