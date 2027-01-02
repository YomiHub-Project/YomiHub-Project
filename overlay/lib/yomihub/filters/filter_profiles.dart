import 'package:flutter/material.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/yomihub/filters/filter_checkbox.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/kotatsu/kotatsu_bridge.dart';

/// YomiHub 0.1.9: which app's filter UI an extension uses.
///
///  * Kotatsu parsers → Kotatsu's filter sheet: sort order and every option
///    as checkboxes (0.6.0; chips before), tags cycling include → exclude → off.
///  * Mihon / Aniyomi / Nekoyomi (APK) and Tachiyomi-format sources →
///    Aniyomi / Nekoyomi sheet: collapsible groups with the number of active
///    options, sort with direction arrow, tri-state boxes and a search box
///    inside long groups (Nekoyomi's genre search).
///  * everything else keeps Mangayomi's list.
enum YomiFilterProfile { kotatsu, aniyomi, mangayomi }

YomiFilterProfile filterProfileOf(Source s) {
  if (KotatsuBridge.isKotatsuSource(s)) return YomiFilterProfile.kotatsu;
  if (s.sourceCodeLanguage == SourceCodeLanguage.mihon) {
    return YomiFilterProfile.aniyomi;
  }
  return YomiFilterProfile.mangayomi;
}

String filterProfileLabel(YomiFilterProfile p) => switch (p) {
  YomiFilterProfile.kotatsu => tr('Bộ lọc kiểu Kotatsu'),
  YomiFilterProfile.aniyomi => tr('Bộ lọc kiểu Aniyomi / Nekoyomi'),
  YomiFilterProfile.mangayomi => tr('Bộ lọc của tiện ích'),
};

/// Fallback renderer supplied by the host app (e.g. `FilterWidget`) so
/// `yomihub/filters/` never imports `modules/manga/home/widget/filter_widget.dart`.
typedef YomiFallbackFilterBuilder = Widget Function(
  List<dynamic> filters,
  VoidCallback onChanged, {
  Key? key,
});

/// Body of the filter sheet for [profile].
Widget filterBodyFor(
  YomiFilterProfile profile,
  List<dynamic> filters,
  void Function() onChanged, {
  Key? key,
  YomiFallbackFilterBuilder? fallbackBuilder,
}) {
  switch (profile) {
    case YomiFilterProfile.kotatsu:
      return KotatsuFilterView(
        key: key,
        filters: filters,
        onChanged: onChanged,
        fallbackBuilder: fallbackBuilder,
      );
    case YomiFilterProfile.aniyomi:
      return AniyomiFilterView(
        key: key,
        filters: filters,
        onChanged: onChanged,
        fallbackBuilder: fallbackBuilder,
      );
    case YomiFilterProfile.mangayomi:
      return fallbackBuilder?.call(filters, onChanged, key: key) ??
          const SizedBox.shrink();
  }
}

int _activeCount(dynamic f) {
  if (f is GroupFilter) {
    return f.state.fold<int>(0, (a, e) => a + _activeCount(e));
  }
  if (f is CheckBoxFilter) return f.state ? 1 : 0;
  if (f is TriStateFilter) return f.state == 0 ? 0 : 1;
  if (f is TextFilter) return f.state.trim().isEmpty ? 0 : 1;
  return 0;
}

// ───────────────────────── Kotatsu ─────────────────────────

class KotatsuFilterView extends StatefulWidget {
  final List<dynamic> filters;
  final VoidCallback onChanged;
  final YomiFallbackFilterBuilder? fallbackBuilder;
  const KotatsuFilterView({
    super.key,
    required this.filters,
    required this.onChanged,
    this.fallbackBuilder,
  });

  @override
  State<KotatsuFilterView> createState() => _KotatsuFilterViewState();
}

class _KotatsuFilterViewState extends State<KotatsuFilterView> {
  final Map<int, bool> _showAll = {};
  final Map<TextFilter, TextEditingController> _textControllers = {};

  @override
  void didUpdateWidget(covariant KotatsuFilterView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTextControllers();
  }

  @override
  void dispose() {
    for (final c in _textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncTextControllers() {
    final active = <TextFilter>{};
    void collect(List<dynamic> items) {
      for (final item in items) {
        if (item is TextFilter) {
          active.add(item);
          final ctrl = _textControllers[item];
          if (ctrl != null && ctrl.text != item.state) {
            ctrl.value = TextEditingValue(
              text: item.state,
              selection: TextSelection.collapsed(offset: item.state.length),
            );
          }
        } else if (item is GroupFilter) {
          collect(item.state);
        }
      }
    }

    collect(widget.filters);
    for (final k in _textControllers.keys.where((k) => !active.contains(k)).toList()) {
      _textControllers.remove(k)?.dispose();
    }
  }

  TextEditingController _controllerFor(TextFilter f) =>
      _textControllers.putIfAbsent(f, () => TextEditingController(text: f.state));

  void _changed() {
    setState(() {});
    widget.onChanged();
  }

  Widget _buildKotatsuItem(dynamic e, String keyPrefix) {
    if (e is TriStateFilter) {
      return YomiTriCheckbox(filter: e, onChanged: _changed);
    }
    if (e is CheckBoxFilter) {
      return CheckboxListTile(
        dense: true,
        controlAffinity: ListTileControlAffinity.leading,
        value: e.state,
        title: Text(e.name),
        onChanged: (v) {
          e.state = v ?? false;
          _changed();
        },
      );
    }
    if (e is SelectFilter) {
      return YomiSelectCheckboxes(filter: e, onChanged: _changed);
    }
    if (e is SortFilter) {
      return YomiSortCheckboxes(filter: e, onChanged: _changed);
    }
    if (e is TextFilter) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: TextField(
          key: ValueKey('kt_tf_$keyPrefix'),
          controller: _controllerFor(e),
          keyboardType: e.type?.startsWith('year') == true ? TextInputType.number : null,
          decoration: InputDecoration(
            isDense: true,
            labelText: e.name,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) {
            e.state = v;
            widget.onChanged();
          },
        ),
      );
    }
    if (e is HeaderFilter) {
      return ListTile(dense: true, title: Text(e.name));
    }
    if (e is GroupFilter) {
      final n = _activeCount(e);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(n > 0 ? '${e.name} ($n)' : e.name),
          for (var j = 0; j < e.state.length; j++)
            _buildKotatsuItem(e.state[j], '${keyPrefix}_$j'),
        ],
      );
    }
    return widget.fallbackBuilder?.call([e], _changed) ?? const SizedBox.shrink();
  }

  Widget _title(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
    child: Text(t, style: Theme.of(context).textTheme.titleSmall),
  );

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < widget.filters.length; i++) {
      final f = widget.filters[i];
      if (f is SelectFilter) {
        // YomiHub 0.6.0: chip → ô chọn (chọn một)
        children.add(YomiSelectCheckboxes(filter: f, onChanged: _changed));
      } else if (f is GroupFilter) {
        final items = f.state;
        final many = items.length > 24;
        final all = _showAll[i] ?? false;
        final shown = many && !all
            ? [
                ...items.where((e) => _activeCount(e) > 0),
                ...items.where((e) => _activeCount(e) == 0).take(24),
              ]
            : items;
        final n = _activeCount(f);
        children.add(_title(n > 0 ? '${f.name} ($n)' : f.name));
        // YomiHub 0.6.0: chip → ô chọn (tri-state / checkbox / select / sort / text / nested group)
        for (var j = 0; j < shown.length; j++) {
          children.add(_buildKotatsuItem(shown[j], 'g_${i}_$j'));
        }
        if (many) {
          children.add(
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _showAll[i] = !all),
                child: Text(all ? tr('Thu gọn') : tr('Xem tất cả ({p0})', {'p0': items.length})),
              ),
            ),
          );
        }
      } else if (f is TextFilter) {
        children.add(_buildKotatsuItem(f, 't_$i'));
      } else {
        children.add(
          widget.fallbackBuilder?.call([f], widget.onChanged) ?? const SizedBox.shrink(),
        );
      }
    }
    children.add(const SizedBox(height: 16));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}

// ───────────────────── Aniyomi / Nekoyomi ─────────────────────

class AniyomiFilterView extends StatefulWidget {
  final List<dynamic> filters;
  final VoidCallback onChanged;
  final YomiFallbackFilterBuilder? fallbackBuilder;
  const AniyomiFilterView({
    super.key,
    required this.filters,
    required this.onChanged,
    this.fallbackBuilder,
  });

  @override
  State<AniyomiFilterView> createState() => _AniyomiFilterViewState();
}

class _AniyomiFilterViewState extends State<AniyomiFilterView> {
  final Map<int, String> _q = {};

  void _changed() {
    setState(() {});
    widget.onChanged();
  }

  // YomiHub 0.6.0: ô chọn 3 trạng thái dùng chung (bao gồm → loại trừ → tắt)
  Widget _tri(TriStateFilter e) => YomiTriCheckbox(filter: e, onChanged: _changed);

  List<Widget> _items(List<dynamic> list, {String q = ''}) {
    final out = <Widget>[];
    for (final e in list) {
      if (q.isNotEmpty && !_nameOf(e).toLowerCase().contains(q)) continue;
      if (e is TriStateFilter) {
        out.add(_tri(e));
      } else if (e is CheckBoxFilter) {
        out.add(
          CheckboxListTile(
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            value: e.state,
            title: Text(e.name),
            onChanged: (v) {
              e.state = v ?? false;
              _changed();
            },
          ),
        );
      } else {
        out.add(widget.fallbackBuilder?.call([e], _changed) ?? const SizedBox.shrink());
      }
    }
    return out;
  }

  static String _nameOf(dynamic e) {
    try {
      return '${e.name}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < widget.filters.length; i++) {
      final f = widget.filters[i];
      if (f is GroupFilter) {
        final n = _activeCount(f);
        final long = f.state.length > 15;
        final q = (_q[i] ?? '').trim().toLowerCase();
        children.add(
          ExpansionTile(
            key: PageStorageKey<String>('yh_prof_${i}_${f.name}'),
            title: Text(f.name, style: const TextStyle(fontSize: 14)),
            trailing: n > 0
                ? Badge(label: Text('$n'), child: const Icon(Icons.expand_more))
                : null,
            children: [
             YomiFilterStorageScope(children: [
              if (long)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                  child: TextField(
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      hintText: tr('Tìm trong {p0}…', {'p0': f.name}),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => _q[i] = v),
                  ),
                ),
              ..._items(f.state, q: q),
             ]),
            ],
          ),
        );
      } else if (f is TriStateFilter) {
        children.add(_tri(f));
      } else {
        children.add(widget.fallbackBuilder?.call([f], _changed) ?? const SizedBox.shrink());
      }
    }
    return Column(children: children);
  }
}
