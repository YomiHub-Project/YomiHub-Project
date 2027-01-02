import 'package:mangayomi/modules/widgets/app_ui_scale.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/main.dart' show webViewEnvironment;
import 'package:mangayomi/modules/more/settings/reader/providers/reader_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart' as platform;
import 'package:mangayomi/yomihub/browser/webview_safe.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:yomihub_plugin_play_books/yomihub_plugin_play_books.dart';

/// 0.5.7 (YomiHub Update: công tắc Google Play Books nằm ngay trong
/// "Bật/Tắt tính năng & Nguồn mở rộng"): the one place that turns the
/// feature on/off – the preference and the hidden navigation item together.
Future<void> setPlayBooksEnabled(WidgetRef ref, bool on) async {
  await YomiPrefs.set('playBooksEnabled', on);
  final list = [...ref.read(hideItemsStateProvider)]
    ..remove(YomiPlayBooks.route);
  if (!on) list.add(YomiPlayBooks.route);
  ref.read(hideItemsStateProvider.notifier).set(list);
}

class _AppPlayBooksWebViewController implements PlayBooksWebViewController {
  _AppPlayBooksWebViewController(this._c);

  final InAppWebViewController _c;

  @override
  Future<void> loadUrl(String url) =>
      _c.loadUrl(urlRequest: URLRequest(url: WebUri(url)));

  @override
  Future<void> reload() => _c.reload();

  @override
  Future<bool> safeCanGoBack() => _c.safeCanGoBack();

  @override
  Future<void> safeGoBack() => _c.safeGoBack();

  @override
  Future<Uri?> getUrl() async => await _c.getUrl();

  @override
  Future<void> setDesktopMode({
    required bool desktop,
    required String userAgent,
  }) =>
      _c.setSettings(
        settings: InAppWebViewSettings(
          userAgent: desktop ? userAgent : '',
          preferredContentMode: desktop
              ? UserPreferredContentMode.DESKTOP
              : UserPreferredContentMode.RECOMMENDED,
        ),
      );
}

class _AppPlayBooksHost extends PlayBooksHost {
  const _AppPlayBooksHost();

  @override
  String translate(String vi, [Map<String, Object?>? args]) => tr(vi, args);

  @override
  bool get isTv => platform.kIsTvBuild || platform.isTv;

  @override
  T getPref<T>(String key, T def) => YomiPrefs.get<T>(key, def);

  @override
  Future<void> setPref(String key, Object? value) => YomiPrefs.set(key, value);

  @override
  Widget buildWithEnabled(
    BuildContext context,
    Widget Function(
      BuildContext context,
      bool enabled,
      ValueChanged<bool> setEnabled,
    ) builder,
  ) {
    return Consumer(
      builder: (ctx, ref, _) {
        final hidden = ref.watch(hideItemsStateProvider);
        return ValueListenableBuilder<int>(
          valueListenable: YomiPrefs.changes,
          builder: (c, _, _) {
            final on = YomiPlayBooks.enabled &&
                !hidden.contains(YomiPlayBooks.route);
            return builder(
              c,
              on,
              (v) => unawaited(setPlayBooksEnabled(ref, v)),
            );
          },
        );
      },
    );
  }

  @override
  Future<void> openSettings(BuildContext context) =>
      context.push('/playBooksSettings');

  @override
  Widget buildWebView({
    required String initialUrl,
    required bool desktopMode,
    required String desktopUserAgent,
    required void Function(PlayBooksWebViewController controller) onCreated,
    required void Function(double progress) onProgressChanged,
    required Future<bool> Function(Uri uri) allowNavigation,
    required Future<void> Function(Uri? uri) onLoadStop,
  }) {
    return AppUiNative(child: InAppWebView(
      webViewEnvironment: Platform.isWindows ? webViewEnvironment : null,
      initialUrlRequest: URLRequest(url: WebUri(initialUrl)),
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        domStorageEnabled: true,
        databaseEnabled: true,
        thirdPartyCookiesEnabled: true,
        useShouldOverrideUrlLoading: true,
        mediaPlaybackRequiresUserGesture: false,
        supportZoom: true,
        builtInZoomControls: true,
        displayZoomControls: false,
        userAgent: desktopMode ? desktopUserAgent : '',
        preferredContentMode: desktopMode
            ? UserPreferredContentMode.DESKTOP
            : UserPreferredContentMode.RECOMMENDED,
        useWideViewPort: true,
        loadWithOverviewMode: true,
      ),
      onWebViewCreated: (c) => onCreated(_AppPlayBooksWebViewController(c)),
      onProgressChanged: (_, p) => onProgressChanged(p / 100),
      shouldOverrideUrlLoading: (c, a) async {
        final u = a.request.url;
        if (u == null) return NavigationActionPolicy.ALLOW;
        final allow = await allowNavigation(u);
        return allow
            ? NavigationActionPolicy.ALLOW
            : NavigationActionPolicy.CANCEL;
      },
      onLoadStop: (c, u) => onLoadStop(u),
    ));
  }
}

/// Wires the host app implementations for `yomihub_plugin_play_books`.
/// Call once during startup before `runApp`.
void configureYomiPlayBooksHost() {
  PlayBooksHostRegistry.configure(const _AppPlayBooksHost());
}
