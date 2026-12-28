import 'package:flutter/material.dart';

/// 0.7.5: the main button of a list screen, in a strip of its own under the
/// list. As a floating button it lay on top of the switches, menu and delete
/// buttons of the last visible rows. Use as `Scaffold.bottomNavigationBar`.
class YhBottomAction extends StatelessWidget {
  const YhBottomAction({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        heightFactor: 1,
        child: child,
      ),
    ),
  );
}
