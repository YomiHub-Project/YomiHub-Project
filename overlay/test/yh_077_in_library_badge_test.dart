import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/widgets/in_library_badge.dart';

void main() {
  test('inLibraryVeil stays translucent so cover art remains recognizable', () {
    expect(inLibraryVeil.a, greaterThan(0.0));
    expect(inLibraryVeil.a, lessThan(0.4));
  });

  testWidgets('InLibraryBadge renders localized in_library text', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: InLibraryBadge())),
      ),
    );
    await tester.pump();
    final expected = lookupAppLocalizations(const Locale('en')).in_library;
    expect(find.text(expected), findsOneWidget);
  });

  testWidgets('InLibraryBadge fits inside narrow cover width', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 102,
            child: Stack(
              children: [
                Positioned(
                  top: 4,
                  left: 4,
                  right: 4,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: InLibraryBadge(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final expected = lookupAppLocalizations(const Locale('vi')).in_library;
    expect(find.text(expected), findsOneWidget);
  });
}
