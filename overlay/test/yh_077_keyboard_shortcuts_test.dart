import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/yomihub/ui/keyboard_shortcuts_dialog.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('vi')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('tile opens shortcuts dialog and Close button dismisses it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const KeyboardShortcutsTile(
          initialScope: KeyboardShortcutScope.mangaReader,
        ),
      ),
    );

    expect(find.text('Phím tắt'), findsOneWidget);
    await tester.tap(find.text('Phím tắt'));
    await tester.pumpAndSettle();

    expect(find.byType(KeyboardShortcutsDialog), findsOneWidget);
    expect(find.text('Đóng'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    expect(find.byType(KeyboardShortcutsDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('manga tab shows base keys and Yomikiru status badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const KeyboardShortcutsDialog(
          initialScope: KeyboardShortcutScope.mangaReader,
          extraKeysEnabled: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('F11'), findsOneWidget);
    expect(find.text('Esc'), findsOneWidget);
    expect(find.text('Backspace'), findsOneWidget);
    expect(find.text('Chương tiếp theo'), findsOneWidget);
    expect(find.text('Phím tắt mở rộng (Yomikiru)'), findsOneWidget);
    expect(find.text('Đang tắt'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('End'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _wrap(
        const KeyboardShortcutsDialog(
          initialScope: KeyboardShortcutScope.mangaReader,
          extraKeysEnabled: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Đang bật'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('novel tab only lists ReaderKeyboardHandler base keys', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const KeyboardShortcutsDialog(
          initialScope: KeyboardShortcutScope.novelReader,
          extraKeysEnabled: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('F11'), findsOneWidget);
    expect(find.text('Esc'), findsOneWidget);
    expect(find.text('N'), findsOneWidget);
    expect(find.text('P'), findsOneWidget);
    expect(find.text('Phím tắt mở rộng (Yomikiru)'), findsNothing);
    expect(find.text('Home'), findsNothing);
    expect(find.text('End'), findsNothing);
    expect(find.text('Space'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('player tab lists real desktop player shortcuts and labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const KeyboardShortcutsDialog(
          initialScope: KeyboardShortcutScope.player,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Space'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(find.text('J'), findsOneWidget);
    expect(find.text('L'), findsOneWidget);
    expect(find.text('Tắt tiếng'), findsOneWidget);
    expect(find.text('Lùi 10 giây'), findsOneWidget);
    expect(find.text('Tới 10 giây'), findsOneWidget);
    expect(find.text('Tập tiếp theo'), findsOneWidget);
    expect(find.text('Bỏ qua mở đầu'), findsOneWidget);
    expect(find.text('Lùi 5 giây'), findsOneWidget);
    expect(find.text('Tới 5 giây'), findsOneWidget);
    expect(find.text('Tăng âm lượng'), findsOneWidget);
    expect(find.text('Giảm âm lượng'), findsOneWidget);
    expect(find.text('Ctrl+0'), findsOneWidget);
    expect(find.text('Ctrl+1..6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders AppLocalizations English strings cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const KeyboardShortcutsDialog(
          initialScope: KeyboardShortcutScope.player,
        ),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Next episode'), findsOneWidget);
    expect(find.text('Skip opening'), findsOneWidget);
    expect(find.text('Fullscreen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
