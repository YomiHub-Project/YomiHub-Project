import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/library/local_source_refresh.dart';

KeyDownEvent _keyDown(LogicalKeyboardKey key) => KeyDownEvent(
  physicalKey: PhysicalKeyboardKey.enter,
  logicalKey: key,
  timeStamp: Duration.zero,
);

KeyUpEvent _keyUp(LogicalKeyboardKey key) => KeyUpEvent(
  physicalKey: PhysicalKeyboardKey.enter,
  logicalKey: key,
  timeStamp: const Duration(milliseconds: 80),
);

void main() {
  tearDown(() {
    debugIsTvOverride = null;
  });

  group('0.7.6 Q – TV permission reminder banner visibility', () {
    test('hides banner when dismissed even if permission is missing', () {
      const denied = LocalSourceAccessState(
        isAndroid: true,
        storagePermissionGranted: false,
      );
      expect(
        shouldShowLocalPermissionBanner(access: denied, dismissed: false),
        isTrue,
      );
      expect(
        shouldShowLocalPermissionBanner(access: denied, dismissed: true),
        isFalse,
      );
    });

    test('hides banner for denied folders once dismissed', () {
      const folderDenied = LocalSourceAccessState(
        isAndroid: true,
        storagePermissionGranted: true,
        deniedFolders: ['/storage/emulated/0/Download'],
      );
      expect(
        shouldShowLocalPermissionBanner(
          access: folderDenied,
          dismissed: false,
        ),
        isTrue,
      );
      expect(
        shouldShowLocalPermissionBanner(access: folderDenied, dismissed: true),
        isFalse,
      );
    });

    test('never shows banner when granted or non-Android without denied folders', () {
      const granted = LocalSourceAccessState(
        isAndroid: true,
        storagePermissionGranted: true,
      );
      const desktop = LocalSourceAccessState(
        isAndroid: false,
        storagePermissionGranted: false,
      );
      expect(
        shouldShowLocalPermissionBanner(access: granted, dismissed: false),
        isFalse,
      );
      expect(
        shouldShowLocalPermissionBanner(access: desktop, dismissed: false),
        isFalse,
      );
    });

    test('uses a stable YomiPrefs dismissal key', () {
      expect(
        kLocalPermissionBannerDismissedKey,
        'localPermissionBannerDismissed',
      );
    });
  });

  group('0.7.6 Q – TV D-pad focus and dismissal interaction', () {
    testWidgets('TvPill skip button receives D-pad focus and dismisses on OK', (
      tester,
    ) async {
      debugIsTvOverride = true;
      var dismissed = false;
      final skipFocus = FocusNode(debugLabel: 'skipBanner');
      addTearDown(skipFocus.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                const access = LocalSourceAccessState(
                  isAndroid: true,
                  storagePermissionGranted: false,
                );
                if (!shouldShowLocalPermissionBanner(
                  access: access,
                  dismissed: dismissed,
                )) {
                  return const Text('banner-hidden');
                }
                return Row(
                  children: [
                    TvPill(
                      label: 'Cấp quyền truy cập tệp',
                      onTap: () {},
                    ),
                    TvPill(
                      label: 'Bỏ qua',
                      focusNode: skipFocus,
                      onTap: () => setState(() => dismissed = true),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      skipFocus.requestFocus();
      await tester.pumpAndSettle();
      expect(skipFocus.hasFocus, isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();

      expect(dismissed, isTrue);
      expect(find.text('banner-hidden'), findsOneWidget);
    });

    test('tvIsSelectKey handles standard OK events', () {
      final key = TvSelectKey();
      var taps = 0;
      expect(
        key.handle(_keyDown(LogicalKeyboardKey.select), onTap: () => taps++),
        KeyEventResult.handled,
      );
      expect(
        key.handle(_keyUp(LogicalKeyboardKey.select), onTap: () => taps++),
        KeyEventResult.handled,
      );
      expect(taps, 1);
    });
  });

  group('0.7.6 Q – source wiring assertions', () {
    test('YomiGecko.kt handles autoplay content permissions for YouTube', () {
      final src = File(
        'android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiGecko.kt',
      ).readAsStringSync();
      expect(src, contains('const val MIN_SDK = 26'));
      expect(src, contains('session.permissionDelegate'));
      expect(src, contains('onContentPermissionRequest'));
      expect(src, contains('PERMISSION_AUTOPLAY_AUDIBLE'));
      expect(src, contains('PERMISSION_AUTOPLAY_INAUDIBLE'));
      expect(src, contains('ContentPermission.VALUE_ALLOW'));
      expect(src, contains('isYoutubeAutoplayUri(perm.uri)'));
      expect(src, contains('params["allowAutoplay"] == true'));
    });

    test('gecko_view.dart exposes allowAutoplay param', () {
      final src = File('lib/yomihub/browser/gecko_view.dart').readAsStringSync();
      expect(src, contains('final bool allowAutoplay;'));
      expect(src, contains("'allowAutoplay': widget.allowAutoplay"));
    });

    test('manga_home_screen.dart renders TV focusable dismissible banner', () {
      final src = File(
        'lib/modules/manga/home/manga_home_screen.dart',
      ).readAsStringSync();
      expect(src, contains('shouldShowLocalPermissionBanner('));
      expect(src, contains('kLocalPermissionBannerDismissedKey'));
      expect(src, contains("tr('Bỏ qua')"));
      expect(src, contains('TvPill('));
      expect(src, contains('isTv || kIsTvBuild'));
      expect(src, contains('YomiPrefs.set(kLocalPermissionBannerDismissedKey, true)'));
    });

    test('en.json already includes Bỏ qua translation key', () {
      final en = Map<String, dynamic>.from(
        jsonDecode(File('assets/yomihub_i18n/en.json').readAsStringSync())
            as Map,
      );
      expect(en['Bỏ qua'], 'Skip');
    });
  });
}
