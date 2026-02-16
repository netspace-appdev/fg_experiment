import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:intl/intl.dart';


import '../../api_service/v1_service/acution_asset_detail_service.dart';
import '../../model/get_lot_numbers_detail_model/get_lot_numbers_detail_model.dart';
import 'package:flutter/material.dart';

import '../../utils/v1_helper_tools/v1_helper_tools.dart';
class AuctionAssetDetailController extends GetxController {

  Rx<GetLotNumbersDetailModel> getLotNumbersDetailModel = GetLotNumbersDetailModel().obs;
  RxBool isLoading = false.obs;
  final ScrollController horizontalScrollController = ScrollController();
  final ScrollController zoomScrollController = ScrollController();
  RxString selectedImageUrl = ''.obs;

  RxBool isTaxesInfoVisible = false.obs;
  RxBool isPriceInfoVisible = false.obs;
  DateTime endTime = DateTime.now();
  @override
  void onClose() {
    horizontalScrollController.dispose();
    zoomScrollController.dispose();
    super.onClose();
  }
  void setInitialImage(String? url) {
    if (url != null && url.isNotEmpty) {
      selectedImageUrl.value = HelperTools.getFormattedImageUrl(url);
    }
  }

  void updateSelectedImage(String? url) {
    selectedImageUrl.value = HelperTools.getFormattedImageUrl(url ?? "");
  }
  String formatBidAmount(String bidAmount) {
    double amount = double.tryParse(bidAmount) ?? 0.0;

    NumberFormat formatter = NumberFormat('#,###');

    return '\$${formatter.format(amount)}';
  }
  void getLotNumberUserDetail({
    required String currentLotNumber,
    required String auctionId,

  }) async {
 print("getLotNumberUserDetail");
 isLoading(true);
    try {
      final data = await AuctionAssetDetailService.getLotNumberUserDetailApi(
        currentLotNumber: currentLotNumber,
        auctionId: auctionId,
      );



      getLotNumbersDetailModel.value = GetLotNumbersDetailModel.fromJson(data);
      setInitialImage(getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.mainAssetUrl.toString());
      var startDate = getLotNumbersDetailModel.value.data?.auction?.startTime;
      var endData = getLotNumbersDetailModel.value.data?.auction?.endTime;
      String displayTime;
      if (getLotNumbersDetailModel.value.data?.auction?.status == 'confirmed') {
        displayTime = '$startDate';
        print('startTime 1=====>$displayTime');
      } else {
        displayTime = '$endData';
        print('endData 2=====>$displayTime');
      }
      if (displayTime != null) {
        final newEndTime = DateTime.parse('$displayTime');

        // Updating the widget state
        endTime = newEndTime;

      } else {
        print("End time is null");
      }

      isLoading(false);
    } catch (e) {
      print("Error in controller: $e");
    } finally {

      isLoading.value = false;
    }
  }

  final RxDouble zoomScale = 1.0.obs;

  void zoomIn() {
    if (zoomScale.value < 5.0) {
      zoomScale.value += 0.2;
    }
  }

  void zoomOut() {
    if (zoomScale.value > 1.0) {
      zoomScale.value -= 0.2;
    }
  }

  void resetZoom() {
    zoomScale.value = 1.0;
  }

}