import 'package:flutter/material.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

class SuperListViewWidget extends StatelessWidget {
  final ScrollController? controller;
  final ScrollPhysics? physics;
  final Key? scrollKey;
  final int? itemCount;
  final bool reverse;
  final Widget? Function(BuildContext, int) itemBuilder;
  const SuperListViewWidget({
    super.key,
    this.controller,
    this.physics,
    this.scrollKey,
    required this.itemCount,
    required this.itemBuilder,
    this.reverse = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SuperListView.builder(
        key: scrollKey,
        padding: const EdgeInsets.only(top: 13),
        controller: controller,
        physics: physics,
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }
}
