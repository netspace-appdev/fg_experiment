import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/controller/auction_controller/auction_open_class_controller_v1.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/widgets/custom_widgets.dart';

class AuctionOpenClassV1 extends StatelessWidget {
  final int index;

  const AuctionOpenClassV1({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final AuctionOpenClassControllerV1 controller = Get.put(AuctionOpenClassControllerV1());
    
    return Column(
      children: [
        InkWell(
          onTap: () {
            // Toggle the FAQ selection using the dedicated controller
            controller.toggleFaqSelection(index);
          },
          child: Column(
            children: [
              Row(
                children: [
                  getCustomText(
                    "${controller.fAQsAuctionBiddingList[index]["title"]}", 
                    20.sp, 
                    darkGray, 
                    weight: FontWeight.w400
                  ),
                  const Spacer(),
                  Obx(() => Icon(
                    controller.selectFaq![index].value ? Icons.remove : Icons.add,
                    color: darkGray,
                  )),
                ],
              ),
              commonContainer(),
              Obx(() => controller.selectFaq![index].value
                  ? Padding(
                      padding: const EdgeInsets.only(top: 15.0),
                      child: getCustomText(
                        controller.getFaqContent(index),
                        14.sp,
                        black131313,
                        weight: FontWeight.w400,
                      ),
                    )
                  : const SizedBox()),
              verSpace(20.h),
            ],
          ),
        ),
      ],
    );
  }
}
