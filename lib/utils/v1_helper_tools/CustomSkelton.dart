import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import '../widgets/custom_widgets.dart';
class CustomSkeleton{
  static AuctionAssetShimmer(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),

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
          const SizedBox(height: 15),

          // Main Watch Image Area
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: shimmerBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.1,
              borderRadius: 16,
            ),
          ),
          const SizedBox(height: 15),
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
          ),

        ],
      ),
    );
  }

  // Helper shimmer builder
 static Widget shimmerBox({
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


  ///buy shimmer
  static Widget buyNowGridShimmer(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        childAspectRatio: 0.4,
      ),
      itemCount: 6, // Show 6 placeholders
      itemBuilder: (context, index) {
        return shimmerCard(context);
      },
    );
  }

  // Single shimmer card
  static Widget shimmerCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: Colors.white,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.0.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Lot No + Favourite Icon
            Row(
              children: [
                Expanded(
                  flex: 7,
                  child: shimmerBox(width: 60.w, height: 15.h),
                ),
                const Spacer(),
                shimmerBox(width: 20.w, height: 20.w, borderRadius: 50),
              ],
            ),
            verSpace(30.h),

            // Image placeholder
            shimmerBox(
              width: double.infinity,
              height: 150.h,
              borderRadius: 8,
            ),

            verSpace(30.h),

            // Some text lines
            shimmerBox(width: double.infinity, height: 15.h),
            verSpace(8.h),
            shimmerBox(width: MediaQuery.of(context).size.width * 0.4, height: 15.h),

            const Spacer(),

            // Button placeholder
            shimmerBox2(width: double.infinity, height: 40.h, borderRadius: 8),
          ],
        ),
      ),
    );
  }

  // Helper shimmer box
  static Widget shimmerBox2({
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


  static eventShimmer(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),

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

          // Main Watch Image Area
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: shimmerBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.1,
              borderRadius: 16,
            ),
          ),
          const SizedBox(height: 15),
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
          ),

        ],
      ),
    );
  }
}
