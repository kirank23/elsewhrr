import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Renders the small Markdown subset used in FAQs and legal documents:
/// `#`/`##`/`###` headings, `-`/`*` bullets, `1.` lists, paragraphs and
/// `**bold**` inline.
class MarkdownText extends StatelessWidget {
  const MarkdownText(this.source, {super.key});

  final String source;

  static List<InlineSpan> _inline(String text, TextStyle base) {
    final spans = <InlineSpan>[];
    final re = RegExp(r'\*\*(.+?)\*\*');
    var last = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start), style: base));
      spans.add(
        TextSpan(
          text: m.group(1),
          style: base.copyWith(fontWeight: FontWeight.w700),
        ),
      );
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last), style: base));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[];
    final para = <String>[];
    void flush() {
      if (para.isEmpty) return;
      blocks.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Text.rich(TextSpan(children: _inline(para.join(' '), AppText.body))),
        ),
      );
      para.clear();
    }

    for (final raw in source.split('\n')) {
      final line = raw.trimRight();
      final t = line.trimLeft();
      if (t.isEmpty) {
        flush();
        continue;
      }
      final heading = RegExp(r'^(#{1,3})\s+(.*)$').firstMatch(t);
      final bullet = RegExp(r'^[-*]\s+(.*)$').firstMatch(t);
      final numbered = RegExp(r'^(\d+)\.\s+(.*)$').firstMatch(t);
      if (heading != null) {
        flush();
        final level = heading.group(1)!.length;
        blocks.add(
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.sm),
            child: Semantics(header: true, child: Text(heading.group(2)!, style: level == 1 ? AppText.h2 : (level == 2 ? AppText.h3 : AppText.title))),
          ),
        );
      } else if (bullet != null || numbered != null) {
        flush();
        final marker = bullet != null ? '•' : '${numbered!.group(1)}.';
        final text = bullet != null ? bullet.group(1)! : numbered!.group(2)!;
        blocks.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm, left: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: AppSpacing.xl,
                  child: Text(marker, style: AppText.bodyStrong),
                ),
                Expanded(child: Text.rich(TextSpan(children: _inline(text, AppText.body)))),
              ],
            ),
          ),
        );
      } else {
        para.add(t);
      }
    }
    flush();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: blocks);
  }
}
