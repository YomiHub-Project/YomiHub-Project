import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'isar_providers.g.dart';

@riverpod
Stream<List<Category>> getMangaCategorieStream(
  Ref ref, {
  required ItemType itemType,
}) {
  // 0.7.2: không async* + yield* (Windows tràn ngăn xếp).
  return categoryRepository.watchByItemTypeSimple(itemType);
}
