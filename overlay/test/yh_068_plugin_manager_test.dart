// YomiHub 0.6.8 – feature plugin data manager (manifest validation).
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/plugins/plugin_manager.dart';

void main() {
  test('7 plugins with unique ids and repos under YomiHub-Project', () {
    final ids = YomiPluginManager.plugins.map((p) => p.id).toSet();
    expect(ids.length, 7);
    expect(ids, contains('yomi-vpn'));
    expect(YomiPluginManager.plugins.first.manifestUrl,
        'https://raw.githubusercontent.com/YomiHub-Project/YomiHub-Plugin-Filter/main/manifest.json');
  });

  test('safePath rejects traversal and absolute paths', () {
    expect(YomiPluginManager.safePath('data/booru_sites.json'), isTrue);
    expect(YomiPluginManager.safePath('../secrets.json'), isFalse);
    expect(YomiPluginManager.safePath('data/../../x'), isFalse);
    expect(YomiPluginManager.safePath('/etc/passwd'), isFalse);
    expect(YomiPluginManager.safePath(r'C:\x.json'), isFalse);
    expect(YomiPluginManager.safePath('data//x.json'), isFalse);
  });

  test('validateManifest checks id, version, minAppVersion and files', () {
    Map<String, dynamic> m({String id = 'yomi-vpn', String min = '0.6.8', List? files}) => {
          'id': id,
          'version': '0.6.8',
          'minAppVersion': min,
          'dataFiles': files ?? [
            {'path': 'data/vpn_presets.json', 'size': 10, 'sha256': 'ab'}
          ],
        };
    expect(YomiPluginManager.validateManifest(m(), 'yomi-vpn', '0.6.8'), isNull);
    expect(YomiPluginManager.validateManifest(m(id: 'other'), 'yomi-vpn', '0.6.8'), isNotNull);
    expect(YomiPluginManager.validateManifest(m(min: '0.7.0'), 'yomi-vpn', '0.6.8'), contains('0.7.0'));
    expect(
        YomiPluginManager.validateManifest(
            m(files: [
              {'path': '../x', 'size': 1, 'sha256': 'a'}
            ]),
            'yomi-vpn',
            '0.6.8'),
        contains('không an toàn'));
  });
}
