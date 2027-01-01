import 'package:mangayomi/eval/model/filter.dart';

/// Picks [genre] in [filters], in a group of checkboxes or tri-states or among
/// the options of a select filter, ignoring case and outer whitespace.
/// Returns whether a matching filter entry was found and updated.
bool selectGenreFilter(List<dynamic> filters, String genre) {
  final name = genre.trim().toLowerCase();
  if (name.isEmpty) return false;
  bool isGenre(String filterName) => filterName.trim().toLowerCase() == name;

  for (final filter in filters) {
    if (filter is GroupFilter) {
      for (final entry in filter.state) {
        if (entry is CheckBoxFilter && isGenre(entry.name)) {
          entry.state = true;
          return true;
        }
        if (entry is TriStateFilter && isGenre(entry.name)) {
          entry.state = 1;
          return true;
        }
      }
    } else if (filter is SelectFilter) {
      final index = filter.values.indexWhere(
        (option) => option is SelectFilterOption && isGenre(option.name),
      );
      if (index != -1) {
        filter.state = index;
        return true;
      }
    }
  }
  return false;
}

/// Returns true when a `/mangaHomeGenre` navigation carries no genre and
/// should open search mode (e.g. from the source overview search button).
bool shouldOpenGenreAsSearch(String? genre) =>
    genre == null || genre.trim().isEmpty;

/// True when the text search a genre fell back to is still untouched once the
/// real filters finish loading: submitted query and the text in the box both
/// still equal the genre. Typing something else (even without submitting it)
/// must not be overwritten by the late genre filter.
bool shouldApplyGenreAfterFilterLoad({
  required String? genre,
  required bool isSearch,
  required String query,
  required String typedText,
}) {
  final g = genre?.trim() ?? '';
  return g.isNotEmpty &&
      isSearch &&
      query == g &&
      typedText.trim() == g;
}
