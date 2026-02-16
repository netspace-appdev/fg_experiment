import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class AuctionAssetShimmerScreen extends StatelessWidget {
  const AuctionAssetShimmerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50], // match background in screenshot
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),

          // Top Row: Back Button + Lot No + Navigation Arrows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                shimmerBox(width: 50, height: 36, borderRadius: 8),
                const Spacer(),
                shimmerBox(width: 100, height: 24, borderRadius: 8),
                const Spacer(),
                shimmerBox(width: 50, height: 36, borderRadius: 8),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Main Watch Image Area
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: shimmerBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.4,
              borderRadius: 16,
            ),
          ),
          const SizedBox(height: 16),

          // 3 thumbnails below the main image
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(3, (index) {
                return shimmerBox(
                  width: MediaQuery.of(context).size.width / 3.6,
                  height: 100,
                  borderRadius: 12,
                );
              }),
            ),
          ),
          const Spacer(),

          // Bottom Black Footer Bar
          Container(
            width: double.infinity,
            height: 80,
            color: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                shimmerBox(width: 80, height: 20, base: Colors.grey[800]!, highlight: Colors.grey[700]!),
                shimmerBox(width: 80, height: 20, base: Colors.grey[800]!, highlight: Colors.grey[700]!),
              ],
            ),
          )
        ],
      ),
    );
  }

  // Helper shimmer builder
  Widget shimmerBox({
    required double width,
    required double height,
    double borderRadius = 12,
    Color? base,
    Color? highlight,
  }) {
    return Shimmer.fromColors(
      baseColor: base ?? Colors.grey[300]!,
      highlightColor: highlight ?? Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}