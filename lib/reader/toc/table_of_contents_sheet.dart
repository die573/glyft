import 'package:flutter/material.dart';
import 'package:glyft/markdown/domain/markdown_document.dart';

Future<int?> showTableOfContents(
  BuildContext context,
  List<HeadingIndexEntry> headings,
) => showModalBottomSheet<int>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    child: FractionallySizedBox(
      heightFactor: .78,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text(
              'Table of contents',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: headings.length,
              itemBuilder: (context, index) {
                final heading = headings[index];
                return ListTile(
                  contentPadding: EdgeInsets.only(
                    left: 16 + (heading.level - 1) * 16,
                    right: 16,
                  ),
                  dense: heading.level > 2,
                  title: Text(
                    heading.text.isEmpty ? 'Untitled section' : heading.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: heading.level <= 2
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, heading.blockIndex),
                );
              },
            ),
          ),
        ],
      ),
    ),
  ),
);
