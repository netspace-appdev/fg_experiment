import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../controller/auction_controller/auction_asset_detail_controller.dart';
import 'package:flutter/material.dart';

import '../../../utils/v1_helper_tools/v1_helper_tools.dart';
import '../../../utils/widgets/custom_widgets.dart';
import '../../controller/buy_controller/buy_now_details_controller_v1.dart';
import '../../utils/custom_widget_v1/CustomImageWidget.dart';


class ZoomImageScreenBuyV1 extends StatelessWidget {
  final BuyNowDetailsControllerV1 buyNowDetailsControllerV1 =Get.find();

  @override
  Widget build(BuildContext context) {
    var data=buyNowDetailsControllerV1.buyNowDetailModel.value.data;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text("Preview"),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Obx(() => InteractiveViewer(
                panEnabled: true,
                minScale: 1,
                maxScale: 5,
                onInteractionUpdate: (details) {
                  buyNowDetailsControllerV1.zoomScale.value = details.scale;
                },
                child: Transform.scale(
                  scale: buyNowDetailsControllerV1.zoomScale.value,
                  child: CustomImageWidget(
                    imageUrl: HelperTools.getFormattedImageUrl(buyNowDetailsControllerV1.selectedImageUrl.value),
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height * 0.6,
                  ),
                ),
              )),
            ),
          ),

          // 🔍 Zoom Buttons
          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(Icons.remove, color: Colors.white),
                onPressed: buyNowDetailsControllerV1.zoomOut,
              ),
              Text(
                "${(buyNowDetailsControllerV1.zoomScale.value * 100).toInt()}%",
                style: TextStyle(color: Colors.white),
              ),
              IconButton(
                icon: Icon(Icons.add, color: Colors.white),
                onPressed: buyNowDetailsControllerV1.zoomIn,
              ),
            ],
          )),

          verSpace(10.h),

          // 🖼 Thumbnail strip with arrows
          Stack(
            children: [
              SizedBox(
                height: 100.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  controller: buyNowDetailsControllerV1.zoomScrollController,
                  itemCount: data?.assetMediaFileData?.length,
                  itemBuilder: (context, index) {

                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Obx((){
                        final currentUrl = HelperTools.getFormattedImageUrl(data?.assetMediaFileData?[index].filePath ?? "");
                        final isSelected = currentUrl == buyNowDetailsControllerV1.selectedImageUrl.value;
                        return InkWell(
                          onTap: () {
                            buyNowDetailsControllerV1.updateSelectedImage(data?.assetMediaFileData?[index].filePath ?? "");
                            buyNowDetailsControllerV1.resetZoom(); // reset zoom on image change
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: CustomImageWidget(
                              imageUrl: HelperTools.getFormattedImageUrl(data?.assetMediaFileData?[index].filePath ?? ""),
                              height: 100.h,
                              width: 100.w,
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
              // Left arrow
              if((data?.assetMediaFileData?.length ?? 0) >3)
                Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: InkWell(
                  onTap: () {
                    buyNowDetailsControllerV1.zoomScrollController.animateTo(
                      buyNowDetailsControllerV1.zoomScrollController.offset - 120,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.ease,
                    );
                  },
                  child: Container(
                    width: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54.withOpacity(0.7), Colors.black87.withOpacity(0.0)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
                  ),
                ),
              ),
              // Right arrow
              if((data?.assetMediaFileData?.length ?? 0) >3)
                Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: InkWell(
                  onTap: () {
                    buyNowDetailsControllerV1.zoomScrollController.animateTo(
                      buyNowDetailsControllerV1.zoomScrollController.offset + 120,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.ease,
                    );
                  },
                  child: Container(
                    width: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54.withOpacity(0.7), Colors.black87.withOpacity(0.0)],
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                      ),
                    ),
                    child: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),

          verSpace(16.h),
        ],
      ),
    );
  }
}

