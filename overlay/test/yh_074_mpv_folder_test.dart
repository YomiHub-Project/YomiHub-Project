import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root, shared, private;
  setUp(() {
    root = Directory.systemTemp.createTempSync('yh_mpv');
    shared = Directory(p.join(root.path, 'shared'));
    private = Directory(p.join(root.path, 'private'));
  });
  tearDown(() => root.deleteSync(recursive: true));

  Future<String> pick(bool writable) async =>
      (await StorageProvider.pickMpvDirectory(
        shared: shared,
        private: private,
        sharedWritable: writable,
      )).path;
  void config(Directory d) {
    d.createSync(recursive: true);
    File(p.join(d.path, 'mpv.conf')).writeAsStringSync('');
  }

  test('no access to shared storage: the app folder is made and used', () async {
    expect(await pick(false), private.path);
    expect(private.existsSync(), isTrue);
  });

  test('access: the shared folder, as before', () async {
    shared.createSync();
    expect(await pick(true), shared.path);
  });

  test('access granted later keeps the filled folder, the user config wins', () async {
    shared.createSync();
    config(private);
    expect(await pick(true), private.path);
    config(shared);
    expect(await pick(true), shared.path);
    expect(await pick(false), private.path);
  });
}
