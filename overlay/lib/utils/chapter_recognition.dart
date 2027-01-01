import 'package:mangayomi/utils/log/logger.dart';

class ChapterRecognition {
  // YomiHub 0.7.7: "\b" only knows a-z, so it saw a word start inside
  // Vietnamese words ("Đặc biệt 2" gave season 2 and no number). Words now start
  // where no letter or digit of any language stands before them.
  static const _start = r"(?<![\p{L}\p{M}\p{N}_])";
  // "T2" is a season in Spanish only when an episode follows ("T2 E5"); in
  // Vietnamese "T7" is short for "Tập 7".
  static const _tSeason =
      r"t(?=[.:]?\s*[0-9]+[\s.:/]*(?:e|[eé]p|eps|epi|[eé]pis[oó]d\p{L}*|cap|cap[ií]tulo)[\s.:]*[0-9])";
  static final _unwanted = RegExp(
    "$_start(?:v|ver|vol|version|volume|season|staffel|saison|temporada|s|$_tSeason)"
    r"[^\p{L}]?[0-9]+",
    unicode: true,
  );
  static final _unwantedWhiteSpace = RegExp(r"\s(?=extra|special|omake)");
  static final _seasonKeyword = RegExp(
    "$_start(?:(?:staffel|season|saison|temporada|s)|$_tSeason[.:]?)"
    r"\s*([0-9]+)",
    unicode: true,
  );
  static final _episodeKeyword = RegExp(
    "$_start(?:folge|[eé]pis[oó]d(?:e|io)|cap[ií]tulo|cap\\.|[eé]p[is]?"
    // "e" and a bare "cap" only right after a season ("T2 E5", "T2 Cap 3"):
    // "The Red Cap 2" is not chapter 2.
    r"|[ts][.:]?\s*[0-9]+[\s.:/]*(?:e|cap))"
    // One letter on its own ("E05a") or a known word; "Ep 12v2" and
    // "S01E05END" stay 12 and 5.
    r"[\s.:]*([0-9]+)(\.[0-9]+)?(\.?(?:extra|omake|special|[a-z](?![a-z0-9])))?",
    unicode: true,
  );
  // "ch." or the whole word, so "Tập 2 - Chương: 10" is chapter 10. "Huy
  // chương" (medal) is not a chapter.
  static final _chNotation = RegExp(
    r"(?:(?<![\p{L}\p{M}])ch\.|"
    "$_start(?<!huy )(?:chapter|chapitre|chap|chương|chuong))"
    r"[\s.:]*([0-9]+)(\.[0-9]+)?(\.?[a-z]+)?",
    unicode: true,
  );
  // "Tomo 3 Cap 12": tried after "chapter", so "Chapter 10: The Red Cap 2"
  // stays 10; "Tập 10: Cap 2" stays 10 too.
  static final _bareCap = RegExp(
    "$_start(?<!$_start(?:tập|tap)\\s*[0-9]+[^0-9]*)cap"
    r"[\s.:]*([0-9]+)(\.[0-9]+)?(\.?[a-z]+)?",
    unicode: true,
  );
  static final _bareNumber = RegExp(r"([0-9]+)(\.[0-9]+)?(\.?[a-z]+)?");

  // Dedup so a repeatedly-rebuilt chapter list doesn't spam the log file
  // with the same unrecognized name on every rebuild.
  static final Set<String> _loggedUnrecognized = {};

  /// Sort key for a single chapter with no list context. Always buckets by
  /// season when present: key = season * 100000 + episode.
  int parseChapterNumber(String mangaTitle, String chapterName) {
    final (season, ep) = rawSeasonAndNumber(mangaTitle, chapterName);
    return _withSeason(season, ep ?? 0).toInt();
  }

  /// Episode number within a season, for tracker updates (MAL/AniList/Kitsu)
  /// and AniSkip results. The tracker entry is already season-specific,
  /// so season is never applied.
  int parseEpisodeNumber(String mangaTitle, String chapterName) {
    final (_, ep) = rawSeasonAndNumber(mangaTitle, chapterName);
    return (ep ?? 0).toInt();
  }

  /// The key that answers "are these two the same chapter".
  ///
  /// Season is part of the answer. Without it, episode 1 of season 2 is the
  /// same chapter as episode 1 of season 1, and whichever arrives second is
  /// dropped before it reaches the library. A show with two seasons then
  /// displays one of them.
  ///
  /// Null when the name carries no number at all, because "Special" and
  /// "Prologue" are not all the same chapter either. Callers skip the
  /// composite check in that case rather than folding them together.
  ///
  /// [scanlator] is omitted by callers deciding whether read state carries
  /// over, since the same episode from a different group is still that
  /// episode.
  String? chapterIdentityKey(
    String mangaTitle,
    String chapterName, [
    String? scanlator,
  ]) {
    final (season, ep) = rawSeasonAndNumber(mangaTitle, chapterName);
    if (ep == null || ep <= 0) return null;
    return '$season::$ep::${scanlator ?? ''}';
  }

  /// Raw (season, episode) pair, unbucketed — season is 0 if none matched.
  /// Episode keeps its fractional part (e.g. 12.5) so callers needing exact
  /// chapter identity (dedup, stable sort of split chapters) don't collide
  /// at the same truncated integer. Episode is null when the name has no
  /// detectable number at all (e.g. "Special", "Prologue") — distinct from
  /// a genuine chapter 0, so callers can avoid treating every such chapter
  /// as a duplicate of every other one.
  static final RegExp _noNumberExpected = RegExp(
    r'^(xem\s*)?(video|phim|movie|film|full|chapter|chương|chap|tập|episode|oneshot|one\s*shot|trailer|ova|special|play|watch)?\s*$',
    caseSensitive: false,
    unicode: true,
  );

  (int, double?) rawSeasonAndNumber(String mangaTitle, String chapterName) {
    final name = chapterName
        .toLowerCase()
        .replaceAll(mangaTitle.toLowerCase(), '')
        .trim()
        .replaceAll(',', '.')
        .replaceAll('-', '.')
        .replaceAll(_unwantedWhiteSpace, '');

    final season =
        int.tryParse(_seasonKeyword.firstMatch(name)?.group(1) ?? '') ?? 0;

    final epMatch = _episodeKeyword.firstMatch(name);
    if (epMatch != null) {
      return (season, _fromMatch(epMatch));
    }

    final stripped = name.replaceAll(_unwanted, '');
    final ep = _extractNumber(stripped);
    // YomiHub 0.1.9: single-video entries ("Video", "Xem video", "Chapter"…)
    // have no number by design; only real chapter names are worth a warning.
    if (ep == null &&
        !_noNumberExpected.hasMatch(chapterName.trim()) &&
        _loggedUnrecognized.add('$mangaTitle')) {
      // 0.2.2: once per series (logs 3 had 29 lines for one gallery whose
      // "chapters" are character names); level info – nothing is broken
      AppLogger.log(
        'ChapterRecognition: no number detected in "$chapterName" (manga: "$mangaTitle") – chapters of this series keep their source order',
        logLevel: LogLevel.info,
      );
    }
    return (season, ep);
  }

  // Combines season + episode into a sortable number.
  double _withSeason(int season, double ep) =>
      season > 0 ? season * 100000 + ep : ep;

  double? _extractNumber(String name) {
    final chMatch = _chNotation.firstMatch(name);
    if (chMatch != null) return _fromMatch(chMatch);

    final capMatch = _bareCap.firstMatch(name);
    if (capMatch != null) return _fromMatch(capMatch);

    final numMatch = _bareNumber.firstMatch(name);
    if (numMatch != null) return _fromMatch(numMatch);

    return null;
  }

  double _fromMatch(Match match) {
    final base = double.parse(match.group(1)!);
    return base + _decimalAddition(match.group(2), match.group(3));
  }

  double _decimalAddition(String? decimal, String? alpha) {
    if (decimal != null && decimal.isNotEmpty) return double.parse(decimal);
    if (alpha != null && alpha.isNotEmpty) {
      if (alpha.contains("extra")) {
        return 0.99;
      }
      if (alpha.contains("omake")) {
        return 0.98;
      }
      if (alpha.contains("special")) {
        return 0.97;
      }
      final trimmedAlpha = alpha.replaceFirst('.', '');
      if (trimmedAlpha.length == 1) {
        return _parseAlphaPostFix(trimmedAlpha[0]);
      }
    }

    return 0.0;
  }

  double _parseAlphaPostFix(String alpha) {
    final number = alpha.codeUnitAt(0) - ('a'.codeUnitAt(0) - 1);
    if (number >= 10) return 0.0;
    return number / 10.0;
  }
}
