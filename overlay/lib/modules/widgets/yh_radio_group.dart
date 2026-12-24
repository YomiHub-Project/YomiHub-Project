import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// A [RadioGroup] that a TV remote can walk through.
///
/// Flutter's group selects an option as soon as an arrow key reaches it. The
/// settings dialogs close on a selection, so with a remote only the option next
/// to the current one could ever be chosen. On a TV the arrows now move the
/// focus and OK selects.
class YhRadioGroup<T> extends StatelessWidget {
  const YhRadioGroup({
    super.key,
    required this.groupValue,
    required this.onChanged,
    required this.child,
  });

  final T? groupValue;
  final ValueChanged<T?> onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: groupValue,
    onChanged: onChanged,
    child: isTv
        ? Shortcuts(
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.arrowUp):
                  DirectionalFocusIntent(TraversalDirection.up),
              SingleActivator(LogicalKeyboardKey.arrowDown):
                  DirectionalFocusIntent(TraversalDirection.down),
              SingleActivator(LogicalKeyboardKey.arrowLeft):
                  DirectionalFocusIntent(TraversalDirection.left),
              SingleActivator(LogicalKeyboardKey.arrowRight):
                  DirectionalFocusIntent(TraversalDirection.right),
            },
            // The group's own policy skips the options that are not selected.
            child: FocusTraversalGroup(child: child),
          )
        : child,
  );
}
