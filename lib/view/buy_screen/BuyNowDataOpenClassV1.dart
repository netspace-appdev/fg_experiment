import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/controller/buy_controller/buy_now_details_controller_v1.dart';

import '../../utils/theme_data/color_util.dart';
import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/custom_widgets.dart';

class BuyNowDataOpenClassV1 extends StatelessWidget {
  final int index;
  final String description;
  final BuyNowDetailsControllerV1 buyNowDetailsControllerV1 = Get.put(BuyNowDetailsControllerV1());

  BuyNowDataOpenClassV1({super.key, required this.index, required this.description});

  final List<Map<String, dynamic>> dataList = [
    {"title": StringFile.details},
    {"title": StringFile.lotEssay},
    {"title": StringFile.conditionReport},
    {"title": StringFile.biography},
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isExpanded = buyNowDetailsControllerV1.expandedIndex.value == index;

      return Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.shade600, // 👈 border color
              width: 1,
            ),
          ),
        ),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                if (isExpanded) {
                  buyNowDetailsControllerV1.expandedIndex.value = -1;
                } else {
                  buyNowDetailsControllerV1.expandedIndex.value = index;
                  if (index == 0) {
                    buyNowDetailsControllerV1.parseWatchDetails(description);
                  }
                }
              },
              child: Row(
                children: [
                  getCustomText(
                    dataList[index]["title"],
                    20.sp,
                    darkGray,
                    weight: FontWeight.w400,
                  ),
                  const Spacer(),
                  Icon(
                    isExpanded ? Icons.remove : Icons.add,
                    color: darkGray,
                  ),
                ],
              ),
            ),

            if (isExpanded) ...[
              const SizedBox(height: 15),
              _buildExpandedSection(index),
              const SizedBox(height: 20),
            ]
          ],
        ),
      );
    });
  }

  Widget _buildExpandedSection(int index) {
    switch (index) {
      case 0:
      // details section
        return Obx(() {
          if (buyNowDetailsControllerV1.watchDetails.isEmpty) {
            return getCustomText(
              "Brand\nModel\nRetailed By\nReference\nMovement\nYear\nCalibre\nCase\nMaterial\nBracelet\nBuckle\nDimensions\nThickness\nLength\nWeight\nSignature\nAccessories",
              16.sp,
              black131313,
              weight: FontWeight.w400,
              height: 2.h,
            );
          }
          return Column(
            children: buyNowDetailsControllerV1.watchDetails.map((detail) {
              if (detail.title == null) {
                return getCustomText(
                  detail.value,
                  16.sp,
                  black131313,
                  weight: FontWeight.w400,
                  height: 1.6,
                ).marginOnly(top: 20.h);
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: getCustomText(
                      detail.title ?? '',
                      16.sp,
                      black131313,
                      weight: FontWeight.w400,
                    ),
                  ),
                  Expanded(
                    child: getCustomText(
                      detail.value,
                      16.sp,
                      black131313,
                      weight: FontWeight.w400,
                    ),
                  ),
                ],
              ).marginOnly(top: 10.h);
            }).toList(),
          );
        });

      case 1:
        return getCustomText(
          buyNowDetailsControllerV1.buyNowDetailModel.value.data?.lotAssay ?? '',
          14.sp,
          black131313,
        );

      case 2:
        return getCustomText(
          buyNowDetailsControllerV1.buyNowDetailModel.value.data?.conditionalReportUrl ?? '',
          14.sp,
          black131313,
        );

      case 3:
        return getCustomText(
          buyNowDetailsControllerV1.buyNowDetailModel.value.data?.biography ?? '',
          14.sp,
          black131313,
        );

      default:
        return const SizedBox();
    }
  }
}
