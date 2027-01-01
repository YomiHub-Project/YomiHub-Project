import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/integrations/yomikiru_reader_enhancer.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// Which shortcuts tab [KeyboardShortcutsDialog] opens on first.
enum KeyboardShortcutScope { mangaReader, novelReader, player }

/// One shortcut entry displayed inside [KeyboardShortcutsDialog].
class KeyboardShortcutEntry {
  final ReaderShortcut? shortcut;
  final List<String> keys;
  final String action;
  final String? note;
  final bool isDefault;

  const KeyboardShortcutEntry({
    this.shortcut,
    required this.keys,
    required this.action,
    this.note,
    this.isDefault = true,
  });
}

/// Opens the desktop keyboard shortcuts dialog (pure Material).
Future<void> showKeyboardShortcutsDialog(
  BuildContext context, {
  KeyboardShortcutScope initialScope = KeyboardShortcutScope.mangaReader,
  bool? extraKeysEnabled,
  ReaderKeyBindings? bindings,
  bool? editable,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => KeyboardShortcutsDialog(
      initialScope: initialScope,
      extraKeysEnabled: extraKeysEnabled,
      bindings: bindings,
      editable: editable,
    ),
  );
}

/// Settings list tile that opens [KeyboardShortcutsDialog].
///
/// Callers gate visibility with `if (Platform.isWindows)`.
class KeyboardShortcutsTile extends StatelessWidget {
  final KeyboardShortcutScope initialScope;

  const KeyboardShortcutsTile({
    super.key,
    required this.initialScope,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.keyboard_outlined),
      title: Text(tr('Phím tắt')),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showKeyboardShortcutsDialog(
        context,
        initialScope: initialScope,
      ),
    );
  }
}

/// Lists and (on Windows) customizes keyboard shortcuts handled by:
/// - Manga reader (`ReaderKeyboardHandler` + optional Yomikiru extra keys)
/// - Novel reader (`ReaderKeyboardHandler`, default `extraKeys = false`)
/// - Desktop video player (`DesktopControllerWidget`)
class KeyboardShortcutsDialog extends StatefulWidget {
  final KeyboardShortcutScope initialScope;

  /// Overrides [YomikiruReaderEnhancer.extraKeysEnabled] when provided.
  final bool? extraKeysEnabled;

  /// Overrides [ReaderKeyBindingsStore.load] when provided.
  final ReaderKeyBindings? bindings;

  /// Overrides `Platform.isWindows` for enabling shortcut editing.
  final bool? editable;

  /// Called whenever bindings are updated or reset from the dialog.
  final ValueChanged<ReaderKeyBindings>? onBindingsChanged;

  const KeyboardShortcutsDialog({
    super.key,
    this.initialScope = KeyboardShortcutScope.mangaReader,
    this.extraKeysEnabled,
    this.bindings,
    this.editable,
    this.onBindingsChanged,
  });

  @override
  State<KeyboardShortcutsDialog> createState() =>
      _KeyboardShortcutsDialogState();
}

class _KeyboardShortcutsDialogState extends State<KeyboardShortcutsDialog> {
  final FocusNode _focusNode = FocusNode();
  late ReaderKeyBindings _bindings;
  ReaderShortcut? _listening;
  String? _conflictError;

  bool get _canEdit => widget.editable ?? Platform.isWindows;

  @override
  void initState() {
    super.initState();
    _bindings = _copyBindings(widget.bindings ?? ReaderKeyBindingsStore.load());
    if (widget.bindings == null) {
      YomiPrefs.changes.addListener(_onPrefsChanged);
    }
  }

  @override
  void didUpdateWidget(covariant KeyboardShortcutsDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bindings != widget.bindings) {
      _bindings = _copyBindings(
        widget.bindings ?? ReaderKeyBindingsStore.load(),
      );
      if (oldWidget.bindings == null && widget.bindings != null) {
        YomiPrefs.changes.removeListener(_onPrefsChanged);
      } else if (oldWidget.bindings != null && widget.bindings == null) {
        YomiPrefs.changes.addListener(_onPrefsChanged);
      }
    }
  }

  @override
  void dispose() {
    if (widget.bindings == null) {
      YomiPrefs.changes.removeListener(_onPrefsChanged);
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _onPrefsChanged() {
    if (!mounted) return;
    setState(() {
      _bindings = _copyBindings(ReaderKeyBindingsStore.load());
    });
  }

  ReaderKeyBindings _copyBindings(ReaderKeyBindings source) => {
    for (final shortcut in ReaderShortcut.values)
      shortcut: List.of(source[shortcut] ?? defaultReaderKeyBindings[shortcut]!),
  };

  AppLocalizations _l10nOf(BuildContext context) {
    final existing = AppLocalizations.of(context);
    if (existing != null) return existing;
    final locale = Localizations.maybeLocaleOf(context) ?? const Locale('vi');
    try {
      return lookupAppLocalizations(locale);
    } catch (_) {
      return lookupAppLocalizations(const Locale('en'));
    }
  }

  String _actionLabel(
    ReaderShortcut shortcut,
    AppLocalizations l10n,
    MaterialLocalizations mat,
  ) => switch (shortcut) {
    ReaderShortcut.fullScreen => l10n.fullscreen,
    ReaderShortcut.leave => tr('Quay lại'),
    ReaderShortcut.previousPage => mat.previousPageTooltip,
    ReaderShortcut.nextPage => mat.nextPageTooltip,
    ReaderShortcut.nextChapter => l10n.next_chapter,
    ReaderShortcut.previousChapter => tr('Chương trước'),
  };

  void _toggleListen(ReaderShortcut shortcut) {
    if (!_canEdit) return;
    setState(() {
      if (_listening == shortcut) {
        _listening = null;
        _conflictError = null;
      } else {
        _listening = shortcut;
        _conflictError = null;
      }
    });
    if (_listening != null) _focusNode.requestFocus();
  }

  Future<void> _applyBindings(ReaderKeyBindings next) async {
    setState(() {
      _bindings = _copyBindings(next);
      _listening = null;
      _conflictError = null;
    });
    widget.onBindingsChanged?.call(_copyBindings(next));
    if (YomiPrefs.isOpen) {
      await ReaderKeyBindingsStore.save(next);
    }
  }

  void _resetOne(ReaderShortcut shortcut) {
    final next = resetReaderShortcutBinding(_bindings, shortcut);
    if (next == null) {
      final conflict = findReaderShortcutConflict(
        _bindings,
        shortcut,
        defaultReaderKeyBindings[shortcut]!.first,
      );
      if (conflict == null) return;
      final l10n = _l10nOf(context);
      final mat = MaterialLocalizations.of(context);
      setState(() {
        _conflictError = tr(
          'Phím này đang dùng cho {p0}',
          {'p0': _actionLabel(conflict, l10n, mat)},
        );
      });
      return;
    }
    _applyBindings(next);
  }

  void _resetAll() {
    _applyBindings(resolveReaderKeyBindings(null));
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final target = _listening;
    if (target == null) return KeyEventResult.ignored;
    if (event is KeyDownEvent && !event.synthesized) {
      final combo = KeyCombo.pressed(event.logicalKey);
      if (!combo.isModifier) {
        final conflict = findReaderShortcutConflict(_bindings, target, combo);
        if (conflict != null) {
          final l10n = _l10nOf(context);
          final mat = MaterialLocalizations.of(context);
          setState(() {
            _conflictError = tr(
              'Phím này đang dùng cho {p0}',
              {'p0': _actionLabel(conflict, l10n, mat)},
            );
          });
        } else {
          final next = {..._bindings, target: [combo]};
          _applyBindings(next);
        }
      }
    }
    return KeyEventResult.handled;
  }

  List<KeyboardShortcutEntry> _readerBaseEntries(
    AppLocalizations l10n,
    MaterialLocalizations mat, {
    required bool hasRtlSwap,
  }) {
    bool hasHorizontalArrow(ReaderShortcut s) =>
        (_bindings[s] ?? const <KeyCombo>[]).any(
          (k) =>
              k.key == LogicalKeyboardKey.arrowLeft ||
              k.key == LogicalKeyboardKey.arrowRight,
        );
    final showRtlNote = hasRtlSwap &&
        (hasHorizontalArrow(ReaderShortcut.previousPage) ||
            hasHorizontalArrow(ReaderShortcut.nextPage));
    final rtlNote = showRtlNote ? 'RTL: ← ↔ →' : null;
    return [
      for (final shortcut in ReaderShortcut.values)
        KeyboardShortcutEntry(
          shortcut: shortcut,
          keys: readerKeyLabels(
            _bindings[shortcut] ?? defaultReaderKeyBindings[shortcut]!,
          ),
          action: _actionLabel(shortcut, l10n, mat),
          note: (shortcut == ReaderShortcut.previousPage ||
                  shortcut == ReaderShortcut.nextPage)
              ? rtlNote
              : null,
          isDefault: isDefaultReaderBinding(
            shortcut,
            _bindings[shortcut] ?? defaultReaderKeyBindings[shortcut]!,
          ),
        ),
    ];
  }

  List<KeyboardShortcutEntry> _yomikiruExtraEntries(
    MaterialLocalizations mat,
  ) {
    return [
      KeyboardShortcutEntry(
        keys: const ['A'],
        action: mat.previousPageTooltip,
        note: 'RTL: A ↔ D',
      ),
      KeyboardShortcutEntry(
        keys: const ['D'],
        action: mat.nextPageTooltip,
        note: 'RTL: A ↔ D',
      ),
      KeyboardShortcutEntry(
        keys: const ['Space'],
        action: mat.nextPageTooltip,
      ),
      KeyboardShortcutEntry(
        keys: const ['Home'],
        action: mat.firstPageTooltip,
      ),
      KeyboardShortcutEntry(
        keys: const ['End'],
        action: mat.lastPageTooltip,
      ),
    ];
  }

  List<KeyboardShortcutEntry> _playerEntries(AppLocalizations l10n) {
    return [
      KeyboardShortcutEntry(
        keys: const ['Space', 'Media Play/Pause'],
        action: '${tr('Phát')} / ${tr('Tạm dừng')}',
      ),
      KeyboardShortcutEntry(
        keys: const ['Media Play'],
        action: tr('Phát'),
      ),
      KeyboardShortcutEntry(
        keys: const ['Media Pause'],
        action: tr('Tạm dừng'),
      ),
      KeyboardShortcutEntry(
        keys: const ['N', 'Media Next'],
        action: l10n.next_episode,
      ),
      KeyboardShortcutEntry(
        keys: const ['P', 'Media Prev'],
        action: tr('Tập trước'),
      ),
      KeyboardShortcutEntry(
        keys: const ['M'],
        action: tr('Tắt tiếng'),
      ),
      KeyboardShortcutEntry(
        keys: const ['J'],
        action: tr('Lùi 10 giây'),
      ),
      KeyboardShortcutEntry(
        keys: const ['L'],
        action: tr('Tới 10 giây'),
      ),
      KeyboardShortcutEntry(
        keys: const ['←'],
        action: tr('Lùi 5 giây'),
      ),
      KeyboardShortcutEntry(
        keys: const ['→'],
        action: tr('Tới 5 giây'),
      ),
      KeyboardShortcutEntry(
        keys: const ['Enter', 'S'],
        action: l10n.skip_opening,
      ),
      KeyboardShortcutEntry(
        keys: const ['↑'],
        action: tr('Tăng âm lượng'),
      ),
      KeyboardShortcutEntry(
        keys: const ['↓'],
        action: tr('Giảm âm lượng'),
      ),
      KeyboardShortcutEntry(
        keys: const ['F'],
        action: l10n.fullscreen,
      ),
      KeyboardShortcutEntry(
        keys: const ['Esc'],
        action: tr('Thoát toàn màn hình'),
      ),
      KeyboardShortcutEntry(
        keys: const ['Ctrl+0'],
        action: tr('Tắt shader Anime4K'),
      ),
      KeyboardShortcutEntry(
        keys: const ['Ctrl+1..6'],
        action: '${l10n.shaders}: A / B / C / AA / BB / CA',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _l10nOf(context);
    final mat = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final screen = MediaQuery.sizeOf(context);
    final extraKeys =
        widget.extraKeysEnabled ?? YomikiruReaderEnhancer.extraKeysEnabled;
    final hasCustomBindings = !areAllDefaultReaderBindings(_bindings);

    final maxDialogWidth = (screen.width * 0.9).clamp(280.0, 560.0);
    final maxDialogHeight = (screen.height * 0.85).clamp(260.0, 560.0);

    final mangaBase = _readerBaseEntries(l10n, mat, hasRtlSwap: true);
    final mangaExtra = _yomikiruExtraEntries(mat);
    final novelEntries = _readerBaseEntries(l10n, mat, hasRtlSwap: false);
    final playerEntries = _playerEntries(l10n);

    return Focus(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: DefaultTabController(
        length: 3,
        initialIndex: widget.initialScope.index,
        child: Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxDialogWidth,
              maxHeight: maxDialogHeight,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.keyboard_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          tr('Phím tắt'),
                          style: theme.textTheme.titleLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [
                    Tab(text: tr('Truyện tranh')),
                    Tab(text: tr('Tiểu thuyết')),
                    Tab(text: l10n.player),
                  ],
                ),
                const Divider(height: 1),
                Flexible(
                  child: TabBarView(
                    children: [
                      _ShortcutListView(
                        entries: mangaBase,
                        extraHeader: tr('Phím tắt mở rộng (Yomikiru)'),
                        extraEnabled: extraKeys,
                        extraEntries: mangaExtra,
                        editable: _canEdit,
                        listening: _listening,
                        conflictError: _conflictError,
                        onTapShortcut: _toggleListen,
                        onResetShortcut: _resetOne,
                      ),
                      _ShortcutListView(
                        entries: novelEntries,
                        editable: _canEdit,
                        listening: _listening,
                        conflictError: _conflictError,
                        onTapShortcut: _toggleListen,
                        onResetShortcut: _resetOne,
                      ),
                      _ShortcutListView(entries: playerEntries),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      if (_canEdit)
                        TextButton.icon(
                          onPressed: hasCustomBindings ? _resetAll : null,
                          icon: const Icon(Icons.restart_alt, size: 18),
                          label: Text(tr('Đặt lại')),
                        ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(tr('Đóng')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShortcutListView extends StatelessWidget {
  final List<KeyboardShortcutEntry> entries;
  final String? extraHeader;
  final bool extraEnabled;
  final List<KeyboardShortcutEntry> extraEntries;
  final bool editable;
  final ReaderShortcut? listening;
  final String? conflictError;
  final ValueChanged<ReaderShortcut>? onTapShortcut;
  final ValueChanged<ReaderShortcut>? onResetShortcut;

  const _ShortcutListView({
    required this.entries,
    this.extraHeader,
    this.extraEnabled = false,
    this.extraEntries = const [],
    this.editable = false,
    this.listening,
    this.conflictError,
    this.onTapShortcut,
    this.onResetShortcut,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(children: [
        for (final entry in entries)
          _ShortcutRow(
            entry: entry,
            editable: editable && entry.shortcut != null,
            isListening: entry.shortcut != null && listening == entry.shortcut,
            errorText: (entry.shortcut != null && listening == entry.shortcut)
                ? conflictError
                : null,
            onTap: (editable && entry.shortcut != null && onTapShortcut != null)
                ? () => onTapShortcut!(entry.shortcut!)
                : null,
            onReset: (editable &&
                    entry.shortcut != null &&
                    !entry.isDefault &&
                    onResetShortcut != null)
                ? () => onResetShortcut!(entry.shortcut!)
                : null,
          ),
        if (extraHeader != null && extraEntries.isNotEmpty) ...[
          const Divider(height: 24),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    extraHeader!,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: extraEnabled
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    extraEnabled ? tr('Đang bật') : tr('Đang tắt'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: extraEnabled
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Opacity(
            opacity: extraEnabled ? 1.0 : 0.55,
            child: Column(
              children: [
                for (final entry in extraEntries) _ShortcutRow(entry: entry),
              ],
            ),
          ),
        ],
      ]),
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  final KeyboardShortcutEntry entry;
  final bool editable;
  final bool isListening;
  final String? errorText;
  final VoidCallback? onTap;
  final VoidCallback? onReset;

  const _ShortcutRow({
    required this.entry,
    this.editable = false,
    this.isListening = false,
    this.errorText,
    this.onTap,
    this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  entry.action,
                  style: theme.textTheme.bodyMedium,
                ),
                if (isListening)
                  Text(
                    errorText ?? tr('Nhấn phím mới…'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: errorText != null
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                    ),
                  )
                else if (entry.note != null)
                  Text(
                    entry.note!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  if (onReset != null && !isListening)
                    IconButton(
                      constraints: const BoxConstraints.tightFor(
                        width: 28,
                        height: 28,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: tr('Đặt lại'),
                      icon: const Icon(Icons.undo, size: 16),
                      onPressed: onReset,
                    ),
                  if (isListening)
                    const _KeyCap(label: '…')
                  else
                    for (final k in entry.keys) _KeyCap(label: k),
                  if (editable && !isListening)
                    Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (!editable || onTap == null) return row;
    return Material(
      color: isListening
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: row,
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  final String label;

  const _KeyCap({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontFamily: 'monospace',
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}
