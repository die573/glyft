class MarkdownParseFailure implements Exception {
  const MarkdownParseFailure(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}
