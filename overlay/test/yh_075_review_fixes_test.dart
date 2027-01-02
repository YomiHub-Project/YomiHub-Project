// YomiHub 0.7.5 r2 – Nhóm F: unit tests for pure-Dart review fixes.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/fetch_subtitles.dart';
import 'package:yomihub_plugin_paper_bookcase/yomihub_plugin_paper_bookcase.dart';

void main() {
  group('parseTheSubtitleDb null season/episode handling', () {
    test('omits null labels instead of rendering Snull / Enull', () {
      final res = parseTheSubtitleDb({
        'title': {'name': 'Demo Show'},
        'seasons': [
          {
            'season': null,
            'subtitles': {
              'items': [
                {
                  'id': 1,
                  'download_url': 'https://example.com/s_null.srt',
                  'language': 'en',
                  'release_name': 'Season Pack',
                },
              ],
            },
            'episodes': [
              {
                'season': null,
                'episode': 3,
                'subtitles': {
                  'items': [
                    {
                      'id': 2,
                      'download_url': 'https://example.com/e3.srt',
                      'language': 'vi',
                      'release_name': 'Ep Release',
                    },
                  ],
                },
              },
              {
                'season': 2,
                'episode': null,
                'subtitles': {
                  'items': [
                    {
                      'id': 3,
                      'download_url': 'https://example.com/s2.srt',
                      'language': 'vi',
                      'release_name': 'Special Release',
                    },
                  ],
                },
              },
            ],
          },
        ],
      });

      expect(res, hasLength(3));
      expect(res[0].name, 'Ep Release · E03');
      expect(res[1].name, 'Special Release · S02');
      expect(res[2].name, 'Season Pack');
      for (final item in res) {
        expect(item.name?.contains('null') ?? false, isFalse);
      }
    });

    test('keeps standard SxxEyy label when both season and episode exist', () {
      final res = parseTheSubtitleDb({
        'title': {'name': 'Demo Show'},
        'seasons': [
          {
            'season': 1,
            'episodes': [
              {
                'episode': 5,
                'subtitles': {
                  'items': [
                    {
                      'id': 10,
                      'download_url': 'https://example.com/s01e05.srt',
                      'language': 'vi',
                      'release_name': 'Demo.Show.WEB-DL',
                    },
                  ],
                },
              },
            ],
          },
        ],
      });

      expect(res, hasLength(1));
      expect(res.first.name, 'Demo.Show.WEB-DL · S01E05');
    });
  });

  group('BookshelfStore.isCsvHeaderRow edge cases', () {
    test('does not swallow a headerless first data row starting with "Tên bộ"', () {
      expect(BookshelfStore.isCsvHeaderRow(['Tên bộ lạc', '1-5']), isFalse);
      expect(BookshelfStore.isCsvHeaderRow(['Ten bo', '2']), isFalse);
    });

    test('still recognizes legacy Vietnamese and English headers', () {
      expect(BookshelfStore.isCsvHeaderRow(['Tên bộ', 'Tập']), isTrue);
      expect(BookshelfStore.isCsvHeaderRow(['Ten bo', 'Tap']), isTrue);
      expect(BookshelfStore.isCsvHeaderRow(['Series title', 'Volume']), isTrue);
    });
  });
}
