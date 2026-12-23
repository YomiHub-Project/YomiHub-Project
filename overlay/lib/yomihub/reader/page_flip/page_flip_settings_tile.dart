import 'package:flutter/material.dart';
import 'package:mangayomi/modules/widgets/yh_radio_group.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/reader/page_flip/page_flip_effect.dart';

/// ListTile + SimpleDialog picker for Manga reader settings ([ReaderScreen] and
/// [ReaderSettingsModal]).
class PageFlipSettingTile extends StatelessWidget {
  final bool isNovel;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;

  const PageFlipSettingTile({
    super.key,
    required this.isNovel,
    this.titleStyle,
    this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: YomiPrefs.changes,
      builder: (context, _, _) {
        final current = PageFlipHelper.effectFor(isNovel: isNovel);
        return ListTile(
          onTap: () => showPageFlipEffectDialog(context, isNovel: isNovel),
          title: Text(tr('Hiệu ứng lật trang'), style: titleStyle),
          subtitle: Text(
            '${current.label} • ${isNovel ? tr('Áp dụng cho chế độ phân trang') : tr('Áp dụng cho chế độ đọc trang ngang')}',
            style:
                subtitleStyle ??
                TextStyle(
                  fontSize: 11,
                  color: Theme.of(
                    context,
                  ).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                ),
          ),
        );
      },
    );
  }
}

/// Opens a radio dialog to choose one of the 4 [PageFlipEffect] options.
Future<void> showPageFlipEffectDialog(
  BuildContext context, {
  required bool isNovel,
}) {
  final current = PageFlipHelper.effectFor(isNovel: isNovel);
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      return SimpleDialog(
        title: Text(tr('Hiệu ứng lật trang')),
        children: [
          YhRadioGroup<PageFlipEffect>(
            groupValue: current,
            onChanged: (val) {
              if (val != null) {
                PageFlipHelper.setEffect(val, isNovel: isNovel);
                Navigator.pop(ctx);
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: PageFlipEffect.values.map((effect) {
                return RadioListTile<PageFlipEffect>(
                  value: effect,
                  title: Text(effect.label),
                  subtitle: Text(
                    effect.description,
                    style: const TextStyle(fontSize: 11),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    },
  );
}

/// Compact 2x2 chip selector matching [NovelReaderSettingsSheet]'s
/// `_SettingSection` design.
class PageFlipChipSelector extends StatelessWidget {
  final bool isNovel;

  const PageFlipChipSelector({super.key, required this.isNovel});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: YomiPrefs.changes,
      builder: (context, _, _) {
        final current = PageFlipHelper.effectFor(isNovel: isNovel);
        final primary = Theme.of(context).primaryColor;
        const effects = PageFlipEffect.values;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _EffectChip(
                    effect: effects[0],
                    isSelected: current == effects[0],
                    onTap: () =>
                        PageFlipHelper.setEffect(effects[0], isNovel: isNovel),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _EffectChip(
                    effect: effects[1],
                    isSelected: current == effects[1],
                    onTap: () =>
                        PageFlipHelper.setEffect(effects[1], isNovel: isNovel),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _EffectChip(
                    effect: effects[2],
                    isSelected: current == effects[2],
                    onTap: () =>
                        PageFlipHelper.setEffect(effects[2], isNovel: isNovel),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _EffectChip(
                    effect: effects[3],
                    isSelected: current == effects[3],
                    onTap: () =>
                        PageFlipHelper.setEffect(effects[3], isNovel: isNovel),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              current.description,
              style: TextStyle(
                fontSize: 11,
                color: primary.withValues(alpha: 0.85),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EffectChip extends StatelessWidget {
  final PageFlipEffect effect;
  final bool isSelected;
  final VoidCallback onTap;

  const _EffectChip({
    required this.effect,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final textColor = Theme.of(context).textTheme.bodyMedium?.color;
    return Material(
      color: isSelected ? primary.withValues(alpha: 0.14) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? primary
                  : Colors.grey.withValues(alpha: 0.25),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                effect.icon,
                size: 16,
                color: isSelected ? primary : textColor?.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  effect.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? primary : textColor,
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
