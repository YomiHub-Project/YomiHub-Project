import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/yomihub/merge/chapter_origins.dart';

void main() {
  group('0.7.1 Backup restore UI yield & batching', () {
    test('runRestoreInBatches processes all items in chunks and yields between batches', () async {
      final items = List<int>.generate(1205, (i) => i);
      final processed = <int>[];
      final batchSizes = <int>[];
      var yieldCount = 0;
      var eventLoopRanBetweenBatches = false;

      await runRestoreInBatches<int>(
        items,
        batchSize: 300,
        onBatch: (batch) {
          batchSizes.add(batch.length);
          processed.addAll(batch);
          if (batchSizes.length == 1) {
            Future<void>.delayed(Duration.zero, () {
              eventLoopRanBetweenBatches = true;
            });
          }
        },
        yieldFrame: () async {
          yieldCount++;
          await Future<void>.delayed(Duration.zero);
        },
      );

      expect(processed, items);
      expect(batchSizes, [300, 300, 300, 300, 5]);
      expect(yieldCount, 4);
      expect(eventLoopRanBetweenBatches, isTrue);
    });

    test('ChapterOrigins.remap preserves idMap remapping across batched merge', () {
      final remapped = ChapterOrigins.remap(
        {
          '10': {'sourceId': 42, 'source': 'SrcA', 'lang': 'vi', 'chapterUrl': '/c1'},
        },
        idMap: {10: 5001},
      );
      expect(remapped.containsKey('5001'), isTrue);
      expect(remapped['5001']?['sourceId'], 42);
    });

    test('restore.dart uses runAsync + runRestoreInBatches and preserves ChapterOrigins & YomiBackupExtras', () {
      final src = File('lib/modules/more/data_and_storage/providers/restore.dart').readAsStringSync();
      expect(src, contains('restoreRepository.runAsync'));
      expect(src, contains('_installBackupExtensionsBatched'));
      expect(src, contains('_mergeMangayomiBackupBatched'));
      expect(src, contains('Future<void>.delayed(Duration.zero)'));
      expect(src, contains('ChapterOrigins.restore'));
      expect(src, contains('YomiBackupExtras.restore'));
    });
  });
}
