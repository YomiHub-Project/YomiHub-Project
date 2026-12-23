import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';

/// 0.7.4: some GPUs (Mali-G72 on the Note 9) show a black video with a shader
/// and mpv logs nothing, so the app can't tell. Ask, like a display-mode
/// change does: without an answer the shader goes off again.
///
/// Returns true only when the user chose to keep it. Closes by itself when
/// [selected] is no longer [shader] (cleared or replaced elsewhere).
Future<bool> askKeepShader(
  BuildContext context, {
  required String shader,
  required ValueListenable<String> selected,
  int seconds = 10,
}) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      // The picture has to stay visible: it is what the user judges.
      barrierColor: Colors.transparent,
      builder: (_) => _KeepShaderDialog(
        shader: shader,
        selected: selected,
        seconds: seconds,
      ),
    ) ??
    false;

class _KeepShaderDialog extends StatefulWidget {
  const _KeepShaderDialog({
    required this.shader,
    required this.selected,
    required this.seconds,
  });

  final String shader;
  final ValueListenable<String> selected;
  final int seconds;

  @override
  State<_KeepShaderDialog> createState() => _KeepShaderDialogState();
}

class _KeepShaderDialogState extends State<_KeepShaderDialog> {
  late int _left = widget.seconds;
  Timer? _timer;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    widget.selected.addListener(_onSelected);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left <= 1) return _close(false);
      setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.selected.removeListener(_onSelected);
    super.dispose();
  }

  void _onSelected() {
    if (widget.selected.value != widget.shader) _close(false);
  }

  void _close(bool keep) {
    if (_closed || !mounted) return;
    _closed = true;
    _timer?.cancel();
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    if (route.isCurrent) {
      Navigator.of(context).pop(keep);
    } else {
      Navigator.of(context).removeRoute(route, keep);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    alignment: Alignment.bottomCenter,
    title: Text(widget.shader),
    content: Text(
      tr('Giữ shader này? Tự tắt sau {p0} giây.', {'p0': _left}),
    ),
    actions: [
      TextButton(onPressed: () => _close(false), child: Text(tr('Tắt'))),
      FilledButton(
        autofocus: true,
        onPressed: () => _close(true),
        child: Text(tr('Giữ nguyên')),
      ),
    ],
  );
}
