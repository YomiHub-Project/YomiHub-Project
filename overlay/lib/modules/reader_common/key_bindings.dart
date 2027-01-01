import 'package:flutter/services.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// Hive preference key for custom reader keyboard shortcuts.
/// Stored in [YomiPrefs] to avoid Isar schema changes.
const String kReaderKeyBindingsPrefKey = 'readerKeyBindings';

/// Actions handled by [ReaderKeyboardHandler] that can be rebound on desktop.
enum ReaderShortcut {
  fullScreen,
  leave,
  previousPage,
  nextPage,
  nextChapter,
  previousChapter,
}

/// A logical key combined with optional modifier flags.
class KeyCombo {
  final LogicalKeyboardKey key;
  final bool control;
  final bool shift;
  final bool alt;
  final bool meta;

  const KeyCombo(
    this.key, {
    this.control = false,
    this.shift = false,
    this.alt = false,
    this.meta = false,
  });

  /// Builds a [KeyCombo] using the modifiers currently held on
  /// [HardwareKeyboard.instance].
  factory KeyCombo.pressed(LogicalKeyboardKey key) {
    final k = HardwareKeyboard.instance;
    return KeyCombo(
      key,
      control: k.isControlPressed,
      shift: k.isShiftPressed,
      alt: k.isAltPressed,
      meta: k.isMetaPressed,
    );
  }

  bool get isModifier => _modifiers.contains(key);

  static final Set<LogicalKeyboardKey> _modifiers = {
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.shiftRight,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
  };

  /// Display text for key caps matching [KeyboardShortcutsDialog].
  String get label {
    final base = switch (key) {
      LogicalKeyboardKey.arrowUp => '↑',
      LogicalKeyboardKey.arrowDown => '↓',
      LogicalKeyboardKey.arrowLeft => '←',
      LogicalKeyboardKey.arrowRight => '→',
      LogicalKeyboardKey.space => 'Space',
      LogicalKeyboardKey.escape => 'Esc',
      LogicalKeyboardKey.backspace => 'Backspace',
      LogicalKeyboardKey.pageUp => 'Page Up',
      LogicalKeyboardKey.pageDown => 'Page Down',
      LogicalKeyboardKey.shiftRight => 'Shift (R)',
      LogicalKeyboardKey.shiftLeft => 'Shift (L)',
      LogicalKeyboardKey.home => 'Home',
      LogicalKeyboardKey.end => 'End',
      LogicalKeyboardKey.enter => 'Enter',
      final k => k.keyLabel.isNotEmpty ? k.keyLabel.toUpperCase() : '?',
    };
    return [
      if (control) 'Ctrl',
      if (shift) 'Shift',
      if (alt) 'Alt',
      if (meta) 'Meta',
      base,
    ].join('+');
  }

  /// Encodes as `c+s+<keyId>`.
  String encode() => [
    if (control) 'c',
    if (shift) 's',
    if (alt) 'a',
    if (meta) 'm',
    key.keyId,
  ].join('+');

  static KeyCombo? decode(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split('+');
    final id = int.tryParse(parts.last);
    if (id == null) return null;
    final modifiers = parts.sublist(0, parts.length - 1);
    return KeyCombo(
      LogicalKeyboardKey.findKeyByKeyId(id) ?? LogicalKeyboardKey(id),
      control: modifiers.contains('c'),
      shift: modifiers.contains('s'),
      alt: modifiers.contains('a'),
      meta: modifiers.contains('m'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeyCombo &&
      other.key == key &&
      other.control == control &&
      other.shift == shift &&
      other.alt == alt &&
      other.meta == meta;

  @override
  int get hashCode => Object.hash(key, control, shift, alt, meta);
}

typedef ReaderKeyBindings = Map<ReaderShortcut, List<KeyCombo>>;

/// Default reader bindings matching the existing `ReaderKeyboardHandler`.
const ReaderKeyBindings defaultReaderKeyBindings = {
  ReaderShortcut.fullScreen: [KeyCombo(LogicalKeyboardKey.f11)],
  ReaderShortcut.leave: [
    KeyCombo(LogicalKeyboardKey.escape),
    KeyCombo(LogicalKeyboardKey.backspace),
  ],
  ReaderShortcut.previousPage: [
    KeyCombo(LogicalKeyboardKey.arrowUp),
    KeyCombo(LogicalKeyboardKey.arrowLeft),
  ],
  ReaderShortcut.nextPage: [
    KeyCombo(LogicalKeyboardKey.arrowDown),
    KeyCombo(LogicalKeyboardKey.arrowRight),
  ],
  ReaderShortcut.nextChapter: [
    KeyCombo(LogicalKeyboardKey.keyN),
    KeyCombo(LogicalKeyboardKey.pageDown),
    KeyCombo(LogicalKeyboardKey.shiftRight),
  ],
  ReaderShortcut.previousChapter: [
    KeyCombo(LogicalKeyboardKey.keyP),
    KeyCombo(LogicalKeyboardKey.pageUp),
    KeyCombo(LogicalKeyboardKey.shiftLeft),
  ],
};

/// Unique display labels for [keys], preserving order.
List<String> readerKeyLabels(Iterable<KeyCombo> keys) {
  final seen = <String>{};
  return [
    for (final k in keys)
      if (seen.add(k.label)) k.label,
  ];
}

/// Returns the [ReaderShortcut] bound to [combo], optionally skipping [exclude].
ReaderShortcut? readerShortcutFor(
  ReaderKeyBindings bindings,
  KeyCombo combo, {
  ReaderShortcut? exclude,
}) {
  for (final entry in bindings.entries) {
    if (exclude != null && entry.key == exclude) continue;
    if (entry.value.contains(combo)) return entry.key;
  }
  return null;
}

/// Returns the conflicting action when assigning [combo] to [action], or null.
ReaderShortcut? findReaderShortcutConflict(
  ReaderKeyBindings bindings,
  ReaderShortcut action,
  KeyCombo combo,
) => readerShortcutFor(bindings, combo, exclude: action);

/// Bindings after resetting [action] to its defaults without stealing keys now
/// held by other actions (they would be dead duplicates). Returns null when
/// every default key of [action] is taken by another action.
ReaderKeyBindings? resetReaderShortcutBinding(
  ReaderKeyBindings bindings,
  ReaderShortcut action,
) {
  final keys = [
    for (final k in defaultReaderKeyBindings[action]!)
      if (findReaderShortcutConflict(bindings, action, k) == null) k,
  ];
  if (keys.isEmpty) return null;
  return {...bindings, action: keys};
}

/// Resolves persisted `action=combo,combo` entries on top of
/// [defaultReaderKeyBindings], safely skipping malformed entries.
ReaderKeyBindings resolveReaderKeyBindings(List<String>? saved) {
  final byName = {for (final a in ReaderShortcut.values) a.name: a};
  final result = <ReaderShortcut, List<KeyCombo>>{
    for (final e in defaultReaderKeyBindings.entries) e.key: List.of(e.value),
  };
  for (final entry in saved ?? const <String>[]) {
    final sep = entry.indexOf('=');
    if (sep <= 0) continue;
    final id = entry.substring(0, sep);
    final rawCombos = entry.substring(sep + 1);
    final action = byName[id];
    if (action == null) continue;
    final keys = rawCombos.split(',').map(KeyCombo.decode).nonNulls.toList();
    if (keys.isNotEmpty) result[action] = keys;
  }
  return result;
}

bool isDefaultReaderBinding(ReaderShortcut action, List<KeyCombo> keys) {
  final defaults = defaultReaderKeyBindings[action]!;
  return keys.length == defaults.length && keys.every(defaults.contains);
}

bool areAllDefaultReaderBindings(ReaderKeyBindings bindings) =>
    ReaderShortcut.values.every(
      (action) => isDefaultReaderBinding(
        action,
        bindings[action] ?? defaultReaderKeyBindings[action]!,
      ),
    );

/// Encodes only customized bindings so defaults stay compact and upgrade-safe.
List<String> encodeReaderKeyBindings(ReaderKeyBindings bindings) => [
  for (final action in ReaderShortcut.values)
    if (!isDefaultReaderBinding(
      action,
      bindings[action] ?? defaultReaderKeyBindings[action]!,
    ))
      '${action.name}=${bindings[action]!.map((k) => k.encode()).join(',')}',
];

/// Persistence helper backed by [YomiPrefs] (Hive) with no Isar schema change.
class ReaderKeyBindingsStore {
  ReaderKeyBindingsStore._();

  static ReaderKeyBindings load() {
    if (!YomiPrefs.isOpen) return resolveReaderKeyBindings(null);
    final raw = YomiPrefs.get<Object?>(kReaderKeyBindingsPrefKey, null);
    if (raw is List) {
      return resolveReaderKeyBindings(raw.whereType<String>().toList());
    }
    return resolveReaderKeyBindings(null);
  }

  static Future<void> save(ReaderKeyBindings bindings) async {
    if (!YomiPrefs.isOpen) return;
    final encoded = encodeReaderKeyBindings(bindings);
    await YomiPrefs.set(
      kReaderKeyBindingsPrefKey,
      encoded.isEmpty ? null : encoded,
    );
  }

  static Future<ReaderKeyBindings> setBinding(
    ReaderShortcut action,
    List<KeyCombo> keys,
  ) async {
    final next = {...load(), action: List.of(keys)};
    await save(next);
    return next;
  }

  static Future<ReaderKeyBindings> resetBinding(ReaderShortcut action) async {
    final next = {...load(), action: List.of(defaultReaderKeyBindings[action]!)};
    await save(next);
    return next;
  }

  static Future<ReaderKeyBindings> resetAll() async {
    final next = resolveReaderKeyBindings(null);
    await save(next);
    return next;
  }
}
