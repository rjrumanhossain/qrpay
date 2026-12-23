import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../utils/dimensions.dart';

/// A single, app-wide shimmer design so every loading skeleton looks identical.
///
/// Wrap any skeleton layout (grey boxes) with [AppShimmer]; it applies the
/// shared base/highlight colors and adapts to light/dark theme.
///
/// Building blocks:
///  * [ShimmerBox]        – a single rounded grey block (image / avatar / text).
///  * [ShimmerLoadingList] – a ready-made vertical list skeleton.
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color base = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final Color highlight = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: child,
    );
  }
}

/// A single grey placeholder block. Must be rendered inside an [AppShimmer]
/// (or a [Shimmer]) to animate; on its own it is just a static grey box, which
/// is exactly what is used as a [CachedNetworkImage] placeholder.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.radius,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double? height;
  final double? radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : BorderRadius.circular(radius ?? Dimensions.radius * 0.6),
      ),
    );
  }
}

/// A generic vertical list skeleton (leading circle + two text lines + trailing
/// block), useful anywhere a list is loading (transactions, notifications,
/// recipients, logs...).
class ShimmerLoadingList extends StatelessWidget {
  const ShimmerLoadingList({
    super.key,
    this.itemCount = 6,
    this.padding,
  });

  final int itemCount;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: padding ??
            EdgeInsets.symmetric(
              horizontal: Dimensions.paddingHorizontalSize,
              vertical: Dimensions.paddingVerticalSize,
            ),
        itemCount: itemCount,
        separatorBuilder: (_, __) =>
            SizedBox(height: Dimensions.heightSize * 0.9),
        itemBuilder: (_, __) => Row(
          children: [
            ShimmerBox(
              width: Dimensions.widthSize * 4,
              height: Dimensions.widthSize * 4,
              shape: BoxShape.circle,
            ),
            SizedBox(width: Dimensions.widthSize),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(
                    width: double.infinity,
                    height: Dimensions.heightSize * 1.2,
                  ),
                  SizedBox(height: Dimensions.heightSize * 0.6),
                  ShimmerBox(
                    width: Dimensions.widthSize * 12,
                    height: Dimensions.heightSize,
                  ),
                ],
              ),
            ),
            SizedBox(width: Dimensions.widthSize),
            ShimmerBox(
              width: Dimensions.widthSize * 8,
              height: Dimensions.heightSize * 1.4,
            ),
          ],
        ),
      ),
    );
  }
}
