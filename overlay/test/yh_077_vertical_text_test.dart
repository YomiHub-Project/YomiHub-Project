import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/reader/vertical_text_view.dart';

List<String> _columns(List<VtItem> items) => [
  for (final i in items) i.glyphs.map((g) => g.glyph.text).join(),
];

List<VtItem> _layout(String html, {double height = 50}) => layoutVertical(
  parseVerticalHtml(html),
  height: height,
  cell: 10,
  measure: (t, _) => t.length * 5,
);

void main() {
  test('paragraphs start new columns and punctuation uses vertical forms', () {
    expect(_columns(_layout('<p>「猫」、犬。</p><p>鳥</p>', height: 100)), ['﹁猫﹂︑犬︒', '鳥']);
  });

  test('closing marks never start a column, opening ones never end it', () {
    expect(_columns(_layout('<p>一二三四五。六</p>')), ['一二三四五︒', '六']);
    expect(_columns(_layout('<p>一二三四「五」</p>')), ['一二三四', '﹁五﹂']);
  });

  test('Latin words lie on their side, two digits stand upright', () {
    final g = parseVerticalHtml('<p>第12話 Hello ー</p>').single.glyphs;
    expect(g.firstWhere((e) => e.text == '12').rotated, isFalse);
    expect(g.firstWhere((e) => e.text == 'Hello').rotated, isTrue);
    expect(g.firstWhere((e) => e.text == 'ー').rotated, isTrue);
  });

  test('a word longer than the column is cut, nothing is lost', () {
    expect(_columns(_layout('<p>${'a' * 33}</p>')).join(), 'a' * 33);
  });

  test('readings stay beside their characters and out of the text', () {
    final g = parseVerticalHtml('<p><ruby>漢字<rp>(</rp><rt>かんじ</rt><rp>)</rp></ruby>だ</p>').single.glyphs;
    expect(g.map((e) => e.text).join(), '漢字だ');
    expect(g.first.ruby, 'かんじ');
    expect(g.first.rubySpan, 2);
  });

  testWidgets('the first column is at the right edge and the view scrolls left', (t) async {
    final c = ScrollController();
    addTearDown(c.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VerticalTextView(
            html: '<p>${'漢字' * 2000}</p>',
            controller: c,
            textColor: Colors.black,
            fontSize: 20,
            lineHeight: 1.5,
            footer: const Text('end'),
          ),
        ),
      ),
    );
    expect(c.position.maxScrollExtent, greaterThan(1000));
    final first = t.getTopRight(find.byType(CustomPaint).hitTestable().first).dx;
    await t.drag(find.byType(ListView), const Offset(300, 0));
    await t.pump();
    expect(c.offset, greaterThan(0));
    expect(first, greaterThan(400));
    c.jumpTo(c.position.maxScrollExtent);
    await t.pump();
    expect(find.text('end'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test('a word with a reading is not split over two columns', () {
    expect(
      _columns(_layout('<p>一二三四<ruby>漢字<rt>かんじ</rt></ruby>だ</p>')),
      ['一二三四', '漢字だ'],
    );
  });

  test('cutting a long word keeps combining marks with their letter', () {
    final cols = _columns(_layout('<p>${'e\u0301' * 17}</p>'));
    expect(cols.join(), 'e\u0301' * 17);
    expect(cols.every((c) => c.startsWith('e')), isTrue);
  });
}
