// YomiHub 0.7.7: which language a server, a sound track or a subtitle is in.
//
// Names come from film sites ("Vietsub #1", "[Thuyết minh] Tập 2", "Tiếng
// Việt", "vi-VN"), not from a fixed list. Without this, "Tiếng Việt" did not
// match the chosen "Vietnamese" and the first track was taken, and a server
// that failed was followed by one with another voice.

const _names = <String, List<String>>{
  'Vietnamese': ['viet', 'vietnamese', 'vietnam', 'vietsub'],
  'English': ['tieng anh', 'english', 'eng', 'engsub'],
  'Japanese': ['tieng nhat', 'japanese', 'nihongo', '日本'],
  'Korean': ['tieng han', 'korean', '한국'],
  'Chinese': [
    'tieng trung', 'chinese', 'mandarin', '中文', '国语', '國語', '普通话', //
  ],
  'Thai': ['tieng thai', 'thai', 'ไทย'],
  'French': ['tieng phap', 'french', 'francais'],
  'German': ['tieng duc', 'german', 'deutsch'],
  'Spanish': ['spanish', 'espanol', 'castellano'],
  'Portuguese': ['portuguese', 'portugues'],
  'Italian': ['italian', 'italiano'],
  'Russian': ['tieng nga', 'russian', 'русский'],
  'Indonesian': ['indonesian', 'indonesia'],
  'Malay': ['malay', 'malaysia', 'melayu'],
  'Arabic': ['arabic', 'arabian', 'العربية'],
  'Polish': ['polish', 'polski'],
  'Turkish': ['turkish', 'turkce'],
  'Dutch': ['dutch', 'nederlands'],
};

const _codes = <String, String>{
  'vi': 'Vietnamese', 'vie': 'Vietnamese', //
  'en': 'English', 'eng': 'English',
  'ja': 'Japanese', 'jp': 'Japanese', 'jpn': 'Japanese',
  'ko': 'Korean', 'kor': 'Korean',
  'zh': 'Chinese', 'zho': 'Chinese', 'chi': 'Chinese',
  'th': 'Thai', 'tha': 'Thai',
  'fr': 'French', 'fra': 'French', 'fre': 'French',
  'de': 'German', 'deu': 'German', 'ger': 'German',
  'es': 'Spanish', 'spa': 'Spanish',
  'pt': 'Portuguese', 'por': 'Portuguese',
  'it': 'Italian', 'ita': 'Italian',
  'ru': 'Russian', 'rus': 'Russian',
  'id': 'Indonesian', 'ind': 'Indonesian',
  'ms': 'Malay', 'msa': 'Malay', 'may': 'Malay',
  'ar': 'Arabic', 'ara': 'Arabic',
  'pl': 'Polish', 'pol': 'Polish',
  'tr': 'Turkish', 'tur': 'Turkish',
  'nl': 'Dutch', 'nld': 'Dutch', 'dut': 'Dutch',
};

const _marks = <String, String>{
  'a': 'àáạảãâầấậẩẫăằắặẳẵä', //
  'c': 'ç',
  'd': 'đ',
  'e': 'èéẹẻẽêềếệểễë',
  'i': 'ìíịỉĩî',
  'n': 'ñ',
  'o': 'òóọỏõôồốộổỗơờớợởỡö',
  'u': 'ùúụủũưừứựửữûü',
  'y': 'ỳýỵỷỹ',
};
final _plain = {
  for (final e in _marks.entries)
    for (final c in e.value.split('')) c: e.key,
};

String _fold(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[\u0300-\u036f]'), '')
    .split('')
    .map((c) => _plain[c] ?? c)
    .join();

int _find(String text, String word) {
  // Scripts without spaces between words.
  if (word.codeUnitAt(0) > 0x2ff) return text.indexOf(word);
  final m = RegExp('(^|[^a-z])$word(?![a-z])').firstMatch(text);
  return m == null ? -1 : m.start;
}

/// The English name of the language [label] speaks of, or null.
String? languageInLabel(String? label) {
  final text = _fold(label?.trim() ?? '');
  if (text.isEmpty) return null;
  String? found;
  var at = text.length + 1;
  // "Engsub" and "Tiếng Anh" can only be a language; "Thái" and "Viết" are
  // also words in titles.
  for (final clear in const [true, false]) {
    for (final e in _names.entries) {
      for (final word in e.value) {
        if (clear && !word.startsWith('tieng ') && !word.endsWith('sub')) {
          continue;
        }
        final i = _find(text, word);
        if (i >= 0 && i < at) {
          at = i;
          found = e.key;
        }
      }
    }
    if (found != null) return found;
  }
  // A bare code is only trusted alone or in brackets: "it", "id", "may".
  final codes = [
    ...RegExp(r'^([a-z]{2,3})([-_][a-z0-9]+)*$').allMatches(text),
    ...RegExp(r'[(\[]([a-z]{2,3})([-_][a-z0-9]+)*[)\]]').allMatches(text),
  ];
  for (final code in codes) {
    final language = _codes[code.group(1)];
    if (language != null) return language;
  }
  return null;
}

/// The first of [tracks] in the best language of [preferred] ("vi,en").
T? preferredLanguage<T>(
  Iterable<T> tracks,
  String preferred,
  List<String?> Function(T) labels,
) {
  for (final wish in preferred.split(',')) {
    final language = languageInLabel(wish);
    if (language == null) continue;
    for (final t in tracks) {
      if (labels(t).any((l) => languageInLabel(l) == language)) return t;
    }
  }
  return null;
}

enum VoiceKind { subtitled, dubbed, narrated, raw }

/// How a server or an episode is voiced, when its name says so.
typedef FilmVoice = ({VoiceKind kind, String? language});

FilmVoice? filmVoice(String? label) {
  final text = _fold(label ?? '');
  bool has(String pattern) =>
      RegExp('(^|[^a-z])($pattern)(?![a-z])').hasMatch(text);
  final kinds = [
    if (has('long tieng|lt|dub|dubbed')) VoiceKind.dubbed,
    if (has('thuyet minh|tm')) VoiceKind.narrated,
    if (has('(viet|v|eng|soft|hard|multi)? ?subs?|subbed|phu de'))
      VoiceKind.subtitled,
    if (has('raw')) VoiceKind.raw,
  ];
  // "Vietsub + Thuyết minh" says nothing about what will be heard.
  if (kinds.length != 1) return null;
  return (kind: kinds.single, language: languageInLabel(label));
}

/// False only when both say how they are voiced and it is not the same.
bool sameVoice(FilmVoice? a, FilmVoice? b) =>
    a == null ||
    b == null ||
    a.kind == b.kind &&
        (a.language == null || b.language == null || a.language == b.language);

/// Those of [servers] that do not contradict [wanted]; the ones that say so
/// come before the ones that say nothing.
List<T> serversOfVoice<T>(
  Iterable<T> servers,
  FilmVoice? wanted,
  String Function(T) label,
) {
  if (wanted == null) return servers.toList();
  final sure = <T>[], silent = <T>[];
  for (final s in servers) {
    final voice = filmVoice(label(s));
    if (voice == null) {
      silent.add(s);
    } else if (sameVoice(voice, wanted)) {
      sure.add(s);
    }
  }
  return [...sure, ...silent];
}
