import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:glyft/documents/domain/document_failure.dart';
import 'package:glyft/documents/domain/document_reference.dart';
import 'package:glyft/documents/domain/document_type.dart';
import 'package:path/path.dart' as path;

class DocumentOpener {
  Future<OpenedDocument?> pick() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['md', 'markdown'],
        allowMultiple: false,
        withData: true,
      );
      if (result == null) return null;

      final picked = result.files.single;
      final type = DocumentType.fromFileName(picked.name);
      if (type == null) throw const UnsupportedDocumentType();

      final bytes = picked.bytes ?? await _readPath(picked.path);
      final source = _decode(bytes);
      final stablePath = picked.path;
      final temporaryIdentity = picked.identifier ?? picked.name;
      return OpenedDocument(
        reference: DocumentReference(
          displayName: picked.name,
          identity: stablePath ?? 'picked:$temporaryIdentity',
          path: stablePath,
          type: type,
          lastOpened: DateTime.now(),
        ),
        source: source,
      );
    } on DocumentOpenFailure {
      rethrow;
    } on FormatException catch (error) {
      throw DocumentDecodeFailure(error);
    } on Object catch (error) {
      throw DocumentReadFailure(error);
    }
  }

  Future<OpenedDocument> reopen(DocumentReference reference) async {
    final filePath = reference.path;
    if (filePath == null) {
      throw const DocumentAccessFailure(
        'This picker reference was temporary. Please choose the file again.',
      );
    }
    if (DocumentType.fromFileName(reference.displayName) == null) {
      throw const UnsupportedDocumentType();
    }

    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw const DocumentAccessFailure(
          'This document was moved, deleted, or is no longer accessible.',
        );
      }
      final source = _decode(await file.readAsBytes());
      return OpenedDocument(
        reference: reference.copyWith(lastOpened: DateTime.now()),
        source: source,
      );
    } on DocumentOpenFailure {
      rethrow;
    } on FormatException catch (error) {
      throw DocumentDecodeFailure(error);
    } on FileSystemException catch (error) {
      throw DocumentAccessFailure(
        'Glyft no longer has permission to read this document.',
        error,
      );
    } on Object catch (error) {
      throw DocumentReadFailure(error);
    }
  }

  Future<Uint8List> _readPath(String? filePath) async {
    if (filePath == null) {
      throw const DocumentAccessFailure(
        'The system picker did not provide readable document data.',
      );
    }
    return File(filePath).readAsBytes();
  }

  String _decode(Uint8List bytes) {
    final source = utf8.decode(bytes, allowMalformed: false);
    if (source.contains('\u0000')) {
      throw const FormatException('NUL byte in text document');
    }
    return source;
  }

  static String? localBasePath(DocumentReference reference) {
    final filePath = reference.path;
    return filePath == null ? null : path.dirname(filePath);
  }
}
