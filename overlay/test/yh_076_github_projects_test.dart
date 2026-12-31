import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/about/github_projects.dart';

void main() {
  const groupTitle076 = 'Webview Video Player & dự án bổ sung 0.7.6';

  const expected076Urls = <String>[
    'https://github.com/Rubikal/awesome-video-webview',
    'https://github.com/yh-luo/webviewtube',
    'https://github.com/cprcrack/VideoEnabledWebView',
    'https://github.com/hxh19950701/WebViewTvLive',
    'https://github.com/sampotts/plyr',
    'https://github.com/DIYgod/DPlayer',
    'https://github.com/zhihu/griffith',
    'https://github.com/bytedance/xgplayer',
    'https://github.com/Kotatsu-Redo/Kotatsu-Redo',
    'https://github.com/videolan/vlc-android',
    'https://github.com/mihonapp/mihon',
  ];

  const skipped076Urls = <String>[
    'https://github.com/Ritikrai09/webview_video_player',
    'https://github.com/iandroids/VideoEnabledWebView',
    'https://github.com/phobal/ivideo',
    'https://github.com/sparkfabrik/webview-video-player',
    'https://github.com/miyomiorg/Miyomi',
  ];

  String normalize(String url) => url.trim().replaceAll(RegExp(r'/+$'), '').toLowerCase();

  final ghRepoPattern = RegExp(r'^https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$');

  test('0.7.6: new group exists with all verified alive repos and valid URL format', () {
    final matchingGroups = yomiGithubProjects.where((g) => g.title == groupTitle076).toList();
    expect(matchingGroups.length, 1);

    final addedUrls = [for (final p in matchingGroups.single.items) ...p.urls];
    for (final u in expected076Urls) {
      expect(addedUrls, contains(u));
    }
    for (final u in skipped076Urls) {
      expect(addedUrls.map(normalize), isNot(contains(normalize(u))));
    }
    for (final u in addedUrls) {
      expect(
        ghRepoPattern.hasMatch(u),
        isTrue,
        reason: 'Invalid GitHub repo URL format: $u',
      );
    }
  });

  test('0.7.6: no duplicate GitHub URLs introduced by 0.7.6 additions', () {
    final addedNorm = <String>[];
    final existingNorm = <String>{};

    for (final g in yomiGithubProjects) {
      for (final p in g.items) {
        for (final u in p.urls) {
          final n = normalize(u);
          if (g.title == groupTitle076) {
            addedNorm.add(n);
          } else {
            existingNorm.add(n);
          }
        }
      }
    }

    // No internal duplicates within the 0.7.6 group.
    expect(addedNorm.toSet().length, addedNorm.length);

    // None of the 0.7.6 additions duplicate any pre-existing entry.
    for (final n in addedNorm) {
      expect(
        existingNorm.contains(n),
        isFalse,
        reason: '0.7.6 URL duplicates an existing entry: $n',
      );
    }
  });

  test('0.7.6: banned repos are absent across catalog and 0.7.6 repo names are clean', () {
    final allUrls = [
      for (final g in yomiGithubProjects)
        for (final p in g.items) ...p.urls,
    ];
    for (final u in allUrls) {
      expect(
        RegExp(r'winrar-keygen|\bkeygen\b|\bwarez\b', caseSensitive: false).hasMatch(u),
        isFalse,
        reason: 'Banned URL found: $u',
      );
    }

    final addedUrls = [
      for (final g in yomiGithubProjects)
        if (g.title == groupTitle076)
          for (final p in g.items) ...p.urls,
    ];
    final badRepoName = RegExp(
      r'/(?:[^/]*(?:keygen|crack|hacking|0day|amsi_bypass|warez)[^/]*)$',
      caseSensitive: false,
    );
    for (final u in addedUrls) {
      expect(
        badRepoName.hasMatch(u),
        isFalse,
        reason: 'Unsuitable 0.7.6 repo name: $u',
      );
    }
  });
}
