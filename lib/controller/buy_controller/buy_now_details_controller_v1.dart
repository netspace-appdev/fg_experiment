import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/api_service/v1_service/buy_service.dart';

import '../../api_service/v1_service/acution_asset_detail_service.dart';
import '../../model/buy_now_detail_model/buy_now_detail_model.dart';
import '../../model/get_lot_numbers_detail_model/get_lot_numbers_detail_model.dart';
import 'package:flutter/material.dart';

import '../../model/get_user_museum_assets_ids_model/get_user_museum_assets_ids_model.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/constants/constants.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/theme_data/string_file.dart';
import '../../utils/v1_helper_tools/v1_helper_tools.dart';
import 'buy_controller_v1.dart';
import '../../view/buy_screen/modeal_data.dart'  as md;

class BuyNowDetailsControllerV1 extends GetxController {

  Rx<BuyNowDetailModel> buyNowDetailModel = BuyNowDetailModel().obs;
  RxBool isLoading = false.obs;
  RxBool isUserMuseumAssetsLoading = false.obs;
  final ScrollController horizontalScrollController = ScrollController();
  final ScrollController zoomScrollController = ScrollController();
  RxString selectedImageUrl = ''.obs;
  BuyNowControllerV1 buyNowControllerV1 =Get.find();
  RxBool isTaxesInfoVisible = false.obs;
  RxBool isPriceInfoVisible = false.obs;
  DateTime endTime = DateTime.now();
  Rx<GetUserMuseumAssetsIdsModel> getUserMuseumAssetsIdsModel = GetUserMuseumAssetsIdsModel().obs;
  RxList<dynamic> assetIdList=[].obs;
  var currentIndex = 0.obs;
  RxString fromWhere = 'buy'.obs;
  RxBool fromWhereHome = false.obs;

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
  void getBuyNowDetailApi({
    required String id,
  }) async {
    print("getBuyNowDetailApi");
    isLoading(true);
    try {
      final data = await BuyService.getBuyNowDetailApi(id: id,);

      buyNowDetailModel.value = BuyNowDetailModel.fromJson(data);
      setInitialImage(buyNowDetailModel.value.data?.mainAssetUrl.toString());
      print("lot no-->${buyNowDetailModel.value.data?.lotNumber}");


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
  String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) => word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }
  List<Map<String, dynamic>> dataList = [
    {
      "title": StringFile.details,
    },
    {
      "title": StringFile.lotEssay,
    },
    {
      "title": StringFile.conditionReport,
    },
    {
      "title": StringFile.biography,
    },
  ];

  ///for data class
  var expandedIndex = (-1).obs; // which section is expanded
  var watchDetails = <WatchDetail>[].obs;

  Future<void> parseWatchDetails(String input) async {
    try {
      List<WatchDetail> details = [];
      List<String> genericDescriptions = [];

      RegExp regex = RegExp(r"^(\w[\w\s/]*?)\s*\t(.*)$", multiLine: true);
      List<String> lines = input.split('\n');

      for (String line in lines) {
        RegExpMatch? match = regex.firstMatch(line);

        if (match != null && match.groupCount == 2) {
          String title = match.group(1)?.trim() ?? '';
          String value = match.group(2)?.trim() ?? '';
          if (title.isNotEmpty) {
            details.add(WatchDetail(title: title, value: value));
          }
        } else if (line.trim().isNotEmpty) {
          genericDescriptions.add(line.trim());
        }
        await Future.delayed(const Duration(milliseconds: 1));
      }

      for (String description in genericDescriptions) {
        details.add(WatchDetail(value: description));
      }

      // Optional: add final paragraph
      final rawDescription = input.trim();
      final extractedParagraph = extractFinalParagraphBlock(rawDescription);
      if (extractedParagraph.isNotEmpty) {
        details.add(WatchDetail(value: extractedParagraph));
      }

      watchDetails.assignAll(details);
    } catch (e) {
      debugPrint("Error in parseWatchDetails: $e");
    }
  }

  String extractFinalParagraphBlock(String input) {
    input = input.replaceAll('\r\n', '\n');
    List<String> lines = input.split('\n');
    int startIndex = lines.indexWhere((line) => line.trim() == 'H. Moser & Cie.');
    if (startIndex == -1) return '';
    return lines.sublist(startIndex).join('\n').trim();
  }
  ///end

  Future<void> toggleFavoriteDetail(String assetId) async {
    final asset = buyNowDetailModel.value.data;
    if (asset == null) return;

    // 🔹 1. Optimistic update
    final oldValue = asset.isFavorite ?? false;
    asset.isFavorite = !oldValue;
    buyNowDetailModel.refresh();

    try {
      // 🔹 2. Auth check
      if (buyNowControllerV1.token == null ||
          buyNowControllerV1.userId!.isEmpty ||
          await buyNowControllerV1.isTokenExpired()) {
        // rollback
        asset.isFavorite = oldValue;
        buyNowDetailModel.refresh();
        Get.toNamed(Pages.routeLoginPage);
        return;
      }

      // 🔹 3. API call
      final result = await BuyService.favoriteApi(assetId);
      final statusCode = result["statusCode"];
      final body = result["data"];

      if (statusCode != 200 || body["data"] == null) {
        // rollback
        asset.isFavorite = oldValue;
        buyNowDetailModel.refresh();

        Get.snackbar(
          "Error",
          body["message"] ?? "Something went wrong!",
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          colorText: black131313,
          backgroundColor: whiteColor,
        );
      }
    } catch (e) {
      // rollback
      asset.isFavorite = oldValue;
      buyNowDetailModel.refresh();

      Get.snackbar(
        "Error",
        "Something went wrong",
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: black131313,
        backgroundColor: whiteColor,
      );
      print("Favorite API (detail) error: $e");
    }
  }

  md.ModelData getStatusFromDataSync(List<EnquiryDetail> list) {
    List<EnquiryDetail> userList =
    list.where((e) => e.userId.toString() == buyNowControllerV1.userId).toList();

    String? value;
    bool onTap = true;

    if (userList.isNotEmpty) {
      value = "Enquiry";
      onTap = false;
    }

    if (list.any((e) => e.status?.toLowerCase() == "on hold")) {
      value = "On Hold";
    }

    if (list.any((e) => e.status?.toLowerCase() == "sold")) {
      value = "sold";
    }

    if (value == null) {
      value = "Available";
    }

    return md.ModelData(value: value, onTap: onTap);
  }

  Future<void> getUserMuseumAssetsIds({
    List<int>? category,
    String? sortBy,
    String? orderBy,
    String? minPrice,
    String? maxPrice,
    String? from,
    String? to,
    String? brand,
    String? buyType,
  }) async {
    isUserMuseumAssetsLoading.value = true;
    print("getUserMuseumAssetsIds called");

    try {
      final responseMap = await BuyService.getUserMuseumAssetsIdsApi(
        category: category,
        sortBy: sortBy,
        orderBy: orderBy,
        minPrice: minPrice,
        maxPrice: maxPrice,
        from: from,
        to: to,
        brand: brand,
        buyType: buyType,
      );

      final newData = GetUserMuseumAssetsIdsModel.fromJson(responseMap);

      if (newData.data?.assetIdList != null && newData.data!.assetIdList!.isNotEmpty) {
        getUserMuseumAssetsIdsModel.value = newData;
        assetIdList.value=getUserMuseumAssetsIdsModel.value.data!.assetIdList!;
        var mainAssetId = Get.arguments["id"];
        if (mainAssetId != null) {
          setInitialId(mainAssetId);
        }

      //  print("User assetIdList ===> ${newData.data!.assetIdList}");

      } else {
        print("User Museum Asset ID list is null or empty.");
      }
    } catch (e) {
      print("Error occurred while fetching museum assets IDs: $e");
    } finally {
      isUserMuseumAssetsLoading.value = false;
    }
  }

/*  String? getPreviousId(String currentId) {
    final index = assetIdList.indexOf(currentId);
    if (index > 0) {
      print("Prev: ${assetIdList[index - 1]}");
      return assetIdList[index - 1];
    }
    return null; // no previous
  }

  /// Returns the next ID if available, otherwise null
  String? getNextId(String currentId) {
    print("currentId: ${currentId}");
    final index = assetIdList.indexOf(currentId);
    if (index != -1 && index < assetIdList.length - 1) {
      print("Next: ${assetIdList[index + 1]}");
      return assetIdList[index + 1];
    }
    return null; // no next
  }*/

  /// set initial index from the given id
  void setInitialId(String id) {
    final index = assetIdList.indexOf(id);
    if (index != -1) {
      currentIndex.value = index;
    }
  }

  String? getPreviousId() {
    if (currentIndex.value > 0) {
      currentIndex.value--;
      getBuyNowDetailApi(id: assetIdList[currentIndex.value] ?? '');
      return assetIdList[currentIndex.value];
    }
    return null;
  }

  String? getNextId() {
    print("currentIndex===>${currentIndex.value}");
    print("assetIdList===>${assetIdList.length - 1}");
    if (currentIndex.value < assetIdList.length - 1) {

      currentIndex.value++;
      getBuyNowDetailApi(id: assetIdList[currentIndex.value] ?? '');
      return assetIdList[currentIndex.value];
    }
    return null;
  }


}

class WatchDetail {
  final String? title;
  final String value;

  WatchDetail({this.title, required this.value});
}