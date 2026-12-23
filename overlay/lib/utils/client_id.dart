import 'dart:math';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

/// Generates a `clientId`: a value made once when a synced row is created,
/// then only ever compared, never regenerated for that row again (see
/// docs/sync_api.md in the sync server repo for the wire contract this
/// backs).
///
/// Kept within 2^52 so two devices that create rows on their own, before
/// ever syncing with each other, almost never collide by accident, while
/// staying well under Dart/JS's safe integer range (2^53 - 1) so the value
/// survives a JSON round trip through the server without precision loss.
final _random = Random.secure();

const _maxClientId = 0xFFFFFFFFFFFFF; // 2^52 - 1

int generateClientId() {
  // Random.secure() only hands out 32 bits at a time, so two calls are
  // combined to fill the wider range instead of wasting the extra headroom.
  final high = _random.nextInt(1 << 32);
  final low = _random.nextInt(1 << 32);
  final combined = (high << 32) | low;
  // & keeps this positive and within _maxClientId regardless of how the
  // bits landed above.
  final value = combined & _maxClientId;
  // 0 is reserved as "not yet assigned" throughout the sync code, so never hand it out.
  return value == 0 ? 1 : value;
}

/// Assigns a `clientId` to every synced row that doesn't have one yet: both
/// pre-existing rows from before this field existed, and any created during
/// the current session. Cheap to call often - `clientId` is indexed, so once
/// caught up this is just six empty indexed lookups.
///
/// Called once at app startup (covers old data promptly), and again right
/// before a sync's upload is built (covers a row made earlier in the same
/// session, which startup's sweep couldn't have seen yet).
///
/// 0.7.4: reads through the index and works [_backfillChunk] rows at a time,
/// off the UI thread. It used to be six synchronous full-table scans and one
/// synchronous transaction during launch, with a frozen screen for as long as
/// they took. Each chunk is read inside its own write transaction, so a row
/// changed meanwhile is never overwritten with an older copy.
Future<void> backfillMissingClientIds() async {
  await _backfill(
    () => isar.categorys.where().clientIdIsNull().limit(_backfillChunk).findAll(),
    (row) => row.clientId = generateClientId(),
    isar.categorys.putAll,
  );
  await _backfill(
    () => isar.mangas.where().clientIdIsNull().limit(_backfillChunk).findAll(),
    (row) => row.clientId = generateClientId(),
    isar.mangas.putAll,
  );
  await _backfill(
    () => isar.chapters.where().clientIdIsNull().limit(_backfillChunk).findAll(),
    (row) => row.clientId = generateClientId(),
    isar.chapters.putAll,
  );
  await _backfill(
    () => isar.tracks.where().clientIdIsNull().limit(_backfillChunk).findAll(),
    (row) => row.clientId = generateClientId(),
    isar.tracks.putAll,
  );
  await _backfill(
    () => isar.historys.where().clientIdIsNull().limit(_backfillChunk).findAll(),
    (row) => row.clientId = generateClientId(),
    isar.historys.putAll,
  );
  await _backfill(
    () => isar.updates.where().clientIdIsNull().limit(_backfillChunk).findAll(),
    (row) => row.clientId = generateClientId(),
    isar.updates.putAll,
  );
}

const _backfillChunk = 500;

Future<void> _backfill<T>(
  Future<List<T>> Function() missing,
  void Function(T row) assign,
  Future<List<int>> Function(List<T> rows) putAll,
) async {
  // Nothing to do on nearly every launch: don't take the write lock for it.
  if ((await missing()).isEmpty) return;
  while (true) {
    final done = await isar.writeTxnQ(() async {
      final rows = await missing();
      rows.forEach(assign);
      await putAll(rows);
      return rows.length;
    });
    if (done < _backfillChunk) return;
  }
}
