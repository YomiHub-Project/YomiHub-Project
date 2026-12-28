import 'package:flutter/widgets.dart';

/// 0.7.5: whether [count] tabs need a scrolling [TabBar]. On a narrow screen or
/// with large text the labels of a fixed bar were drawn over each other.
/// 150: a 15 letter label such as "Phim & Điện ảnh" plus the tab's padding.
bool yhTabsScroll(BuildContext context, int count) =>
    count > 1 &&
    MediaQuery.sizeOf(context).width / count <
        MediaQuery.textScalerOf(context).scale(150);
