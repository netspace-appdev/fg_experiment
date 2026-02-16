import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utils/theme_data/color_util.dart';

class AuctionEmptyStateWidget extends StatelessWidget {
  const AuctionEmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 20.h),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: lightGray),
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(30.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.gavel,
                size: 60.sp,
                color: taupeGray,
              ),
              SizedBox(height: 20.h),
              Text(
                'No auctions available',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: black131313,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10.h),
              Text(
                'Check back later for new auctions or try adjusting your filters',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: taupeGray,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 25.h),
              ElevatedButton.icon(
                onPressed: () {
                  // Refresh auctions
                },
                icon: Icon(Icons.refresh, size: 18.sp),
                label: Text(
                  'Refresh',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 