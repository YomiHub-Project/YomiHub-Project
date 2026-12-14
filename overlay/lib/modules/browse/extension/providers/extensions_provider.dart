import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'extensions_provider.g.dart';

@riverpod
Stream<List<Source>> getExtensionsStream(Ref ref, ItemType itemType) {
  // 0.7.2: trả thẳng luồng Isar (không async* + yield*) – Windows tràn ngăn xếp.
  return sourceRepository.watchActiveVisibleByItemType(itemType);
}
