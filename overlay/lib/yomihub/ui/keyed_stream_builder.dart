import 'package:flutter/widgets.dart';

/// A [StreamBuilder] that opens its stream once per [streamKey] instead of at
/// every rebuild of the parent.
///
/// The stream belongs to this widget, not to the parent: Isar's watch streams
/// can be listened to only once, so a stream kept in the parent would throw
/// when this part of the screen is removed and shown again.
class KeyedStreamBuilder<T> extends StatefulWidget {
  const KeyedStreamBuilder({
    super.key,
    required this.streamKey,
    required this.create,
    required this.builder,
    this.initialData,
  });

  final Object? streamKey;
  final Stream<T> Function() create;
  final T? Function()? initialData;
  final AsyncWidgetBuilder<T> builder;

  @override
  State<KeyedStreamBuilder<T>> createState() => _KeyedStreamBuilderState<T>();
}

class _KeyedStreamBuilderState<T> extends State<KeyedStreamBuilder<T>> {
  late Stream<T> _stream = widget.create();
  late T? _initial = widget.initialData?.call();

  @override
  void didUpdateWidget(KeyedStreamBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.streamKey == widget.streamKey) return;
    _stream = widget.create();
    _initial = widget.initialData?.call();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<T>(
    // A new key drops the rows of the previous stream at once.
    key: ValueKey(widget.streamKey),
    stream: _stream,
    initialData: _initial,
    builder: widget.builder,
  );
}
