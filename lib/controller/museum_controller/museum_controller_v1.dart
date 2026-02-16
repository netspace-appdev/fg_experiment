import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:shaerylproject/api_service/v1_service/museum_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../api_service/v1_service/buy_service.dart';
import '../../model/museum_count_model/museum_count_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../buy_controller/buy_controller_v1.dart';
class MuseumControllerV1 extends GetxController {
  var isCategoryLoading = false.obs;
  Rx<MuseumCountModel> museumCountModel = MuseumCountModel().obs;
  var selectedCategoryId = 0.obs;
  BuyNowControllerV1 buyNowControllerV1 =Get.find();
  String? userId;
  String? token;
  var isMuseumLoading = false.obs;
  var isFullScreenMain = false.obs;
  late YoutubePlayerController youtubeController;

  final scrollController = ScrollController();
  final scrollController3 = ScrollController();
  var isAtTop = true.obs;

  void scrollToTop() {
    final distance = scrollController.position.pixels;
    final duration = _getDuration(distance);

    scrollController.animateTo(
      0,
      duration: duration,
      curve: Curves.easeInOutCubic, // smoother curve
    );
    isAtTop.value = true;
  }

  void scrollToBottom() {
    final distance = scrollController.position.maxScrollExtent -
        scrollController.position.pixels;
    final duration = _getDuration(distance);

    scrollController.animateTo(
      scrollController.position.maxScrollExtent,
      duration: duration,
      curve: Curves.easeInOutCubic,
    );
    isAtTop.value = false;
  }

  /// Dynamically adjust scroll duration based on distance
  Duration _getDuration(double distance) {
    // 300ms for short scroll, up to 1200ms for long scroll
    final ms = (distance / 800 * 600).clamp(300, 1200);
    return Duration(milliseconds: ms.toInt());
  }

  @override
  void onInit() {
    super.onInit();
    museumCountApi();
    print("🎥 MuseumController onInit");
    youtubeController = YoutubePlayerController.fromVideoId(
      videoId: 'bEBo8Ve14MU', // replace with your museum video ID
      autoPlay: false,
      params: const YoutubePlayerParams(
        showFullscreenButton: false,
        enableKeyboard: true,
        enableCaption: false,
        strictRelatedVideos: false,
        showControls: false,

        playsInline: false,
      ),
    );


    /// 🔥 Add fullscreen listener
    youtubeController.setFullScreenListener((isFullScreen) {
      print("inside ==>isFullScreen");
      print("isFullScreen==>${isFullScreen}");
      isFullScreenMain.value=isFullScreen;
      if (isFullScreen) {
        // When entering fullscreen → force landscape
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        // When exiting fullscreen → reset back to portrait
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
        ]);
      }
    });



    WidgetsBinding.instance.addPostFrameCallback((_) {
      buyNowControllerV1.getMuseumApi(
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
    });

    scrollController3.addListener(() {
      // if scrolled all the way to bottom
      if (scrollController3.position.pixels >=
          scrollController3.position.maxScrollExtent) {
        isAtTop.value = false;
      }
      // if scrolled all the way to top
      else if (scrollController3.position.pixels <=
          scrollController3.position.minScrollExtent) {
        isAtTop.value = true;
      }
    });


  }
  @override
  void onClose() {
    print("🛑 MuseumController onClose");
    // Reset orientation when leaving screen
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    youtubeController.pauseVideo();
    youtubeController.close();
    scrollController.dispose();
    scrollController3.dispose();
    super.onClose();
  }

  void toggleFullScreen(bool enter) {
    if (enter) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    }
  }
  /// Fetch categories
  Future<void> museumCountApi() async {
    print("museumCountApi===>");
    try {
      isCategoryLoading.value = true;

      final responseMap = await MuseumService.museumCountApi();
      final rawModel = MuseumCountModel.fromJson(responseMap);

      final rawCategories = rawModel.data ?? [];

      // Build normalized list
      final List<Datum> normalizedCategories = [
        // All
        Datum(
          categoryId: 0,
          categoryName: "All",
          assetCount: rawCategories.firstWhere((c) => c.categoryName == "All").assetCount,
        ),
        // Wrist Watches
        Datum(
          categoryId: rawCategories.firstWhere((c) => c.categoryName == "Wrist Watches").categoryId,
          categoryName: "Wrist Watches",
          assetCount: rawCategories.firstWhere((c) => c.categoryName == "Wrist Watches").assetCount,
        ),
        // Pocket Watches
        Datum(
          categoryId: rawCategories.firstWhere((c) => c.categoryName == "Pocket Watches").categoryId,
          categoryName: "Pocket Watches",
          assetCount: rawCategories.firstWhere((c) => c.categoryName == "Pocket Watches").assetCount,
        ),
        // Clocks and Artifacts (rename here 👇)
        Datum(
          categoryId: rawCategories.firstWhere((c) => c.categoryName == "Clocks and Historical Artifacts").categoryId,
          categoryName: "Clocks and Artifacts",
          assetCount: rawCategories.firstWhere((c) => c.categoryName == "Clocks and Historical Artifacts").assetCount,
        ),
      ];

      // Update observable
      museumCountModel.value = MuseumCountModel(
        message: rawModel.message,
        data: normalizedCategories,
      );



      // Default selection = All
      selectedCategoryId.value = 0;
    } catch (e) {
      print('Error occurred while fetching museum categories: $e');
      print("done");
    } finally {
      isCategoryLoading.value = false;
    }
  }

  /// Select a category
  void selectCategory(int categoryId) async{
    selectedCategoryId.value = categoryId;

    // Reset paging or list if needed
    // currentPage.value = 1;
    // detailModel.value.data?.assetList?.clear();

    // Call details API
    buyNowControllerV1.isActive.value = true;
    print("selectedCategoryId.value===>${selectedCategoryId.value}");
   await buyNowControllerV1.getMuseumApi(
     selectedCategoryId.value==0?[]: [selectedCategoryId.value],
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
    buyNowControllerV1.isActive.value = false;
  }

  // Dummy placeholders (replace with your own)
  String get formattedStartDate => "";
  String get formattedEndDate => "";
  var isSearchingController = TextEditingController();
  var isSelectedBrands = TextEditingController();

  void getDetails(
      int categoryId,
      String startDate,
      String endDate,
      String search,
      String brands,
      ) {
    print("Fetching details for category: $categoryId");
    // your API logic
  }

/*  Future<void> getBuyNowListData(
      List<int>? category,
      String sortBy,
      String orderBy,
      String buyType,
      String? minPrice,
      String? maxPrice,
      String? from,
      String? to,
      String? search,
      String? brand,
      int calledTabIndex, // new param
      ) async {
    isMuseumLoading.value=true;
    int items = isShowAll.value ? 70 : 10;

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      userId = preferences.getString("UserID") ?? '';
      token = preferences.getString("token");

      print("🚀 Calling Buy Now API...");
      final data = await BuyService.getBuyNowListDataApi(
        category: category,
        sortBy: sortBy,
        orderBy: orderBy,
        buyType: buyType,
        minPrice: minPrice,
        maxPrice: maxPrice,
        from: from,
        to: to,
        search: search,
        brand: brand,
        page: currentPage.value,
        items: items,
        token: token ?? '',
      );

      final newData = BuyNowListDataModel.fromJson(data);

      final isEmptySearchResult = (newData.data?.assetList?.isEmpty ?? true);
      print("isEmptySearchResult: $isEmptySearchResult");


      // Prevent showing old tab's data if user switched


      if (currentPage.value == 1) {
        getBuyNowListDataModel.value = newData;
      } else {
        final oldList = getBuyNowListDataModel.value.data?.assetList ?? [];
        final updatedList = [...oldList, ...?newData.data?.assetList];
        getBuyNowListDataModel.update((val) {
          val?.data?.assetList = updatedList;
        });
      }

      if ((getBuyNowListDataModel.value.data?.assetList?.length ?? 0) >=
          (getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 0)) {
        isShowAll.value = true; // All items loaded
      }

      isItemLoading.value=false;
      isActive.value=false;
    } catch (e) {
      print("❌ Error in getBuyNowListData: $e");
      isItemLoading.value=false;
    }


  }*/
}