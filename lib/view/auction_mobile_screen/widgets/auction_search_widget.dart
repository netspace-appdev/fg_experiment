import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../utils/theme_data/color_util.dart';
import '../../../controller/auction_controller/auction_controller_v1.dart';

class AuctionSearchWidget extends StatelessWidget {
  const AuctionSearchWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(25.r),
        border: Border.all(color: lightGray),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: taupeGray,
            size: 20.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: GetBuilder<AuctionControllerV1>(
              builder: (controller) {
                if (controller == null) {
                  return TextField(
                    decoration: InputDecoration(
                      hintText: 'Search auctions...',
                      hintStyle: TextStyle(
                        color: taupeGray,
                        fontSize: 14.sp,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    onChanged: (value) {
                      // Do nothing if controller is null
                    },
                  );
                }

                return TextField(
                  controller: controller.searchController,
                  decoration: InputDecoration(
                    hintText: 'Search auctions...',
                    hintStyle: TextStyle(
                      color: taupeGray,
                      fontSize: 14.sp,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                  onChanged: (value) {
                    try {
                      if (controller != null) {
                        controller.searchQuery.value = value;
                        if (value.isNotEmpty) {
                          controller.searchAuctions(value);
                        } else {
                          controller.loadAuctions(refresh: true);
                        }
                      }
                    } catch (e) {
                      print('Error in search onChanged: $e');
                    }
                  },
                );
              },
            ),
          ),
          GetBuilder<AuctionControllerV1>(
            builder: (controller) {
              if (controller == null) return const SizedBox.shrink();
              
              // Safe access to searchController
              final searchText = controller.searchController.text;
              if (searchText.isNotEmpty) {
                return IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: taupeGray,
                    size: 18.sp,
                  ),
                  onPressed: () {
                    try {
                      if (controller != null) {
                        controller.searchController.clear();
                        controller.searchQuery.value = '';
                        controller.loadAuctions(refresh: true);
                      }
                    } catch (e) {
                      print('Error clearing search: $e');
                    }
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
} 