import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../utils/theme_data/color_util.dart';
import '../../../controller/auction_controller/auction_controller_v1.dart';

class AuctionFilterWidget extends StatelessWidget {
  const AuctionFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10.h),
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: lightGray),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.filter_list,
                color: primaryColor,
                size: 20.sp,
              ),
              SizedBox(width: 10.w),
              Text(
                'Filter Options',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: black131313,
                ),
              ),
              Spacer(),
              Icon(
                Icons.arrow_forward_ios,
                color: taupeGray,
                size: 16.sp,
              ),
            ],
          ),
          SizedBox(height: 15.h),
          Row(
            children: [
              Expanded(
                child: _buildFilterChip('All'),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildFilterChip('Live'),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildFilterChip('Upcoming'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return GetBuilder<AuctionControllerV1>(
      builder: (controller) {
        if (controller == null) {
          return Container(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: lightGray),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: taupeGray,
                ),
              ),
            ),
          );
        }

        // Safe access to selectedFilter
        final selectedFilterValue = controller.selectedFilter.value;
        final isSelected = selectedFilterValue == label;
        
        return GestureDetector(
          onTap: () {
            try {
              if (controller != null) {
                controller.updateFilter(label);
              }
            } catch (e) {
              print('Error updating filter: $e');
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
            decoration: BoxDecoration(
              color: isSelected ? primaryColor : Colors.transparent,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: isSelected ? primaryColor : lightGray,
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? whiteColor : taupeGray,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
} 