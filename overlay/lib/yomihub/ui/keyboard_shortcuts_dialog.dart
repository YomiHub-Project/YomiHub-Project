import 'package:flutter/material.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/integrations/yomikiru_reader_enhancer.dart';

/// Which shortcuts tab [KeyboardShortcutsDialog] opens on first.
enum KeyboardShortcutScope { mangaReader, novelReader, player }

/// One shortcut entry displayed inside [KeyboardShortcutsDialog].
class KeyboardShortcutEntry {
  final List<String> keys;
  final String action;
  final String? note;

  const KeyboardShortcutEntry({
    required this.keys,
    required this.action,
    this.note,
  });
}

/// Opens the desktop keyboard shortcuts dialog (pure Material).
Future<void> showKeyboardShortcutsDialog(
  BuildContext context, {
  KeyboardShortcutScope initialScope = KeyboardShortcutScope.mangaReader,
  bool? extraKeysEnabled,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => KeyboardShortcutsDialog(
      initialScope: initialScope,
      extraKeysEnabled: extraKeysEnabled,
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

/// Lists the real keyboard shortcuts handled by:
/// - Manga reader (`ReaderKeyboardHandler` + optional Yomikiru extra keys)
/// - Novel reader (`ReaderKeyboardHandler`, default `extraKeys = false`)
/// - Desktop video player (`DesktopControllerWidget`)
class KeyboardShortcutsDialog extends StatelessWidget {
  final KeyboardShortcutScope initialScope;

  /// Overrides [YomikiruReaderEnhancer.extraKeysEnabled] when provided.
  final bool? extraKeysEnabled;

  const KeyboardShortcutsDialog({
    super.key,
    this.initialScope = KeyboardShortcutScope.mangaReader,
    this.extraKeysEnabled,
  });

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

  List<KeyboardShortcutEntry> _readerBaseEntries(
    BuildContext context,
    AppLocalizations l10n,
    MaterialLocalizations mat, {
    required bool hasRtlSwap,
  }) {
    final rtlNote = hasRtlSwap ? 'RTL: ← ↔ →' : null;
    return [
      KeyboardShortcutEntry(
        keys: const ['F11'],
        action: l10n.fullscreen,
      ),
      KeyboardShortcutEntry(
        keys: const ['Esc', 'Backspace'],
        action: tr('Quay lại'),
      ),
      KeyboardShortcutEntry(
        keys: const ['↑', '←'],
        action: mat.previousPageTooltip,
        note: rtlNote,
      ),
      KeyboardShortcutEntry(
        keys: const ['↓', '→'],
        action: mat.nextPageTooltip,
        note: rtlNote,
      ),
      KeyboardShortcutEntry(
        keys: const ['N', 'Page Down', 'Shift (R)'],
        action: l10n.next_chapter,
      ),
      KeyboardShortcutEntry(
        keys: const ['P', 'Page Up', 'Shift (L)'],
        action: '${tr('Trước')} · ${l10n.chapters}',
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
        action: '${tr('Trước')} · ${l10n.episodes}',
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
      const KeyboardShortcutEntry(
        keys: ['←'],
        action: '-5s',
      ),
      const KeyboardShortcutEntry(
        keys: ['→'],
        action: '+5s',
      ),
      KeyboardShortcutEntry(
        keys: const ['Enter', 'S'],
        action: l10n.skip_opening,
      ),
      KeyboardShortcutEntry(
        keys: const ['↑'],
        action: '${tr('Âm lượng')} +5%',
      ),
      KeyboardShortcutEntry(
        keys: const ['↓'],
        action: '${tr('Âm lượng')} -5%',
      ),
      KeyboardShortcutEntry(
        keys: const ['F'],
        action: l10n.fullscreen,
      ),
      KeyboardShortcutEntry(
        keys: const ['Esc'],
        action: '${l10n.fullscreen} (${tr('Tắt')})',
      ),
      KeyboardShortcutEntry(
        keys: const ['Ctrl+0'],
        action: 'Anime4K: ${tr('Tắt')}',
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
    final extraKeys = extraKeysEnabled ?? YomikiruReaderEnhancer.extraKeysEnabled;

    final maxDialogWidth = (screen.width * 0.9).clamp(280.0, 560.0);
    final maxDialogHeight = (screen.height * 0.85).clamp(260.0, 560.0);

    final mangaBase = _readerBaseEntries(
      context,
      l10n,
      mat,
      hasRtlSwap: true,
    );
    final mangaExtra = _yomikiruExtraEntries(mat);
    final novelEntries = _readerBaseEntries(
      context,
      l10n,
      mat,
      hasRtlSwap: false,
    );
    final playerEntries = _playerEntries(l10n);

    return DefaultTabController(
      length: 3,
      initialIndex: initialScope.index,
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
                    ),
                    _ShortcutListView(entries: novelEntries),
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
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(tr('Đóng')),
                  ),
                ),
              ),
            ],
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

  const _ShortcutListView({
    required this.entries,
    this.extraHeader,
    this.extraEnabled = false,
    this.extraEntries = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(children: [
        for (final entry in entries) _ShortcutRow(entry: entry),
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

  const _ShortcutRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
                if (entry.note != null)
                  Text(
                    entry.note!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            flex: 2,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final k in entry.keys) _KeyCap(label: k),
                ],
              ),
            ),
          ),
        ],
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
