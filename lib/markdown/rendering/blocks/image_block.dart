import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

class MarkdownImageView extends StatelessWidget {
  const MarkdownImageView({
    required this.source,
    required this.alt,
    this.title,
    this.documentBasePath,
    super.key,
  });

  final String source;
  final String alt;
  final String? title;
  final String? documentBasePath;

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) return _placeholder(context, 'Image source is missing');

    final uri = Uri.tryParse(source);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      return _placeholder(
        context,
        'Remote image not loaded offline',
        link: source,
      );
    }

    if (uri != null && uri.hasScheme && uri.scheme != 'file') {
      return _placeholder(context, 'This image URI scheme is not supported');
    }
    final filePath = uri?.scheme == 'file'
        ? uri!.toFilePath()
        : path.isAbsolute(source)
        ? source
        : documentBasePath == null
        ? null
        : path.normalize(path.join(documentBasePath!, source));
    if (filePath == null) {
      return _placeholder(context, 'Local image location is unavailable');
    }

    final image = Image.file(
      File(filePath),
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          _placeholder(context, 'Image could not be loaded'),
      frameBuilder: (context, child, frame, synchronouslyLoaded) {
        if (synchronouslyLoaded || frame != null) return child;
        return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator.adaptive()),
        );
      },
    );
    final content = Semantics(
      image: true,
      label: alt.isEmpty ? title ?? 'Markdown image' : alt,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 600),
        child: image,
      ),
    );
    return title == null ? content : Tooltip(message: title!, child: content);
  }

  Widget _placeholder(BuildContext context, String message, {String? link}) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 96),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.broken_image_outlined, color: colors.onSurfaceVariant),
          const SizedBox(height: 8),
          if (alt.isNotEmpty) ...[
            Text(
              alt,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          if (link != null) ...[
            const SizedBox(height: 4),
            Text(
              link,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
