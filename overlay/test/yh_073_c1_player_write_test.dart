import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String source(List<String> segments) =>
    File(segments.join(Platform.pathSeparator)).readAsStringSync();

void main() {
  test('periodic playback uses queued async write while legacy save stays intact', () {
    final repo = source(['lib', 'repositories', 'chapter_repository.dart']);
    final controller = source([
      'lib', 'modules', 'anime', 'providers',
      'anime_player_controller_provider.dart',
    ]);
    final view = source(['lib', 'modules', 'anime', 'anime_player_view.dart']);
    final asyncStart = repo.indexOf('Future<void> savePlaybackPositionAsync(');
    final asyncEnd = repo.indexOf('  void saveSync(', asyncStart);
    expect(asyncStart, greaterThanOrEqualTo(0));
    expect(asyncEnd, greaterThan(asyncStart));
    final asyncBody = repo.substring(asyncStart, asyncEnd);
    expect(asyncBody, contains('isar.writeTxnQ('));
    expect(asyncBody, contains('await isar.chapters.put(chapter)'));
    expect(asyncBody, isNot(contains('putSync(')));
    final oldStart = controller.indexOf('  void setCurrentPosition(');
    final newStart = controller.indexOf('  Future<void> saveCurrentPositionAsync(');
    expect(oldStart, greaterThanOrEqualTo(0));
    expect(newStart, greaterThan(oldStart));
    final legacy = controller.substring(oldStart, newStart);
    final periodic = controller.substring(newStart);
    expect(legacy, contains('chapterRepository.findByIdSync('));
    expect(legacy, contains('.save(ep)'));
    expect(periodic, contains('await chapterRepository.findById('));
    expect(periodic, contains('if (ep == null) return;'));
    expect(periodic, contains('.savePlaybackPositionAsync(ep)'));
    expect(view, contains('Timer.periodic(const Duration(seconds: 3)'));
    expect(view, contains('await dbWriteQueue.flush()'));
  });
}
