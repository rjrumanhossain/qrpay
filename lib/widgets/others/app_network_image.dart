import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../utils/dimensions.dart';
import '../shimmer/app_shimmer.dart';

/// App-wide lazy / cached network image.
///
/// Use this instead of `Image.network`. It:
///  * caches the image on disk (via cached_network_image),
///  * shows a shimmer placeholder while loading,
///  * shows a graceful fallback icon on error.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius,
    this.shape = BoxShape.rectangle,
    this.backgroundColor,
    this.color,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double? radius;
  final BoxShape shape;
  final Color? backgroundColor;

  /// Optional tint applied to the loaded image (matches `Image.network`'s
  /// `color`, e.g. white logos drawn on a colored card). Not applied to the
  /// shimmer placeholder.
  final Color? color;

  BorderRadius? get _borderRadius => shape == BoxShape.circle
      ? null
      : BorderRadius.circular(radius ?? Dimensions.radius * 0.6);

  @override
  Widget build(BuildContext context) {
    final image = CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      color: color,
      colorBlendMode: color != null ? BlendMode.srcIn : null,
      fadeInDuration: const Duration(milliseconds: 250),
      placeholder: (context, _) => AppShimmer(
        child: ShimmerBox(
          width: width,
          height: height,
          shape: shape,
          radius: radius,
        ),
      ),
      errorWidget: (context, _, __) => Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.grey.withValues(alpha: 0.15),
          shape: shape,
          borderRadius: _borderRadius,
        ),
        child: Icon(
          Icons.broken_image_outlined,
          color: Colors.grey,
          size: (width != null && height != null)
              ? (width! < height! ? width! : height!) * 0.4
              : Dimensions.iconSizeLarge,
        ),
      ),
    );

    if (shape == BoxShape.circle) {
      return ClipOval(child: image);
    }
    return ClipRRect(
      borderRadius: _borderRadius ?? BorderRadius.zero,
      child: image,
    );
  }
}
