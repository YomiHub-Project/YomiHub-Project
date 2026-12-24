import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';

Source? getSource(
  String lang,
  String name,
  int? sourceId, {
  bool installedOnly = false,
}) {
  try {
    // The exact id can be gone - e.g. the same source got reinstalled from a
    // different repo (mangayomi-native vs. Mihon/ApkBridge), which generates a
    // different id for what's still the same source. The lookup then falls back
    // to name+lang, same as when a manga was never bound to a source id at all.
    return sourceRepository.findRunnable(
      lang,
      name,
      sourceId,
      installedOnly: installedOnly,
    );
  } catch (_) {
    return null;
  }
}
