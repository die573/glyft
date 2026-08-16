import 'package:glyft/documents/domain/document_type.dart';

final class DocumentReference {
  const DocumentReference({
    required this.displayName,
    required this.identity,
    required this.type,
    this.path,
    this.lastOpened,
  });

  final String displayName;
  final String identity;
  final String? path;
  final DocumentType type;
  final DateTime? lastOpened;

  DocumentReference copyWith({DateTime? lastOpened}) => DocumentReference(
    displayName: displayName,
    identity: identity,
    path: path,
    type: type,
    lastOpened: lastOpened ?? this.lastOpened,
  );

  Map<String, Object?> toJson() => {
    'displayName': displayName,
    'identity': identity,
    'path': path,
    'type': type.name,
    'lastOpened': lastOpened?.toIso8601String(),
  };

  static DocumentReference fromJson(Map<String, Object?> json) {
    final typeName = json['type'] as String?;
    return DocumentReference(
      displayName: json['displayName'] as String? ?? 'Markdown document',
      identity: json['identity'] as String? ?? '',
      path: json['path'] as String?,
      type: DocumentType.values.firstWhere(
        (value) => value.name == typeName,
        orElse: () => DocumentType.markdown,
      ),
      lastOpened: DateTime.tryParse(json['lastOpened'] as String? ?? ''),
    );
  }
}

final class OpenedDocument {
  const OpenedDocument({required this.reference, required this.source});

  final DocumentReference reference;
  final String source;
}
