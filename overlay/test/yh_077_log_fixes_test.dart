import 'package:mangayomi/yomihub/player/yomi_shorts.dart' show shortHasNoStream;
// YomiHub 0.7.7 – errors found in the log of 01/01/2027.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/vbook/vbook_bridge.dart';

const _check = r'''
const fs = require('fs'), vm = require('vm');
const src = fs.readFileSync(process.argv[2], 'utf8');
const from = src.indexOf('const __VB_KW'), to = src.indexOf('/* =========================== async array helpers');
const ctx = {};
vm.createContext(ctx);
vm.runInContext(src.slice(from, to) + ';globalThis.tr = __vbTranspile;', ctx);
for (const c of JSON.parse(process.argv[3])) console.log(ctx.tr(c).code);
''';

void main() {
  test('vBook: a request kept in a variable is awaited (210CB)', () async {
    expect(VBookBridge.runtimeRev, greaterThanOrEqualTo(5));
    final ProcessResult v;
    try {
      v = await Process.run('node', ['--version']);
    } on ProcessException {
      markTestSkipped('no node on this machine');
      return;
    }
    expect(v.exitCode, 0);
    final dir = Directory.systemTemp.createTempSync('yh077');
    addTearDown(() => dir.deleteSync(recursive: true));
    final js = File('${dir.path}/check.cjs')..writeAsStringSync(_check);
    final r = await Process.run('node', [
      js.path,
      'assets/yomihub_extensions/vbook.js',
      '["function a(u){var req=Http.get(u).headers({});var d=req.html();return d.select(1)}",'
          '"function b(r){return r.json()}",'
          '"function c(){java.lang.Thread.sleep(5)}",'
          '"function a(u){var r=Http.get(u);function b(r){return r.json()}return r.html()}",'
          '"function a(u){var q=1,x=y=(Http.get(u));return x.html()}"]',
    ]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    final out = '${r.stdout}'.trim().split(RegExp(r'\r?\n'));
    expect(out[0], 'async function a(u){var req=Http.get(u).headers({});var d=(await req.html());return d.select(1)}');
    expect(out[1], 'function b(r){return r.json()}', reason: 'a plain parameter is left alone');
    expect(out[2], 'async function c(){(await java.lang.Thread.sleep(5))}');
    expect(out[3], contains('function b(r){return r.json()}'), reason: 'a parameter hides the outer request');
    expect(out[3], contains('return (await r.html())'));
    expect(out[4], contains('return (await x.html())'));
  });

  test('both bridges drop a byte-order mark before the extension reads JSON (CBHentai)', () {
    for (final f in [
      'packages/m_extension_server/android/src/main/kotlin/eu/kanade/tachiyomi/network/YomiNet.kt',
      'tools/yomihub_bridge/src/main/kotlin/yomihub/bridge/YomiNet.kt',
    ]) {
      final s = File(f).readAsStringSync();
      expect(s, contains('it.interceptors().add(0, bomInterceptor)'), reason: f);
    }
  });

  test('a short without a film is told apart from a failure', () {
    expect(shortHasNoStream('Exception: Không tìm thấy luồng video trực tiếp'), isTrue);
    expect(shortHasNoStream('No video found'), isTrue);
    expect(shortHasNoStream('HTTP 403'), isFalse);
    expect(shortHasNoStream('TimeoutException after 0:00:30'), isFalse);
  });
}
