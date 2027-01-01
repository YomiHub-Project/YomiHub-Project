import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';

void main() {
  test('reset one action keeps keys other actions took meanwhile', () {
    final b = resolveReaderKeyBindings(null);
    b[ReaderShortcut.nextChapter] = const [KeyCombo(LogicalKeyboardKey.keyF)];
    b[ReaderShortcut.previousPage] = const [KeyCombo(LogicalKeyboardKey.keyN)];
    final next = resetReaderShortcutBinding(b, ReaderShortcut.nextChapter)!;
    expect(next[ReaderShortcut.nextChapter],
        isNot(contains(const KeyCombo(LogicalKeyboardKey.keyN))));
    expect(next[ReaderShortcut.nextChapter],
        contains(const KeyCombo(LogicalKeyboardKey.pageDown)));
    expect(next[ReaderShortcut.previousPage],
        const [KeyCombo(LogicalKeyboardKey.keyN)]);
  });

  test('reset returns null when every default key is taken', () {
    final b = resolveReaderKeyBindings(null);
    b[ReaderShortcut.nextChapter] = const [KeyCombo(LogicalKeyboardKey.keyF)];
    b[ReaderShortcut.previousPage] = [
      ...defaultReaderKeyBindings[ReaderShortcut.previousPage]!,
      ...defaultReaderKeyBindings[ReaderShortcut.nextChapter]!,
    ];
    expect(resetReaderShortcutBinding(b, ReaderShortcut.nextChapter), isNull);
  });

  test('plain reset without conflicts restores defaults', () {
    final b = resolveReaderKeyBindings(null);
    b[ReaderShortcut.nextChapter] = const [KeyCombo(LogicalKeyboardKey.keyF)];
    final next = resetReaderShortcutBinding(b, ReaderShortcut.nextChapter)!;
    expect(isDefaultReaderBinding(ReaderShortcut.nextChapter,
        next[ReaderShortcut.nextChapter]!), isTrue);
  });
}