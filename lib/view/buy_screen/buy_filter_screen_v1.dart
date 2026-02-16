import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/controller/museum_controller/museum_controller_v1.dart';
import 'package:shaerylproject/view/buy_screen/product_data_open_class_v1.dart';

import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/custom_widgets.dart';


class BuyFilterScreenV1 extends StatelessWidget {
  BuyFilterScreenV1({super.key});

  final BuyNowControllerV1 buyNowControllerV1 =Get.find();



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
            //    controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            verSpace(20.h),

            /// Top row
            Row(
              children: [
                getCustomText(
                  StringFile.filterBy,
                  23.sp,
                  black131313,
                  weight: FontWeight.w600,
                ),
                const Spacer(),
                InkWell(
                  onTap: () {

                    Get.back();

                  },
                  child: const Icon(Icons.close),
                ),
              ],
            ),

            verSpace(50.h),

            /// Dynamic filter items
            Column(
              children: List.generate(
                buyNowControllerV1.filterList.length,
                    (index) => ProductDataOpenClassV1(),
              ),
            ),

            /// Bottom buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CustomAppButton(
                  text: StringFile.reset,
                  color: backgroundColor,
                  textColor: black131313,
                  border: Border.all(color: lightBlack),
                  horizontal: 25.w,
                  buttonTapped: () {
                    buyNowControllerV1.clearBuyFilter();
                    Get.back();
                  },
                ),
                horSpace(10.w),
                CustomAppButton(
                  text: StringFile.apply,
                  color: black131313,
                  textColor: backgroundColor,
                  horizontal: 25.w,
                  buttonTapped: () {
                    Get.back();
                   // buyNowPageController.applyFilters();
                    if(    buyNowControllerV1.fromWhere.value == "museum"){
                      MuseumControllerV1 museumControllerV1=Get.find();
                       buyNowControllerV1.getMuseumApi(
                        museumControllerV1.selectedCategoryId.value==0?[]: [museumControllerV1.selectedCategoryId.value],
                        buyNowControllerV1.sortByString.value,
                        buyNowControllerV1.orderByString.value,
                        "museum",
                        buyNowControllerV1.minPriceController.text,
                        buyNowControllerV1.maxPriceController.text,
                        buyNowControllerV1.formattedStartDate.value,
                        buyNowControllerV1.formattedEndDate.value,
                        buyNowControllerV1.isSearchingController.text,
                        buyNowControllerV1.isSelectedBrands.text,
                        buyNowControllerV1.currentTabIndex.value,
                           false,
                           false
                      );
                    }else{
                      buyNowControllerV1.getBuyNowListData(
                        buyNowControllerV1.selectedCategoryId,
                        buyNowControllerV1.sortByString.value,
                        buyNowControllerV1.orderByString.value,
                        buyNowControllerV1.selectedBuyNow1.value,
                        buyNowControllerV1.minPriceController.text,
                        buyNowControllerV1.maxPriceController.text,
                        buyNowControllerV1.formattedStartDate.value,
                        buyNowControllerV1.formattedEndDate.value,
                        buyNowControllerV1.isSearchingController.text,
                        buyNowControllerV1.isSelectedBrands.text,
                        buyNowControllerV1.currentTabIndex.value,
                          false,
                          false
                      );
                    }

                    buyNowControllerV1.isActive.value = true;
                  },
                ),
              ],
            ),

            verSpace(500.h),
          ],
        ).paddingAll(16.w),
      ),
    );
  }
}
