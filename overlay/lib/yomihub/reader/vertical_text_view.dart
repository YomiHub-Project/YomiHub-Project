import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

/// YomiHub 0.7.7 (sheet YomiHub Update, dòng 6 – Yomihon): chữ viết dọc kiểu
/// Nhật. Cột chữ chạy từ trên xuống, các cột xếp từ phải sang trái và cuộn
/// ngang. Chỉ các cột trên màn hình được vẽ, nên chương dài vẫn cuộn nhẹ.
class VerticalTextView extends StatefulWidget {
  const VerticalTextView({
    super.key,
    required this.html,
    required this.controller,
    required this.textColor,
    required this.fontSize,
    required this.lineHeight,
    this.fontFamily,
    this.padding = 16,
    this.footer,
    this.imageBuilder,
  });

  final String html;
  final ScrollController controller;
  final Color textColor;
  final double fontSize;
  final double lineHeight;
  final String? fontFamily;
  final double padding;

  /// Shown after the last column.
  final Widget? footer;
  final Widget? Function(dom.Element img)? imageBuilder;

  @override
  State<VerticalTextView> createState() => _VerticalTextViewState();
}

class _VerticalTextViewState extends State<VerticalTextView> {
  List<VtBlock>? _blocks;
  List<VtItem> _items = const [];
  Object? _key;
  final _painters = <(String, bool, double), TextPainter>{};

  @override
  void didUpdateWidget(covariant VerticalTextView old) {
    super.didUpdateWidget(old);
    if (old.html != widget.html) {
      _blocks = null;
      _key = null;
    }
  }

  @override
  void dispose() {
    _clearPainters();
    super.dispose();
  }

  void _clearPainters() {
    for (final p in _painters.values) {
      p.dispose();
    }
    _painters.clear();
  }

  TextPainter _painter(String text, {bool bold = false, double scale = 1}) =>
      _painters.putIfAbsent(
        (text, bold, scale),
        () => TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: widget.textColor,
              fontSize: widget.fontSize * scale,
              fontFamily: widget.fontFamily,
              fontWeight: bold ? FontWeight.bold : null,
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout(),
      );

  void _layout(double height) {
    final key = (
      height,
      widget.fontSize,
      widget.fontFamily,
      widget.textColor,
    );
    if (key == _key) return;
    _key = key;
    _clearPainters();
    _blocks ??= parseVerticalHtml(widget.html);
    _items = layoutVertical(
      _blocks!,
      height: height,
      cell: widget.fontSize,
      measure: (t, bold) => _painter(t, bold: bold).width,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final pad = widget.padding;
        final height = math.max(widget.fontSize * 2, box.maxHeight - pad * 2);
        _layout(height);
        // Room for a ruby beside the characters.
        final columnWidth = widget.fontSize * math.max(1.5, widget.lineHeight);
        final imageWidth = math.min(box.maxWidth * 0.9, height);
        final count = _items.length + (widget.footer == null ? 0 : 1);
        // Right to left whatever the app's language is.
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Listener(onPointerSignal: _onWheel, child: ListView.builder(
            controller: widget.controller,
            scrollDirection: Axis.horizontal,
            reverse: true,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.all(pad),
            itemCount: count,
            itemExtentBuilder: (i, _) {
              if (i >= count) return null;
              if (i >= _items.length) return 200;
              return _items[i].image == null ? columnWidth : imageWidth;
            },
            itemBuilder: (context, i) {
              if (i >= _items.length) return widget.footer!;
              final item = _items[i];
              final image = item.image;
              if (image != null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Center(
                    child:
                        widget.imageBuilder?.call(image) ??
                        const SizedBox.shrink(),
                  ),
                );
              }
              return CustomPaint(
                painter: _ColumnPainter(item.glyphs, widget.fontSize, _painter),
                size: Size(columnWidth, height),
              );
            },
          )),
        );
      },
    );
  }

  /// The mouse wheel only moves vertical lists by itself.
  void _onWheel(PointerSignalEvent e) {
    final c = widget.controller;
    if (e is! PointerScrollEvent || e.scrollDelta.dy == 0 || !c.hasClients) return;
    GestureBinding.instance.pointerSignalResolver.register(e, (_) {
      if (!c.hasClients) return;
      final pos = c.position;
      c.jumpTo(
        (pos.pixels + e.scrollDelta.dy).clamp(0.0, pos.maxScrollExtent),
      );
    });
  }
}

class _ColumnPainter extends CustomPainter {
  _ColumnPainter(this.glyphs, this.cell, this.painterOf);

  final List<VtPlaced> glyphs;
  final double cell;
  final TextPainter Function(String, {bool bold, double scale}) painterOf;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    for (final g in glyphs) {
      final p = painterOf(g.glyph.text, bold: g.glyph.bold);
      if (g.glyph.rotated) {
        canvas
          ..save()
          ..translate(cx + p.height / 2, g.top)
          ..rotate(math.pi / 2);
        p.paint(canvas, Offset.zero);
        canvas.restore();
      } else {
        // Small kana sit at the top right of their cell.
        final small = _smallKana.contains(g.glyph.text);
        // Two digits side by side share one cell.
        final squeeze = p.width > cell * 1.05 ? cell / p.width : 1.0;
        canvas
          ..save()
          ..translate(
            cx - p.width * squeeze / 2 + (small ? cell * 0.1 : 0),
            g.top + (cell - p.height) / 2 - (small ? cell * 0.1 : 0),
          )
          ..scale(squeeze, 1);
        p.paint(canvas, Offset.zero);
        canvas.restore();
      }
      final ruby = g.glyph.ruby;
      if (ruby != null) {
        final chars = ruby.characters.toList();
        final step = math.min(cell * 0.5, g.glyph.rubySpan * cell / chars.length);
        var y = g.top + (g.glyph.rubySpan * cell - step * chars.length) / 2;
        for (final ch in chars) {
          final r = painterOf(ch, scale: 0.45);
          r.paint(canvas, Offset(cx + cell / 2, y + (step - r.height) / 2));
          y += step;
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ColumnPainter old) =>
      !identical(old.glyphs, glyphs) || old.cell != cell;
}

// ───────────────────────── parsing and layout (pure) ─────────────────────────

/// One unit of a column: an upright character, or a run of Latin text turned
/// on its side.
class VtGlyph {
  const VtGlyph(
    this.text, {
    this.rotated = false,
    this.bold = false,
    this.ruby,
    this.rubySpan = 1,
  });

  final String text;
  final bool rotated;
  final bool bold;

  /// Reading shown beside this character and the next [rubySpan] - 1.
  final String? ruby;
  final int rubySpan;
}

/// A paragraph, or an image.
class VtBlock {
  const VtBlock.text(this.glyphs) : image = null;
  const VtBlock.image(dom.Element this.image) : glyphs = const [];

  final List<VtGlyph> glyphs;
  final dom.Element? image;
}

class VtPlaced {
  const VtPlaced(this.glyph, this.top);

  final VtGlyph glyph;
  final double top;
}

/// One column of the page, or an image.
class VtItem {
  const VtItem(this.glyphs, [this.image]);

  final List<VtPlaced> glyphs;
  final dom.Element? image;
}

/// Punctuation with a form of its own in vertical text.
const _verticalForms = {
  '、': '︑', '。': '︒', '「': '﹁', '」': '﹂', '『': '﹃', '』': '﹄', //
  '（': '︵', '）': '︶', '(': '︵', ')': '︶', '〔': '︹', '〕': '︺', //
  '【': '︻', '】': '︼', '《': '︽', '》': '︾', '〈': '︿', '〉': '﹀', //
  '…': '︙', '‥': '︰', '，': '︐', '；': '︔', '：': '︓', //
};

/// Long marks and dashes: the same glyph on its side.
const _rotatedMarks = {'ー', '―', '—', '–', '─', '～', '〜', '〰', '゠', '＝', '-', '~'};
const _smallKana = {
  'ぁ', 'ぃ', 'ぅ', 'ぇ', 'ぉ', 'っ', 'ゃ', 'ゅ', 'ょ', 'ゎ', //
  'ァ', 'ィ', 'ゥ', 'ェ', 'ォ', 'ッ', 'ャ', 'ュ', 'ョ', 'ヮ', 'ヵ', 'ヶ', //
};
const _noColumnStart = {
  '︑', '︒', '﹂', '﹄', '︶', '︺', '︼', '︾', '﹀', '︐', '︔', '︓', //
  '！', '？', '!', '?', '・', 'ー', '々', 'ゝ', 'ゞ', ..._smallKana, //
};
const _noColumnEnd = {'﹁', '﹃', '︵', '︹', '︻', '︽', '︿'};

/// Latin, Greek, Cyrillic…: everything written sideways in vertical text.
bool _isSideways(int c) =>
    c > 0x20 && c < 0x2000 && !(c >= 0x1100 && c < 0x1200); // Hangul Jamo

const _blockTags = {
  'p', 'div', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'li', 'ul', 'ol', 'hr', //
  'blockquote', 'section', 'article', 'table', 'tr', 'pre', 'body', //
};

List<VtBlock> parseVerticalHtml(String source) {
  final out = <VtBlock>[];
  var line = <VtGlyph>[];
  void flush() {
    while (line.isNotEmpty && line.last.text == ' ') {
      line.removeLast();
    }
    if (line.isNotEmpty) out.add(VtBlock.text(line));
    line = [];
  }

  void walk(dom.Node node, bool bold) {
    if (node is dom.Text) {
      line.addAll(_glyphs(node.text, bold, atStart: line.isEmpty));
      return;
    }
    if (node is! dom.Element) return;
    final tag = node.localName ?? '';
    switch (tag) {
      case 'script' || 'style' || 'rt' || 'rp' || 'head':
        return;
      case 'br':
        flush();
        return;
      case 'img':
        flush();
        out.add(VtBlock.image(node));
        return;
      case 'ruby':
        // <ruby>漢<rt>かん</rt>字<rt>じ</rt></ruby>: each reading belongs to
        // the characters before it.
        var base = StringBuffer();
        for (final child in node.nodes) {
          if (child is dom.Element && child.localName == 'rt') {
            final g = _glyphs(base.toString(), bold);
            final reading = child.text.trim();
            if (g.isNotEmpty && reading.isNotEmpty && !g.first.rotated) {
              g[0] = VtGlyph(
                g.first.text,
                bold: bold,
                ruby: reading,
                rubySpan: g.length,
              );
            }
            line.addAll(g);
            base = StringBuffer();
          } else if (!(child is dom.Element && child.localName == 'rp')) {
            base.write(child.text);
          }
        }
        line.addAll(_glyphs(base.toString(), bold));
        return;
    }
    final block = _blockTags.contains(tag);
    if (block) flush();
    final b =
        bold || tag == 'b' || tag == 'strong' || RegExp(r'^h\d$').hasMatch(tag);
    for (final child in node.nodes) {
      walk(child, b);
    }
    if (block) flush();
  }

  walk(html_parser.parse(source).body!, false);
  flush();
  return out;
}

List<VtGlyph> _glyphs(String raw, bool bold, {bool atStart = false}) {
  // Ordinary white space collapses; the ideographic space (U+3000) that
  // indents a paragraph does not.
  var text = raw.replaceAll(RegExp(r'[ \t\r\n\u00a0]+'), ' ');
  if (atStart && text.startsWith(' ')) text = text.substring(1);
  final out = <VtGlyph>[];
  final run = StringBuffer();
  void endRun() {
    final s = run.toString();
    run.clear();
    if (s.isEmpty) return;
    // One letter or a number of two digits stands upright.
    final upright = s.length == 1 || RegExp(r'^\d{2}$').hasMatch(s);
    out.add(
      VtGlyph(
        s,
        bold: bold,
        rotated: upright ? _rotatedMarks.contains(s) : true,
      ),
    );
  }

  for (final ch in text.characters) {
    if (ch == ' ') {
      endRun();
      out.add(VtGlyph(' ', bold: bold));
      continue;
    }
    final form = _verticalForms[ch];
    if (form == null && _isSideways(ch.runes.first)) {
      run.write(ch);
      continue;
    }
    endRun();
    out.add(
      VtGlyph(form ?? ch, bold: bold, rotated: _rotatedMarks.contains(ch)),
    );
  }
  endRun();
  return out;
}

/// Breaks [blocks] into columns of [height]. [measure] gives the length of a
/// run written sideways.
List<VtItem> layoutVertical(
  List<VtBlock> blocks, {
  required double height,
  required double cell,
  required double Function(String text, bool bold) measure,
}) {
  final out = <VtItem>[];
  for (final block in blocks) {
    if (block.image != null) {
      out.add(VtItem(const [], block.image));
      continue;
    }
    var column = <VtPlaced>[];
    var y = 0.0;
    void newColumn() {
      if (column.isNotEmpty) out.add(VtItem(column));
      column = [];
      y = 0;
    }

    void place(VtGlyph g, double length) {
      column.add(VtPlaced(g, y));
      y += length;
    }

    for (final g in block.glyphs) {
      if (g.text == ' ') {
        if (column.isNotEmpty) y += cell * 0.3;
        continue;
      }
      var length = g.rotated ? measure(g.text, g.bold) : cell;
      if (g.rotated && length > height) {
        // A word longer than the column (a link): cut it.
        var rest = g.text.characters;
        while (rest.isNotEmpty) {
          var n = rest.length;
          while (n > 1 && measure(rest.take(n).string, g.bold) > height) {
            n = (n * 0.8).floor();
          }
          newColumn();
          final part = rest.take(n).string;
          length = measure(part, g.bold);
          place(VtGlyph(part, rotated: true, bold: g.bold), length);
          rest = rest.skip(n);
        }
        continue;
      }
      // A word with a reading beside it stays in one column.
      final need = g.ruby == null
          ? length
          : math.max(length, math.min(g.rubySpan * cell, height));
      if (y + need > height + 0.01) {
        // Closing marks hang below the column rather than start the next one.
        final hangs =
            _noColumnStart.contains(g.text) &&
            column.isNotEmpty &&
            y < height + cell * 0.5;
        if (!hangs) {
          // An opening bracket goes along with what it opens.
          final carry =
              column.length > 1 && _noColumnEnd.contains(column.last.glyph.text)
              ? column.removeLast().glyph
              : null;
          newColumn();
          if (carry != null) place(carry, cell);
        }
      }
      place(g, length);
    }
    newColumn();
  }
  return out;
}
