import 'package:flutter/material.dart';

import '../app_scope.dart';

/// One piece of a feed description: a paragraph, a small heading or a bullet list.
sealed class ProseBlock {}

class Para extends ProseBlock {
  Para(this.text);
  final String text;
}

class Heading extends ProseBlock {
  Heading(this.text);
  final String text;
}

class Bullets extends ProseBlock {
  final items = <String>[];
}

final _tags = RegExp(r'</?[a-z][^>]*>', caseSensitive: false);
final _bullet = RegExp(r'^[•●▪\-–—*✔✅]\s*(.+)');
final _shortLabel = RegExp(r'^[^.!?]{2,50}:$');

/// Same rules as the website's prose(): plain text -> paragraphs, lists and small headings.
List<ProseBlock> proseBlocks(String text) {
  final out = <ProseBlock>[];
  Bullets? list;
  for (final raw in text.replaceAll(_tags, '').split(RegExp(r'\r?\n'))) {
    final l = raw.trim();
    if (l.isEmpty) {
      list = null;
      continue;
    }
    final b = _bullet.firstMatch(l);
    if (b != null) {
      if (list == null) out.add(list = Bullets());
      list.items.add(b.group(1)!);
      continue;
    }
    list = null;
    if (l.startsWith('Q:')) {
      out.add(Heading(l.substring(2).trim()));
    } else if (_shortLabel.hasMatch(l)) {
      out.add(Heading(l.substring(0, l.length - 1)));
    } else {
      out.add(Para(l.replaceFirst(RegExp(r'^A:\s*'), '')));
    }
  }
  return out;
}

class Prose extends StatelessWidget {
  const Prose({super.key, required this.blocks});
  final List<ProseBlock> blocks;

  static const _body = TextStyle(color: Palette.muted, height: 1.5, fontSize: 14.5);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final b in blocks)
            switch (b) {
              Para(:final text) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(text, style: _body)),
              Heading(:final text) => Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 6),
                  child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                ),
              Bullets(:final items) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final i in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Padding(padding: EdgeInsets.only(top: 8, right: 10), child: Icon(Icons.circle, size: 6, color: Palette.pri)),
                          Expanded(child: Text(i, style: _body)),
                        ]),
                      ),
                  ]),
                ),
            },
        ],
      );
}
