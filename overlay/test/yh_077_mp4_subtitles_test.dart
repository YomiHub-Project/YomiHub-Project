import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/download_manager/m_downloader.dart';

void main() {
  test('phụ đề có sẵn nội dung được ghi thẳng, phụ đề hỏng không làm mất phim', () async {
    final dir = await Directory.systemTemp.createTemp('yh-mp4-sub-');
    addTearDown(() => dir.delete(recursive: true));
    const text = 'WEBVTT\n\n00:01.000 --> 00:02.000\nXin chào\n';
    File('${dir.path}/Tiếng Việt.srt').createSync(); // left by 0.7.6
    await MDownloader.saveSubtitles([
      Track(file: text, label: 'Tiếng Việt'),
      Track(file: '', label: 'Trống'),
      Track(file: 'https:// không phải địa chỉ', label: 'Hỏng'),
      Track(file: text, label: 'Tiếng Việt'),
      Track(file: text, label: 'a/b: c'),
    ], dir.path);
    final names = [for (final f in dir.listSync()) f.uri.pathSegments.last]..sort();
    expect(names, ['Tiếng Việt 2.srt', 'Tiếng Việt.srt', 'a b c.srt']..sort());
    expect(await File('${dir.path}/Tiếng Việt.srt').readAsString(), text);
  });
}
