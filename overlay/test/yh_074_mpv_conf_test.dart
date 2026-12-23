import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/mpv_conf_fix.dart';

void main() {
  test('bỏ dòng glsl-shaders rỗng, giữ các dòng khác', () {
    expect(withoutEmptyShaderList('glsl-shaders=""'), '# glsl-shaders=""');
    expect(
      withoutEmptyShaderList('profile=fast\r\nglsl-shaders=\r\nhwdec=no\r\n'),
      'profile=fast\r\n# glsl-shaders=\r\nhwdec=no\r\n',
    );
    expect(withoutEmptyShaderList("glsl-shader = ''"), "# glsl-shader = ''");
  });

  test('không đụng tệp người dùng tự đặt shader, chú thích hoặc tệp trống', () {
    for (final conf in [
      '',
      '# glsl-shaders=""',
      'glsl-shaders="~~/shaders/FSR.glsl"',
      'glsl-shaders=""\nglsl-shaders-append=~~/shaders/FSR.glsl',
    ]) {
      expect(withoutEmptyShaderList(conf), isNull, reason: conf);
    }
  });

  test('sửa tệp đã có trên máy, lần sau không ghi lại', () async {
    final dir = await Directory.systemTemp.createTemp('yh_mpv');
    addTearDown(() => dir.delete(recursive: true));
    await repairMpvConf(dir); // chưa có tệp
    final file = File('${dir.path}/mpv.conf')..writeAsStringSync('glsl-shaders=""');
    await repairMpvConf(dir);
    expect(file.readAsStringSync(), '# glsl-shaders=""');
    await repairMpvConf(dir);
    expect(file.readAsStringSync(), '# glsl-shaders=""');
  });

  test('nút xoá shader làm rỗng danh sách thật, sửa cả script đã có trên máy', () async {
    const old = 'function clear_anime()\r\n    mp.set_property("glsl-shaders", "")\r\nend\r\n';
    const now = 'function clear_anime()\r\n    mp.commandv("change-list", "glsl-shaders", "clr", "")\r\nend\r\n';
    expect(withRealShaderClear(old), now);
    expect(withRealShaderClear(now), isNull);

    final dir = await Directory.systemTemp.createTemp('yh_mpv');
    addTearDown(() => dir.delete(recursive: true));
    Directory('${dir.path}/scripts').createSync();
    final file = File('${dir.path}/scripts/init_shader_functions.lua')..writeAsStringSync(old);
    await repairMpvConf(dir);
    expect(file.readAsStringSync(), now);
  });

  test('gói cấu hình đi kèm không còn dòng gây đen hình', () {
    final zip = ZipDecoder().decodeBytes(File('assets/mangayomi_mpv.zip').readAsBytesSync());
    final conf = zip.files.singleWhere((f) => f.name == 'mpv.conf');
    expect(withoutEmptyShaderList(String.fromCharCodes(conf.content as List<int>)), isNull);
    final script = zip.files.singleWhere((f) => f.name.endsWith('init_shader_functions.lua'));
    final lua = String.fromCharCodes(script.content as List<int>);
    expect(lua, contains('"glsl-shaders", "clr"'));
    expect(withRealShaderClear(lua), isNull);
    expect(zip.files.where((f) => f.name.endsWith('.glsl')).length, greaterThan(40));
  });
}
