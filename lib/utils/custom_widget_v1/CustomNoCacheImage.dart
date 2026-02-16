import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';

class CustomNoCacheImage extends StatelessWidget {
  final String imageUrl;
  final double height;
  final double width;
  final BoxShape shape;
  final double borderRadius;
  final BoxFit fit;

  const CustomNoCacheImage({
    Key? key,
    required this.imageUrl,
    required this.height,
    required this.width,
    this.shape = BoxShape.rectangle,
    this.borderRadius = 8.0,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      height: height,
      width: width,
      fit: fit,
      cacheWidth: width.toInt(),
      cacheHeight: height.toInt(),
      // ✅ shimmer while loading
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return _buildContainer(child);
        }
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: _buildContainer(Container(
            color: Colors.grey[300],
          )),
        );
      },
      // ✅ fallback if image fails
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            shape: shape,
            borderRadius: shape == BoxShape.rectangle
                ? BorderRadius.circular(borderRadius)
                : null,
            color: Colors.white,
          ),
          child: Image.asset(AppImages.noImg, height: width),
        );
      },
    );
  }

  Widget _buildContainer(Widget child) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? BorderRadius.circular(borderRadius)
            : null,
      ),
      clipBehavior: Clip.hardEdge,
      child: child,
    );
  }
}
