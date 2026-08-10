import 'package:flutter/material.dart';

/// A [TextEditingController] that colorizes common Markdown syntax markers
/// (headings, bold/italic, inline code, links, list markers, quotes) as the
/// user types. This is a lightweight regex-based highlighter, not a full
/// Markdown parser — it only needs to make the raw source easier to read
/// while editing.
class MarkdownHighlightController extends TextEditingController {
  MarkdownHighlightController({super.text});

  static final _heading = RegExp(r'^#{1,6}\s.*$', multiLine: true);
  static final _boldItalic = RegExp(r'(\*\*\*|\*\*|\*|___|__|_)(?!\s).*?\1');
  static final _inlineCode = RegExp(r'`[^`]*`');
  static final _link = RegExp(r'\[[^\]]*\]\([^)]*\)');
  static final _listMarker = RegExp(r'^(\s*[-*+]\s|\s*\d+\.\s)', multiLine: true);
  static final _quote = RegExp(r'^>.*$', multiLine: true);

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final source = text;
    final spans = <_HighlightSpan>[];

    void collect(RegExp pattern, TextStyle spanStyle) {
      for (final match in pattern.allMatches(source)) {
        spans.add(_HighlightSpan(match.start, match.end, spanStyle));
      }
    }

    collect(_heading, const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold));
    collect(_quote, TextStyle(color: Colors.grey.shade600, fontStyle: FontStyle.italic));
    collect(_listMarker, const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold));
    collect(_link, const TextStyle(color: Colors.blue));
    collect(_inlineCode, TextStyle(
      color: Colors.deepOrange,
      backgroundColor: Colors.deepOrange.withValues(alpha: 0.08),
      fontFamily: 'monospace',
    ));
    collect(_boldItalic, const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold));

    spans.sort((a, b) => a.start.compareTo(b.start));

    final children = <TextSpan>[];
    var cursor = 0;
    for (final span in spans) {
      if (span.start < cursor) continue; // skip overlaps, first match wins
      if (span.start > cursor) {
        children.add(TextSpan(text: source.substring(cursor, span.start)));
      }
      children.add(TextSpan(text: source.substring(span.start, span.end), style: span.style));
      cursor = span.end;
    }
    if (cursor < source.length) {
      children.add(TextSpan(text: source.substring(cursor)));
    }

    return TextSpan(style: style, children: children);
  }
}

class _HighlightSpan {
  final int start;
  final int end;
  final TextStyle style;

  _HighlightSpan(this.start, this.end, this.style);
}
