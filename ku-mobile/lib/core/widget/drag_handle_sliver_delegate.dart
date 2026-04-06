import 'package:flutter/material.dart';

/// Shared drag handle for bottom sheets (DraggableScrollableSheet).
/// Parameterized by [extent] and [margin] for reuse across track_order and rider layouts.
class DragHandleSliverDelegate extends SliverPersistentHeaderDelegate {
  const DragHandleSliverDelegate({
    this.extent = 26,
    this.margin = const EdgeInsets.only(top: 12, bottom: 10),
  });

  final double extent;
  final EdgeInsets margin;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          margin: margin,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    if (oldDelegate is DragHandleSliverDelegate) {
      return extent != oldDelegate.extent || margin != oldDelegate.margin;
    }
    return true;
  }
}
