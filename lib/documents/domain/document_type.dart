enum DocumentType {
  markdown;

  static DocumentType? fromFileName(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.md') || lower.endsWith('.markdown')) {
      return DocumentType.markdown;
    }
    return null;
  }
}
