sealed class DocumentOpenFailure implements Exception {
  const DocumentOpenFailure(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

final class UnsupportedDocumentType extends DocumentOpenFailure {
  const UnsupportedDocumentType()
    : super('Choose a Markdown file ending in .md or .markdown.');
}

final class DocumentDecodeFailure extends DocumentOpenFailure {
  const DocumentDecodeFailure([Object? cause])
    : super('This file is not valid UTF-8 text.', cause);
}

final class DocumentAccessFailure extends DocumentOpenFailure {
  const DocumentAccessFailure([
    super.message = 'This document is no longer accessible.',
    super.cause,
  ]);
}

final class DocumentReadFailure extends DocumentOpenFailure {
  const DocumentReadFailure([Object? cause])
    : super('The document could not be read.', cause);
}
