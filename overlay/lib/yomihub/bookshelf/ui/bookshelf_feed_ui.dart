/// YomiHub 0.6.4 – UI for FN-16 (banner "Ấn phẩm liên quan tủ sách của bạn"),
/// FN-29 (news source settings) and FN-22 (cover photo recognition).
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:mangayomi/yomihub/bookshelf/bookshelf_cover_match.dart';
import 'package:mangayomi/yomihub/bookshelf/bookshelf_feed.dart';
import 'package:mangayomi/yomihub/bookshelf/bookshelf_models.dart';
import 'package:mangayomi/yomihub/bookshelf/bookshelf_store.dart';
import 'package:mangayomi/yomihub/bookshelf/ui/bookshelf_dialogs.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

String bsFeedKindLabel(BsFeedKind k) => switch (k) {
      BsFeedKind.limited => tr('Bản Limited / đặc biệt'),
      BsFeedKind.artbook => tr('Artbook'),
      BsFeedKind.poster => tr('Poster'),
      BsFeedKind.colorwalk => tr('ColorWalk'),
      BsFeedKind.databook => tr('DataBook / Fanbook'),
      BsFeedKind.boxset => tr('Boxset'),
      BsFeedKind.regular => tr('Bản thường'),
    };

/// FN-16: horizontal banner of publisher news matching the shelf.
class BsFeedBanner extends StatelessWidget {
  const BsFeedBanner({super.key, required this.onOpenSeries});
  final void Function(String seriesId) onOpenSeries;

  @override
  Widget build(BuildContext context) {
    final feed = BookshelfFeed.instance;
    return ListenableBuilder(
      listenable: feed,
      builder: (context, _) {
        if (!feed.enabled) return const SizedBox.shrink();
        final items = feed.banners;
        final cs = Theme.of(context).colorScheme;
        final sourceName = {for (final s in feed.sources) s.id: s.name};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.campaign_outlined, size: 20, color: cs.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(tr('Ấn phẩm liên quan tủ sách của bạn'),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                ),
                if (feed.busy)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                else
                  IconButton(
                    tooltip: tr('Tải lại tin phát hành'),
                    icon: const Icon(Icons.refresh),
                    onPressed: () => feed.refresh(force: true),
                  ),
                IconButton(
                  tooltip: tr('Cài đặt thanh gợi ý & nguồn tin'),
                  icon: const Icon(Icons.tune),
                  onPressed: () => showBsFeedSettings(context),
                ),
              ],
            ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  feed.lastError != null
                      ? tr('Chưa đọc được tin của một số NXB: {p0}', {'p0': feed.lastError!})
                      : tr('Chưa có ấn phẩm mới khớp với các bộ trong tủ sách.'),
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                ),
              )
            else
              SizedBox(
                height: 132,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final m = items[i];
                    return SizedBox(
                      width: 270,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            final u = Uri.tryParse(m.item.link);
                            if (u != null) launchUrl(u, mode: LaunchMode.externalApplication);
                          },
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${sourceName[m.item.sourceId] ?? m.item.sourceId} · ${m.kinds.map(bsFeedKindLabel).join(', ')}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 11, color: cs.primary),
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      tooltip: tr('Tuỳ chọn'),
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.more_vert, size: 18),
                                      onSelected: (v) {
                                        if (v == 'hide') feed.dismiss(m.item);
                                        if (v == 'mute') feed.muteSeries(m.series.id);
                                        if (v == 'open') onOpenSeries(m.series.id);
                                      },
                                      itemBuilder: (_) => [
                                        PopupMenuItem(value: 'open', child: Text(tr('Mở bộ trong tủ sách'))),
                                        PopupMenuItem(value: 'hide', child: Text(tr('Ẩn tin này'))),
                                        PopupMenuItem(value: 'mute', child: Text(tr('Không quan tâm bộ này'))),
                                      ],
                                    ),
                                  ],
                                ),
                                Text(m.item.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                                const Spacer(),
                                Text(tr('Bộ trong tủ: {p0}', {'p0': m.series.title}),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}

/// FN-29: settings of the banner and the news sources.
Future<void> showBsFeedSettings(BuildContext context) async {
  final feed = BookshelfFeed.instance;
  final sources = feed.sources;
  final kinds = feed.kinds;
  var enabled = feed.enabled;
  var max = feed.maxBanners.toDouble();
  final ctrls = {for (final s in sources) s.id: TextEditingController(text: s.url)};
  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(tr('Cài đặt thanh gợi ý & nguồn tin')),
        content: SizedBox(
          width: 520,
          child: ListView(
            shrinkWrap: true,
            children: [
              SwitchListTile(
                value: enabled,
                title: Text(tr('Hiện thanh "Ấn phẩm liên quan tủ sách của bạn"')),
                onChanged: (v) => setState(() => enabled = v),
              ),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: Text(tr('Nhà xuất bản'),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.add_business_outlined, size: 18),
                    label: Text(tr('Thêm từ danh sách NXB')),
                    onPressed: () async {
                      final picked = await showBsPublisherPickerDialog(ctx);
                      if (picked == null || !ctx.mounted) return;
                      final id = picked.id.toLowerCase();
                      if (sources.any((s) => s.id == id || s.name == picked.name)) {
                        return;
                      }
                      final added = BsFeedSource(id, picked.name, picked.url);
                      setState(() {
                        sources.add(added);
                        ctrls[id] = TextEditingController(text: picked.url);
                      });
                    },
                  ),
                ],
              ),
              for (final s in sources) ...[
                CheckboxListTile(
                  value: s.enabled,
                  title: Text(s.name),
                  onChanged: (v) => setState(() => s.enabled = v ?? false),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextField(
                    controller: ctrls[s.id],
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: tr('Địa chỉ trang sách mới / RSS'),
                      hintText: 'https://…',
                    ),
                  ),
                ),
              ],
              const Divider(),
              Text(tr('Loại tin quan tâm (không chọn = tất cả)'), style: const TextStyle(fontWeight: FontWeight.bold)),
              for (final k in BsFeedKind.values)
                CheckboxListTile(
                  dense: true,
                  value: kinds.contains(k),
                  title: Text(bsFeedKindLabel(k)),
                  onChanged: (v) => setState(() => v == true ? kinds.add(k) : kinds.remove(k)),
                ),
              const Divider(),
              Text(tr('Số tin tối đa trên thanh: {p0}', {'p0': max.round()})),
              Slider(value: max, min: 1, max: 20, divisions: 19, onChanged: (v) => setState(() => max = v)),
              TextButton.icon(
                icon: const Icon(Icons.restore),
                label: Text(tr('Hiện lại tin đã ẩn và các bộ đã bỏ quan tâm')),
                onPressed: () => feed.unmuteAll(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Huỷ'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Lưu'))),
        ],
      ),
    ),
  );
  if (saved == true) {
    for (final s in sources) {
      s.url = ctrls[s.id]!.text.trim();
    }
    await feed.setEnabled(enabled);
    await feed.setSources(sources);
    await feed.setKinds(kinds);
    await feed.setMaxBanners(max.round());
    await feed.refresh(force: true);
  }
  for (final c in ctrls.values) {
    c.dispose();
  }
}

Future<String> _saveLocalCoverCopy(Uint8List bytes) async {
  final docs = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(docs.path, 'yomihub_bookshelf', 'photos'));
  if (!await dir.exists()) await dir.create(recursive: true);
  final dest = p.join(dir.path, 'cover_${DateTime.now().microsecondsSinceEpoch}.jpg');
  await File(dest).writeAsBytes(bytes);
  return dest;
}

/// FN-22 / FN-32: recognize a book cover from uploaded image file(s) or
/// one/multiple image URLs, match against the shelf, and optionally save it.
Future<void> showBsCoverMatch(BuildContext context, {required void Function(String seriesId) onOpenSeries}) async {
  final urlsCtrl = TextEditingController();
  var busy = false;
  var results = <BsCoverMatchResult>[];
  String? statusMsg;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        Future<void> runFiles() async {
          final files = await FilePicker.pickFiles(
            type: FileType.image,
            allowMultiple: true,
          );
          if (files.isEmpty || !ctx.mounted) return;
          setState(() {
            busy = true;
            statusMsg = null;
          });
          final out = <BsCoverMatchResult>[];
          try {
            final cached = await BookshelfCoverMatch.coverHashes();
            for (final f in files) {
              Uint8List? bytes;
              try {
                bytes = await f.readAsBytes();
              } catch (_) {
                if (f.path != null) bytes = await File(f.path!).readAsBytes();
              }
              if (bytes == null || bytes.isEmpty) {
                out.add(BsCoverMatchResult(
                  sourceLabel: f.name,
                  error: tr('Không đọc được tệp ảnh'),
                ));
                continue;
              }
              final candidates =
                  await BookshelfCoverMatch.matchWithCached(bytes, cached);
              out.add(BsCoverMatchResult(
                sourceLabel: f.name,
                bytes: bytes,
                candidates: candidates,
              ));
            }
          } finally {
            if (ctx.mounted) {
              setState(() {
                busy = false;
                results = out;
              });
            }
          }
        }

        Future<void> runUrls() async {
          final urls = BookshelfCoverMatch.parseCoverUrls(urlsCtrl.text);
          if (urls.isEmpty) {
            setState(() => statusMsg = tr('Vui lòng nhập ít nhất 1 URL ảnh bìa hợp lệ (http/https)'));
            return;
          }
          setState(() {
            busy = true;
            statusMsg = null;
          });
          try {
            final out = await BookshelfCoverMatch.matchUrls(urls);
            if (ctx.mounted) {
              setState(() {
                busy = false;
                results = out;
              });
            }
          } catch (e) {
            if (ctx.mounted) {
              setState(() {
                busy = false;
                statusMsg = '$e';
              });
            }
          }
        }

        Future<void> saveCoverTo(BsSeries target, BsCoverMatchResult r) async {
          String? src = r.url;
          if ((src == null || src.isEmpty) && r.bytes != null) {
            src = await _saveLocalCoverCopy(r.bytes!);
          }
          if (src == null || src.isEmpty) return;
          await BookshelfCoverMatch.saveCoverToSeries(
            target.id,
            src,
            bytes: r.bytes,
          );
          if (ctx.mounted) {
            setState(() => statusMsg = tr('Đã lưu ảnh bìa cho bộ "{p0}"', {'p0': target.title}));
          }
        }

        return AlertDialog(
          title: Text(tr('Nhận diện bìa sách')),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.tonalIcon(
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(tr('Chọn ảnh bìa từ máy (1 hoặc nhiều ảnh)')),
                    onPressed: busy ? null : runFiles,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: urlsCtrl,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: tr('Liên kết URL ảnh bìa (1 hoặc nhiều URL, mỗi dòng 1 URL)'),
                      hintText: 'https://...\nhttps://...',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.link),
                    label: Text(tr('Nhận diện từ URL ảnh bìa')),
                    onPressed: busy ? null : runUrls,
                  ),
                  if (busy) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 6),
                    Text(tr('Đang tải và đối soát ảnh bìa với tủ sách…')),
                  ],
                  if (statusMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(statusMsg!, style: TextStyle(color: Theme.of(ctx).colorScheme.primary)),
                  ],
                  for (final r in results) ...[
                    const Divider(height: 20),
                    Text(
                      r.sourceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    if (r.bytes != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.memory(r.bytes!, height: 110, fit: BoxFit.contain),
                        ),
                      ),
                    if (r.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          tr('Không tải/giải mã được ảnh bìa: {p0}', {'p0': r.error!}),
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      )
                    else if (r.candidates.isEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          tr('Chưa tìm thấy bộ nào khớp ảnh bìa này trong tủ sách.'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(tr('Tạo bộ mới với bìa này')),
                          onPressed: () async {
                            String? initCover = r.url;
                            if ((initCover == null || initCover.isEmpty) && r.bytes != null) {
                              initCover = await _saveLocalCoverCopy(r.bytes!);
                            }
                            if (!ctx.mounted) return;
                            final created = await showBsSeriesFormDialog(
                              ctx,
                              initialCover: initCover,
                            );
                            if (created != null && ctx.mounted) {
                              Navigator.pop(ctx);
                              onOpenSeries(created.id);
                            }
                          },
                        ),
                      ),
                    ] else
                      for (final c in r.candidates)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.menu_book_outlined),
                          title: Text(c.series.title),
                          subtitle: Text(tr('Giống {p0}%', {'p0': c.percent})),
                          trailing: IconButton(
                            tooltip: tr('Lưu ảnh bìa này vào bộ'),
                            icon: const Icon(Icons.save_alt),
                            onPressed: () => saveCoverTo(c.series, r),
                          ),
                          onTap: () {
                            Navigator.pop(ctx);
                            onOpenSeries(c.series.id);
                          },
                        ),
                  ],
                ],
              ),
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Đóng')))],
        );
      },
    ),
  );
  urlsCtrl.dispose();
}
