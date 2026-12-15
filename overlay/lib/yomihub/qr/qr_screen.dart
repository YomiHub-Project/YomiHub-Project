import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/settings/browse/providers/browse_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:mangayomi/yomihub/browser/browser_screen.dart';
import 'package:mangayomi/yomihub/qr/barcode_encoder.dart';
import 'package:mangayomi/yomihub/repos/repo_importer.dart';
import 'package:mangayomi/yomihub/vpn/vpn_tunnels.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zxing2/qrcode.dart' as zx;

/// YomiHub 0.1.5: Settings › Mã QR — scan (camera on Android, or from an
/// image file on every platform) and generate QR codes.
///
/// Scanned codes are understood: extension repository links and deep links
/// (tachiyomi:// aniyomi:// mihon:// lnreader:// yomihub:// …), raw repo index
/// URLs, VPN profiles (WireGuard .conf text, vless/vmess/trojan/ss links),
/// web links (open in the in-app browser) and plain text (copy).
class YomiQrScreen extends ConsumerStatefulWidget {
  const YomiQrScreen({super.key});

  @override
  ConsumerState<YomiQrScreen> createState() => _YomiQrScreenState();
}

class _YomiQrScreenState extends ConsumerState<YomiQrScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  final _text = TextEditingController();
  final _qrBoundaryKey = GlobalKey();
  final _barcodeText = TextEditingController();
  final _barcodeBoundaryKey = GlobalKey();
  YomiBarcodeFormat _barcodeFormat = YomiBarcodeFormat.code128;
  MobileScannerController? _cam;
  bool _handling = false;
  String? _last;

  bool get _hasCamera => Platform.isAndroid || Platform.isIOS;

  @override
  void initState() {
    super.initState();
    if (_hasCamera) {
      _cam = MobileScannerController(
        // 0.6.5 (YomiHub Update: QR Code & Barcode Generator & Scanner
        // Project): book / product barcodes too (EAN-13 = ISBN, UPC, Code128…)
        formats: const [
          BarcodeFormat.qrCode,
          BarcodeFormat.ean13,
          BarcodeFormat.ean8,
          BarcodeFormat.upcA,
          BarcodeFormat.upcE,
          BarcodeFormat.code128,
          BarcodeFormat.code39,
          BarcodeFormat.dataMatrix,
        ],
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
    _tabs.addListener(() {
      // YomiHub 0.1.9: the listener also fires while the tab animates and
      // right after the widget's own auto-start, which threw
      // MobileScannerException(controllerInitializing) (logs.txt).
      if (_cam == null || _tabs.indexIsChanging) return;
      final f = _tabs.index == 0 ? _cam!.start() : _cam!.stop();
      f.catchError((Object _) {});
    });
  }

  @override
  void dispose() {
    _cam?.dispose();
    _tabs.dispose();
    _text.dispose();
    _barcodeText.dispose();
    super.dispose();
  }

  // ───────────── scanning ─────────────

  Future<void> _onCode(String? raw) async {
    if (raw == null || raw.trim().isEmpty || _handling) return;
    _handling = true;
    _last = raw.trim();
    try {
      await _cam?.stop();
    } catch (_) {}
    if (mounted) setState(() {});
    try {
      await _handle(_last!);
    } finally {
      _handling = false;
      if (mounted && _tabs.index == 0) await _cam?.start();
    }
  }

  Future<void> _fromImage() async {
    final res = await FilePicker.pickFiles(type: FileType.image);
    if (!mounted) return;
    final path = res.isEmpty ? null : res.first.path;
    if (path == null) return;
    String? text;
    if (_cam != null) {
      final cap = await _cam!.analyzeImage(path);
      if (!mounted) return;
      text = cap?.barcodes.firstOrNull?.rawValue;
    }
    text ??= await _decodeFile(path);
    if (!mounted) return;
    if (text == null) {
      _snack(tr('Không tìm thấy mã QR trong ảnh'));
      return;
    }
    await _onCode(text);
  }

  /// Pure-Dart decoder (zxing2) – works on Windows too.
  static Future<String?> _decodeFile(String path) async {
    try {
      final decoded = img.decodeImage(await File(path).readAsBytes());
      if (decoded == null) return null;
      final im = decoded.width > 1600
          ? img.copyResize(decoded, width: 1600)
          : decoded;
      final pixels = Int32List(im.width * im.height);
      var i = 0;
      for (final p in im) {
        pixels[i++] =
            0xFF000000 | (p.r.toInt() << 16) | (p.g.toInt() << 8) | p.b.toInt();
      }
      final source = zx.RGBLuminanceSource(im.width, im.height, pixels);
      final bitmap = zx.BinaryBitmap(zx.GlobalHistogramBinarizer(source));
      return zx.QRCodeReader().decode(bitmap).text;
    } catch (_) {
      return null;
    }
  }

  Future<void> _handle(String code) async {
    final uri = Uri.tryParse(code);
    final scheme = uri?.scheme.toLowerCase() ?? '';
    // 1) repository deep links
    if (uri != null &&
        (uri.host == 'add-repo' ||
            uri.host == 'extension-store' ||
            (scheme == 'lnreader' && uri.host == 'repo'))) {
      final repos = YomiRepoImporter.fromDeepLink(uri);
      if (repos.isNotEmpty) return _addRepos(repos);
    }
    // 2) raw repository index
    if ((scheme == 'http' || scheme == 'https') &&
        RegExp(
          r'(index(\.min)?\.(json|pb)|plugins(\.min)?\.json|anime_index\.json|novel_index\.json|sources/index)',
        ).hasMatch(code)) {
      return _addRepos([ImportedRepo(code)]);
    }
    // 3) VPN profiles
    final vpnType = _vpnType(code);
    if (vpnType != null) {
      final ok = await _confirm(
        tr('Thêm hồ sơ VPN'),
        tr('Nhận ra cấu hình {p0}. Thêm vào VPN & DNS › Dịch vụ VPN?', {'p0': vpnType.label}),
      );
      if (ok) {
        await YomiTunnels.instance.init();
        final err = await YomiTunnels.instance.importText(code, type: vpnType);
        if (!mounted) return;
        _snack(err ?? tr('Đã thêm hồ sơ {p0}', {'p0': vpnType.label}));
      }
      return;
    }
    // 4) web links
    if (scheme == 'http' || scheme == 'https') {
      final act = await _choose(code, [tr('Mở trong trình duyệt'), tr('Sao chép')]);
      if (!mounted) return;
      if (act == 0) {
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => BrowserScreen(initialUrl: code)),
        );
      } else if (act == 1) {
        await Clipboard.setData(ClipboardData(text: code));
        if (!mounted) return;
        _snack(tr('Đã sao chép'));
      }
      return;
    }
    // 5) anything else
    final act = await _choose(code, [tr('Sao chép')]);
    if (act == 0) {
      await Clipboard.setData(ClipboardData(text: code));
      if (!mounted) return;
      _snack(tr('Đã sao chép'));
    }
  }

  static TunnelType? _vpnType(String code) {
    final t = code.trim();
    if (RegExp(r'^(vless|vmess|trojan|ss)://', caseSensitive: false).hasMatch(t)) {
      return TunnelType.xray;
    }
    if (t.contains('[Interface]') && t.contains('[Peer]')) {
      return TunnelType.wireguard;
    }
    if (RegExp(r'^\s*client\s*$', multiLine: true).hasMatch(t) &&
        t.contains('remote ')) {
      return TunnelType.openvpn;
    }
    return null;
  }

  Future<void> _addRepos(List<ImportedRepo> repos) async {
    final ok = await _confirm(
      tr('Thêm kho tiện ích'),
      repos.map((r) => r.url).join('\n'),
    );
    if (!ok || !mounted) return;
    final n = await YomiRepoImporter.addAll(ref, repos);
    if (!mounted) return;
    _snack(n > 0 ? tr('Đã thêm {p0} kho tiện ích', {'p0': n}) : tr('Kho đã có sẵn hoặc không đọc được'));
  }

  Future<bool> _confirm(String title, String body) async {
    if (!mounted) return false;
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(title),
            content: SingleChildScrollView(child: SelectableText(body)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(tr('Huỷ')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(tr('Thêm')),
              ),
            ],
          ),
        ) ==
        true;
  }

  Future<int?> _choose(String code, List<String> actions) async {
    if (!mounted) return null;
    return showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Nội dung mã QR')),
        content: SingleChildScrollView(child: SelectableText(code)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('Đóng')),
          ),
          for (var i = 0; i < actions.length; i++)
            FilledButton.tonal(
              onPressed: () => Navigator.pop(ctx, i),
              child: Text(actions[i]),
            ),
        ],
      ),
    );
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  // ───────────── generating ─────────────

  void _fillRepos() {
    final urls = <String>[
      for (final t in (isTv ? const [ItemType.anime] : ItemType.values))
        ...ref.read(extensionsRepoStateProvider(t))
            .map((r) => r.jsonUrl ?? '')
            .where((u) => u.isNotEmpty),
    ];
    if (urls.isEmpty) {
      _snack(tr('Chưa có kho tiện ích nào'));
      return;
    }
    // One yomihub:// link carrying every repository (url= repeated).
    final link = Uri(
      scheme: 'yomihub',
      host: 'add-repo',
      queryParameters: {'url': urls},
    ).toString();
    setState(() => _text.text = link);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Mã QR')),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(icon: const Icon(Icons.qr_code_scanner), text: tr('Quét mã')),
            Tab(icon: const Icon(Icons.qr_code_2), text: tr('Tạo mã')),
            Tab(icon: const Icon(Icons.view_week_outlined), text: tr('Tạo mã vạch')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        physics: const NeverScrollableScrollPhysics(),
        children: [_scanTab(), _makeTab(), _barcodeTab()],
      ),
    );
  }

  Widget _scanTab() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: _cam == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      tr('Máy tính không có máy quét camera tích hợp. Chọn ảnh chứa mã QR (ảnh chụp màn hình…) để đọc.'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _cam!,
                      onDetect: (c) => _onCode(c.barcodes.firstOrNull?.rawValue),
                      errorBuilder: (ctx, e) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            tr('Không mở được camera ({p0}). Hãy cấp quyền Camera cho YomiHub hoặc chọn ảnh.', {'p0': e.errorCode.name}),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 3),
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: IconButton.filledTonal(
                        tooltip: tr('Đèn flash'),
                        icon: const Icon(Icons.flash_on),
                        onPressed: () => _cam?.toggleTorch(),
                      ),
                    ),
                  ],
                ),
        ),
        if (_last != null)
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(tr('Mã vừa quét')),
            subtitle: Text(_last!, maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: () => _handle(_last!),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton.icon(
            icon: const Icon(Icons.image_outlined),
            label: Text(tr('Quét từ ảnh')),
            onPressed: _fromImage,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(
            tr('Hiểu được: link kho tiện ích (Mihon, Aniyomi, Nekoyomi, LNReader, Mangayomi…), cấu hình VPN (WireGuard, OpenVPN, vless/vmess/trojan/ss), link web và văn bản.'),
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _makeTab() {
    final data = _text.text.trim();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _text,
          minLines: 1,
          maxLines: 5,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: tr('Nội dung (link, văn bản, cấu hình VPN…)'),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.extension_outlined, size: 18),
              label: Text(tr('Kho tiện ích của tôi')),
              onPressed: _fillRepos,
            ),
            ActionChip(
              avatar: const Icon(Icons.content_paste, size: 18),
              label: Text(tr('Dán')),
              onPressed: () async {
                final c = await Clipboard.getData('text/plain');
                if (!mounted) return;
                if (c?.text != null) setState(() => _text.text = c!.text!);
              },
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (data.isNotEmpty)
          Center(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: utf8.encode(data).length > 2331
                  ? SizedBox(
                      width: 260,
                      child: Text(
                        tr('Nội dung quá dài cho một mã QR (tối đa ~2.300 byte).'),
                        style: TextStyle(color: Colors.black),
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RepaintBoundary(
                          key: _qrBoundaryKey,
                          child: Container(
                            color: Colors.white,
                            padding: const EdgeInsets.all(12),
                            child: QrImageView(
                              data: data,
                              size: 240,
                              backgroundColor: Colors.white,
                              errorCorrectionLevel: QrErrorCorrectLevel.M,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            FilledButton.icon(
                              icon: const Icon(Icons.download_rounded),
                              label: Text(tr('Lưu mã QR dưới dạng ảnh PNG')),
                              onPressed: _saveQrPng,
                            ),
                            Builder(
                              builder: (btnCtx) => OutlinedButton.icon(
                                icon: const Icon(Icons.share_outlined),
                                label: Text(tr('Chia sẻ')),
                                onPressed: () => _shareBoundaryPng(
                                  _qrBoundaryKey,
                                  'YomiHub_QR',
                                  btnCtx,
                                  renderErrMsg: tr('Không thể kết xuất hình ảnh mã QR'),
                                  convertErrMsg: tr('Không thể chuyển đổi mã QR thành định dạng PNG'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
      ],
    );
  }

  Widget _barcodeTab() {
    final theme = Theme.of(context);
    final raw = _barcodeText.text;
    final trimmed = raw.trim();
    final isNumeric =
        _barcodeFormat == YomiBarcodeFormat.ean13 ||
        _barcodeFormat == YomiBarcodeFormat.upca ||
        _barcodeFormat == YomiBarcodeFormat.itf;

    EncodedBarcode? encoded;
    String? errorMsg;
    if (trimmed.isNotEmpty) {
      try {
        encoded = YomiBarcodeEncoder.encode(_barcodeFormat, raw);
      } on BarcodeValidationException catch (e) {
        errorMsg = e.message;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          tr('Định dạng mã vạch'),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final fmt in YomiBarcodeFormat.values)
              ChoiceChip(
                label: Text(fmt.label),
                selected: _barcodeFormat == fmt,
                onSelected: (_) => setState(() => _barcodeFormat = fmt),
              ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _barcodeText,
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          textCapitalization: _barcodeFormat == YomiBarcodeFormat.code39
              ? TextCapitalization.characters
              : TextCapitalization.none,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: tr('Nội dung mã vạch'),
            hintText: _barcodeHint(_barcodeFormat),
            border: const OutlineInputBorder(),
            suffixIcon: raw.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _barcodeText.clear()),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.content_paste, size: 18),
              label: Text(tr('Dán')),
              onPressed: () async {
                final c = await Clipboard.getData('text/plain');
                if (!mounted) return;
                if (c?.text != null) {
                  setState(() => _barcodeText.text = c!.text!);
                }
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: Text(tr('Điền mẫu thử')),
              onPressed: () => setState(
                () => _barcodeText.text = _barcodeSample(_barcodeFormat),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (errorMsg != null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.error_outline,
                  color: theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    errorMsg,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (encoded != null) ...[
          if (encoded.normalizedData != trimmed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                tr('Số kiểm tra tự tính: {p0}', {
                  'p0': encoded.normalizedData,
                }),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ),
          Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: RepaintBoundary(
                key: _barcodeBoundaryKey,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  child: CustomPaint(
                    size: Size(
                      math.max(
                        260.0,
                        math.min(
                          900.0,
                          (encoded.quietZoneLeft +
                                  encoded.moduleCount +
                                  encoded.quietZoneRight) *
                              2.2,
                        ),
                      ),
                      148,
                    ),
                    painter: YomiBarcodePainter(encoded),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.download_rounded),
                label: Text(tr('Lưu mã vạch dưới dạng ảnh PNG')),
                onPressed: _saveBarcodePng,
              ),
              Builder(
                builder: (btnCtx) => OutlinedButton.icon(
                  icon: const Icon(Icons.share_outlined),
                  label: Text(tr('Chia sẻ')),
                  onPressed: () => _shareBoundaryPng(
                    _barcodeBoundaryKey,
                    'YomiHub_Barcode_${_barcodeFormat.id}',
                    btnCtx,
                    renderErrMsg: tr('Không thể kết xuất hình ảnh mã vạch'),
                    convertErrMsg: tr('Không thể chuyển đổi mã vạch thành định dạng PNG'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  String _barcodeHint(YomiBarcodeFormat format) => switch (format) {
    YomiBarcodeFormat.code128 => tr('Nhập ký tự ASCII (chữ, số, ký hiệu…)'),
    YomiBarcodeFormat.ean13 => tr('Nhập 12 hoặc 13 chữ số (ví dụ 5901234123457)'),
    YomiBarcodeFormat.upca => tr('Nhập 11 hoặc 12 chữ số (ví dụ 03600029145)'),
    YomiBarcodeFormat.code39 => tr('Nhập chữ hoa A–Z, số 0–9 và - . / + % khoảng trắng'),
    YomiBarcodeFormat.itf => tr('Nhập số lượng chữ số chẵn (ví dụ 12345678)'),
  };

  String _barcodeSample(YomiBarcodeFormat format) => switch (format) {
    YomiBarcodeFormat.code128 => 'YomiHub-068',
    YomiBarcodeFormat.ean13 => '5901234123457',
    YomiBarcodeFormat.upca => '03600029145',
    YomiBarcodeFormat.code39 => 'YOMIHUB-39',
    YomiBarcodeFormat.itf => '12345678',
  };

  Future<Uint8List?> _captureBoundaryPng(
    GlobalKey boundaryKey, {
    required String renderErrMsg,
    required String convertErrMsg,
  }) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      _snack(renderErrMsg);
      return null;
    }
    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      _snack(convertErrMsg);
      return null;
    }
    return byteData.buffer.asUint8List();
  }

  Future<void> _savePng({
    required GlobalKey boundaryKey,
    required String filePrefix,
    required String dialogTitle,
    required String renderErrMsg,
    required String convertErrMsg,
    required String Function(String fileName) successMsg,
    required String Function(Object err) errorMsg,
  }) async {
    try {
      final bytes = await _captureBoundaryPng(
        boundaryKey,
        renderErrMsg: renderErrMsg,
        convertErrMsg: convertErrMsg,
      );
      if (bytes == null || !mounted) return;
      final defaultName =
          '${filePrefix}_${DateTime.now().millisecondsSinceEpoch}.png';

      // 0.6.9: Android cũng dùng hộp thoại "Lưu thành" của hệ thống (SAF) để người dùng
      // chọn Tải xuống/Ảnh – trước đây PNG nằm trong Android/data/<app>/files (khó tìm).
      // SAF lỗi (máy không có trình chọn tệp, một số Android TV) -> Pictures/YomiHub,
      // cuối cùng mới tới thư mục của app; thông báo ghi đường dẫn đầy đủ.
      Object? safError;
      try {
        final res = await FilePicker.saveFile(
          dialogTitle: dialogTitle,
          fileName: defaultName,
          bytes: bytes,
          mimeType: 'image/png',
          type: FileType.custom,
          allowedExtensions: ['png'],
        );
        if (!mounted) return;
        if (res != null) _snack(successMsg(defaultName));
        return; // null = người dùng huỷ
      } catch (e) {
        safError = e;
      }
      if (!Platform.isAndroid) throw safError;
      AppLogger.logOnce(
        'qr-saf-save',
        'QR/mã vạch: hộp thoại lưu của hệ thống lỗi ($safError) – lưu vào Pictures/YomiHub',
      );
      Directory? dir;
      try {
        final pics = Directory('/storage/emulated/0/Pictures/YomiHub');
        await pics.create(recursive: true);
        final probe = File(p.join(pics.path, '.yh_probe'));
        await probe.writeAsBytes(const [0]);
        await probe.delete();
        dir = pics;
      } catch (_) {}
      if (dir == null) {
        try {
          dir = await getExternalStorageDirectory();
        } catch (_) {}
      }
      dir ??= await getApplicationDocumentsDirectory();
      final savePath = p.join(dir.path, defaultName);
      await File(savePath).writeAsBytes(bytes);
      if (!mounted) return;
      _snack(successMsg(savePath));
    } catch (e) {
      _snack(errorMsg(e));
    }
  }

  Future<void> _shareBoundaryPng(
    GlobalKey boundaryKey,
    String filePrefix,
    BuildContext anchorContext, {
    required String renderErrMsg,
    required String convertErrMsg,
  }) async {
    try {
      final box = anchorContext.findRenderObject() as RenderBox?;
      final sharePositionOrigin = box != null
          ? box.localToGlobal(Offset.zero) & box.size
          : null;
      final bytes = await _captureBoundaryPng(
        boundaryKey,
        renderErrMsg: renderErrMsg,
        convertErrMsg: convertErrMsg,
      );
      if (bytes == null || !mounted) return;
      final fileName =
          '${filePrefix}_${DateTime.now().millisecondsSinceEpoch}.png';
      await shareOrCopy(
        ShareParams(
          files: [
            XFile.fromData(bytes, name: fileName, mimeType: 'image/png'),
          ],
          sharePositionOrigin: sharePositionOrigin,
        ),
        fallbackName: fileName,
      );
    } catch (e) {
      _snack(tr('Lỗi khi chia sẻ ảnh: {p0}', {'p0': e}));
    }
  }

  Future<void> _saveQrPng() => _savePng(
    boundaryKey: _qrBoundaryKey,
    filePrefix: 'YomiHub_QR',
    dialogTitle: tr('Lưu mã QR dưới dạng ảnh PNG'),
    renderErrMsg: tr('Không thể kết xuất hình ảnh mã QR'),
    convertErrMsg: tr('Không thể chuyển đổi mã QR thành định dạng PNG'),
    successMsg: (name) => tr('Đã lưu mã QR thành công: {p0}', {'p0': name}),
    errorMsg: (e) => tr('Lỗi khi lưu mã QR: {p0}', {'p0': e}),
  );

  Future<void> _saveBarcodePng() => _savePng(
    boundaryKey: _barcodeBoundaryKey,
    filePrefix: 'YomiHub_Barcode_${_barcodeFormat.id}',
    dialogTitle: tr('Lưu mã vạch dưới dạng ảnh PNG'),
    renderErrMsg: tr('Không thể kết xuất hình ảnh mã vạch'),
    convertErrMsg: tr('Không thể chuyển đổi mã vạch thành định dạng PNG'),
    successMsg: (name) => tr('Đã lưu mã vạch thành công: {p0}', {'p0': name}),
    errorMsg: (e) => tr('Lỗi khi lưu mã vạch: {p0}', {'p0': e}),
  );
}
