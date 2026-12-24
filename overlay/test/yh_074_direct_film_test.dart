import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('yh_film'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<(Object?, List<String>)> run(http.StreamedResponse Function() reply) async {
    final port = ReceivePort();
    await processFileDownload(
      FileDownloadParams(
        pageUrls: [PageUrl('http://host.test/v', fileName: '${dir.path}/1.mp4')],
        concurrentDownloads: 1,
        itemType: ItemType.anime,
      ),
      port.sendPort,
      MockClient.streaming((_, _) async => reply()),
    );
    final last = await port.firstWhere(
      (m) => m is DownloadComplete || m is DownloadPoolException,
    );
    return (last as Object?, [for (final f in dir.listSync()) f.uri.pathSegments.last]);
  }

  http.StreamedResponse body(List<int> bytes, {int? length}) =>
      http.StreamedResponse(Stream.value(bytes), 200, contentLength: length);

  test('a whole film is kept under its own name', () async {
    final (result, files) = await run(() => body(List.filled(500, 1), length: 500));
    expect(result, isA<DownloadComplete>());
    expect(files, ['1.mp4']);
  });

  test('a cut-off film is an error and leaves nothing behind', () async {
    final (result, files) = await run(() => body(List.filled(200, 1), length: 500));
    expect('$result', contains('200 of 500'));
    expect(files, isEmpty);
  });

  test('a playlist saved as a film is an error', () async {
    final (result, files) = await run(() => body('#EXTM3U\n#EXTINF:4,\n1.png'.codeUnits));
    expect('$result', contains('host.test did not return a video file'));
    expect(files, isEmpty);
  });
}
