import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/about/github_projects.dart';

void main() {
  test('mọi ngôn ngữ có cùng bộ khoá và cùng biến {p0}', () {
    Map<String, dynamic> read(File f) => jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final vars = RegExp(r'\{\w+\}');
    Set<String?> of(String s) => vars.allMatches(s).map((m) => m[0]).toSet();
    final files = Directory('assets/yomihub_i18n').listSync().whereType<File>().toList();
    final en = read(files.singleWhere((f) => f.path.endsWith('en.json')));
    expect(files, hasLength(66));
    for (final f in files) {
      final table = read(f);
      expect(table.keys.toSet().difference(en.keys.toSet()), isEmpty, reason: f.path);
      expect(en.keys.toSet().difference(table.keys.toSet()), isEmpty, reason: f.path);
      for (final e in table.entries) {
        expect(of('${e.value}').difference(of(e.key)), isEmpty, reason: '${f.path}: ${e.key}');
      }
    }
    // Chuỗi gọi qua biến, máy quét tr('...') không thấy.
    for (final g in yomiGithubProjects) {
      for (final s in [g.title, for (final p in g.items) p.scopeNote]) {
        if (s == null || !RegExp('[ăâđêôơưà-ỹ]').hasMatch(s)) continue;
        expect(en, contains(s));
      }
    }
  });
}
