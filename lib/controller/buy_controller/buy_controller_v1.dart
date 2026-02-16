
import 'dart:async';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:carousel_slider/carousel_slider.dart' as carousel;
import 'package:shaerylproject/api_service/v1_service/museum_service.dart';
import 'package:shaerylproject/controller/buy_controller/buy_now_details_controller_v1.dart';
import 'package:shaerylproject/utils/v1_helper_tools/v1_helper_tools.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import '../../api_service/api_call.dart';
import '../../api_service/v1_service/buy_service.dart';
import '../../model/buy_now_list_data_model/PostEnquiryModel.dart';
import '../../model/buy_now_list_data_model/buy_now_list_data_model.dart';
import '../../model/category_list_model/category_list_model.dart';
import '../../model/get_user_museum_assets_ids_model/get_user_museum_assets_ids_model.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/theme_data/string_file.dart';
import 'package:flutter/material.dart';

import '../../view/buy_screen/modeal_data.dart';
class BuyNowControllerV1 extends GetxController {
  final carousel.CarouselSliderController carouselController = carousel.CarouselSliderController();
   Rx<PostEnquiryModel> postEnquiryModel = PostEnquiryModel().obs;
  List buyNowList = [
    StringFile.buyNow,
    StringFile.auction,
    StringFile.privateSales,
    StringFile.notFound,
  ];
  RxInt selectedBuyValue = 0.obs;
  List<Map<String, dynamic>> buyNowData = [
    {
      "image": AppImages.buyNowSlider,
      "text": StringFile.buyNow,
      "text1": StringFile.buyNoeText,
    },
    {
      "image": AppImages.buyNowImage,
      "text": StringFile.auction,
      "text1": StringFile.auctionText,
    },
    {
      "image": AppImages.buyNowImage1,
      "text": StringFile.privateSales,
      "text1": StringFile.forClientsSeeking,
    },
    {
      "image": AppImages.notFoundSlider,
      "text": StringFile.notFound,
      "text1": StringFile.weHave,
    },
  ];
  List buyNowList1 = [
    StringFile.buyNow,
    StringFile.privateSales,
    StringFile.sold,
  ];
  List buyNowList2 = [
    "buy now",
    "private sell",
    "sold",
  ];
  List filterList = [
    // StringFile.dateTitleText,
    // StringFile.estimate,
    StringFile.brands,
  ];
  RxBool isShowAll = false.obs;
  RxInt currentPage = 1.obs;
  RxInt totalItemBuyList = 10.obs;
  Rx<BuyNowListDataModel> getBuyNowListDataModel = BuyNowListDataModel().obs;

  RxString sortByString = 'listingOrder'.obs;
  RxString orderByString = 'asc'.obs;
  RxString selectedBuyNow1 = "buy now".obs;
  TextEditingController minPriceController = TextEditingController();
  TextEditingController maxPriceController = TextEditingController();
  TextEditingController isSearchingController = TextEditingController();
  TextEditingController isSelectedBrands = TextEditingController();
  TextEditingController assetNameController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController skuNumberController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController nameController1 = TextEditingController();
  TextEditingController enquiryDescriptionController = TextEditingController();

  var formattedStartDate = ''.obs;
  var formattedEndDate = ''.obs;
  final RxInt currentTabIndex = 0.obs;
  RxBool isSearching = false.obs;
  RxBool isActive = false.obs;
  RxString selectedBuyNow = StringFile.buyNow.obs;
  List<String> auctionList = [StringFile.all, StringFile.modernIndependents, StringFile.vintageAndClassic, StringFile.pocketWatches];
  RxInt selectedValue = 0.obs;
  String? userId;
  String? token;
  var isItemLoading = false.obs;
  var isShowAllLoading = false.obs;
  RxList<int> selectedCategoryId = RxList<int>();
  var isCategoryLoading = false.obs;
  var isEnquiryLoading = false.obs;
  var isFavoriteLoading = false.obs;
  var isGetInTouchLoading = false.obs;
  Rx<CategoryListModel> categoryListModel = CategoryListModel().obs;
  List<List<int>> intList=[];

 ///data open class
  final FocusNode focus = FocusNode();
  final RxBool dataValue = true.obs;
  final RxBool isDropdownOpen = false.obs;
  final RxBool isNoDataFoundClickable = false.obs;
  RxString fromWhere = 'buy'.obs;
  final List<String> brands = [
    'A. Lange & Soehne',
    'Audemars Freres',
    'Audemars Piguet',
    'Aventist',
    'Breguet',
    'Cartier',
    'Chopard',
    'Christophe Claret',
    'Daniel Roth',
    'De Bethune',
    'F.P. Journe',
    'Gerald Genta',
    'Girard-Perregaux',
    'Glashutte Original',
    'Gubelin',
    'Haas',
    'Harry Winston',
    'H. Moser & Cie',
    'International Watch Company, IWC',
    'Jaeger-LeCoultre',
    'Laurent Ferrier',
    'Longines',
    'MB&F',
    'Officine Panerai',
    'Omega',
    'Parmigiani Fleurier',
    'Patek Philippe',
    'Piaget',
    'Richard Mille',
    'Roger Dubuis',
    'Rolex',
    'Romain Gauthier',
    'Tiffany & Co.',
    'Tudor',
    'Ulysse Nardin',
    'Urwerk',
    'Vacheron Constantin',
    'Zenith',
  ];

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  GlobalKey buyNowGlobalKey = GlobalKey(); //this can lead to memory management issue, try to remove it with some alternative


  final scrollController2 = ScrollController();
  var isAtTop = true.obs;

  void scrollToTop() {
    final distance = scrollController2.position.pixels;
    final duration = _getDuration(distance);

    scrollController2.animateTo(
      0,
      duration: duration,
      curve: Curves.easeInOutCubic, // smoother curve
    );
    isAtTop.value = true;
  }

  void scrollToBottom() {
    final distance = scrollController2.position.maxScrollExtent -
        scrollController2.position.pixels;
    final duration = _getDuration(distance);

    scrollController2.animateTo(
      scrollController2.position.maxScrollExtent,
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

  final customCacheManager = CacheManager(
    Config(
      'customCacheKey',
      stalePeriod: const Duration(hours: 1),
      maxNrOfCacheObjects: 50, // Limit number of files
    ),
  );
  void clearCachedImages() {
    DefaultCacheManager().emptyCache();
  }

  Future<bool> isTokenExpired() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? tokenIssueTimeString = preferences.getString("tokenIssueTime");

    if (tokenIssueTimeString != null) {
      DateTime tokenIssueTime = DateTime.parse(tokenIssueTimeString);
      return DateTime.now().difference(tokenIssueTime).inHours >= 24;
    }
    return true;
  }

/*
  Future<void> getBuyNowListData(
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
      bool loadMore,
      bool showAll,
      ) async {
  */
/*  if(!loadMore){
      isActive.value=true;
    }

    isItemLoading.value=true;*//*


    if (!loadMore && !showAll) {
      isActive.value = true;
    } else if (loadMore) {
      isItemLoading.value = true;
    } else if (showAll) {
      isShowAllLoading.value = true;
    }
    // int items = isShowAll.value ? totalItemBuyList.value : 10;
    int items = showAll ? totalItemBuyList.value : 10;
    print("items==>${items}");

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
        print("if--->");
        getBuyNowListDataModel.value = newData;

      } else {
        print("else--->");
        final oldList = getBuyNowListDataModel.value.data?.assetList ?? [];
        final updatedList = [...oldList, ...?newData.data?.assetList];
        getBuyNowListDataModel.update((val) {
          val?.data?.assetList = updatedList;
        });
      }

      if ((getBuyNowListDataModel.value.data?.assetList?.length ?? 10) >=
          (getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 0)) {
        isShowAll.value = true; // All items loaded
      }
      if (showAll) {
        isShowAll.value = true;
      }
      totalItemBuyList.value=getBuyNowListDataModel.value.data?.pageMeta?.totalItems==0?10:getBuyNowListDataModel.value.data?.pageMeta?.totalItems??10;

      isItemLoading.value=false;
      isActive.value=false;
    } catch (e) {
      print("❌ Error in getBuyNowListData: $e");
      isItemLoading.value=false;
    }finally {
      isItemLoading.value = false;
      isActive.value = false;
      isShowAllLoading.value = false;
    }


  }
*/

  // FIXED CONTROLLER METHOD
  Future<void> getBuyNowListData(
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
      int calledTabIndex,
      bool loadMore,
      bool showAll,
      ) async {
    // Set loading states
    if (!loadMore && !showAll) {
      isActive.value = true;
    } else if (loadMore) {
      isItemLoading.value = true;
    } else if (showAll) {
      isShowAllLoading.value = true;
      // Don't reset isShowAll here, let the API response determine it
    }

    int items = showAll ? totalItemBuyList.value : 10;
    print("items==>${items}");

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

      // Handle data update
      if (currentPage.value == 1 || showAll) {
        print("Setting new data (first page or show all)");
        getBuyNowListDataModel.value = newData;
      } else {
        print("Appending data (load more)");
        final oldList = getBuyNowListDataModel.value.data?.assetList ?? [];
        final updatedList = [...oldList, ...?newData.data?.assetList];
        getBuyNowListDataModel.update((val) {
          val?.data?.assetList = updatedList;
          // Update pageMeta as well
          val?.data?.pageMeta = newData.data?.pageMeta;
        });
      }

      // Update totalItemBuyList
      totalItemBuyList.value = getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 10;

      // Determine if all items are loaded
      final currentItemCount = getBuyNowListDataModel.value.data?.assetList?.length ?? 0;
      final totalItems = getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 0;

      // Set isShowAll based on the action or item count
      if (showAll) {
        isShowAll.value = true;
        print("Show all completed - isShowAll set to true");
      } else if (currentItemCount >= totalItems && totalItems > 0) {
        isShowAll.value = true;
        print("All items loaded through pagination - isShowAll set to true");
      }

      print("Current items: $currentItemCount, Total items: $totalItems, isShowAll: ${isShowAll.value}");

    } catch (e) {
      print("❌ Error in getBuyNowListData: $e");
    } finally {
      // Reset all loading states
      isItemLoading.value = false;
      isActive.value = false;
      isShowAllLoading.value = false;
    }
  }



  ValueChanged<String> debounce(
      ValueChanged<String> func, {
        Duration duration = const Duration(milliseconds: 300),
      }) {
    Timer? timer;
    return (String value) {
      if (timer?.isActive ?? false) timer!.cancel();
      timer = Timer(duration, () => func(value));
    };
  }


  List<List<int>> convertIdListToInt(List<String> idList) {
    List<List<int>> intList = [];

    for (String ids in idList) {
      List<int> tempList = [];
      if (ids.isNotEmpty) {
        List<String> idStrings = ids.split(',');
        for (String id in idStrings) {
          int? intId = int.tryParse(id);
          if (intId != null) {
            tempList.add(intId);
          }
        }
      }
      intList.add(tempList);
    }

    return intList;
  }

  ModelData getStatusFromDataSync(List<EnquiryDetail> list) {
    List<EnquiryDetail> userList =
    list.where((e) => e.userId.toString() == userId).toList();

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

    return ModelData(value: value, onTap: onTap);
  }

  Future<void> getCategoryListData() async {
    isCategoryLoading.value = true;

    try {
      // Call service instead of writing HTTP code here
      final responseMap = await BuyService.getCategoryListApi(
        page: 1,
        items: 10,
        type: "buy",
      );

      final newData = CategoryListModel.fromJson(responseMap);

      if (newData.data?.categoryList != null && newData.data!.categoryList!.isNotEmpty) {
        categoryListModel.value = newData;


        categoryListModel.value.data!.categoryList!.forEach((ele){
          print("ele===>${ ele.id}");
        });
        List<String> idList = [
          '',
          "${categoryListModel.value.data?.categoryList?[3].id},"
          "${categoryListModel.value.data?.categoryList?[2].id}",
          "${categoryListModel.value.data?.categoryList?[1].id}",
          "${categoryListModel.value.data?.categoryList?[0].id}",
        ];
        print("idList===>${ idList.toString()}");
        intList = convertIdListToInt(idList);
        print("intList===>${ intList.toString()}");

      // isActive.value = false;

        printMyLog("Category first ID: ${newData.data!.categoryList!.first.id}");
      } else {
        printMyLog("Category list is null or empty.");
      }

    } catch (e) {
      printMyLog('Error occurred while fetching category data: $e');
    } finally {
      isCategoryLoading.value = false;
    }
  }

  void postEnquiryApi({
    required String assetId,
    required String assetName,
    required String price,
    required String userName,
    required String name,
    required String description,
    required String sku,
    bool? isBuyDetails,


  }) async {
    print("getLotNumberUserDetail");
    isEnquiryLoading(true);
    try {
      final data = await BuyService.postEnquiryApi(
        assetId: assetId,
        assetName: assetName,
        price: price,
        userName: userName,
        name: name,
        description: description,
        sku: sku,
      );


      final statusCode = data["statusCode"];
      final body = data["data"];


      //I need to check if its status code 200 and datvalue is not empty
      if (statusCode == 200 && body["data"] != null) {
        postEnquiryModel.value = PostEnquiryModel.fromJson(body);
        // ✅ Success case

        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Success'),
          description: Text('${postEnquiryModel.value.message}'),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: const BorderSide(color: Colors.green, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: Colors.green, linearMinHeight: 4.h),
          icon: const Icon(
            Icons.check_circle,
            color: Colors.green,
          ),
        );

        Get.back();
        getBuyNowListData(
          selectedCategoryId,
          sortByString.value,
          orderByString.value,
          selectedBuyNow1.value,
          minPriceController.text,
          maxPriceController.text,
          formattedStartDate.value,
          formattedEndDate.value,
          isSearchingController.text,
          isSelectedBrands.text,
          currentTabIndex.value,
          false,
          false
        );
        if(isBuyDetails!=null && isBuyDetails){
          BuyNowDetailsControllerV1 buyNowDetailsControllerV1 =Get.find();
          buyNowDetailsControllerV1.getBuyNowDetailApi(id:assetId.toString());
        }
      } else {
        // ❌ Error case
        print("messsage--->${data["message"]}");
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Error'),
          description: Text('${body["error"]?["message"] ?? "Unknown error"}}'),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: const BorderSide(color: Colors.orange, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: Colors.orange, linearMinHeight: 4.h),
          icon: const Icon(
            Icons.warning_rounded,
            color: Colors.orange,
          ),
        );
        Get.back();
        getBuyNowListData(
          selectedCategoryId,
          sortByString.value,
          orderByString.value,
          selectedBuyNow1.value,
          minPriceController.text,
          maxPriceController.text,
          formattedStartDate.value,
          formattedEndDate.value,
          isSearchingController.text,
          isSelectedBrands.text,
          currentTabIndex.value,
            false,
            false
        );
        if(isBuyDetails!=null && isBuyDetails){
          BuyNowDetailsControllerV1 buyNowDetailsControllerV1 =Get.find();
          buyNowDetailsControllerV1.getBuyNowDetailApi(id:assetId.toString());
        }
        print("Enquiry failed: ${body["error"]?["message"] ?? "Unknown error"}");
      }
      isEnquiryLoading(false);
    } catch (e) {
      print("Error in controller: $e");
    } finally {

      isEnquiryLoading.value = false;
    }
  }



/*  void favoriteApi(String assetId) async {
    isFavoriteLoading(true);

    try {
      final result = await BuyService.favoriteApi(assetId);
      final statusCode = result["statusCode"];
      final body = result["data"];

      if (statusCode == 200 && body["data"] != null) {
        final isFavorite = body["data"]["isFavorite"] == true;

        // Refresh list
        await getBuyNowListData(
          selectedCategoryId,
          sortByString.value,
          orderByString.value,
          selectedBuyNow1.value,
          minPriceController.text,
          maxPriceController.text,
          formattedStartDate.value,
          formattedEndDate.value,
          isSearchingController.text,
          isSelectedBrands.text,
          currentTabIndex.value,
        );

        // ✅ Success toast
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Success'),
          description: Text(isFavorite ? "Added to favorites" : "Removed from favorites"),
          autoCloseDuration: const Duration(seconds: 3),
          alignment: Alignment.topLeft,
          borderSide: const BorderSide(color: Colors.green, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: Colors.green, linearMinHeight: 4.h),
          icon: const Icon(Icons.check_circle, color: Colors.green),
        );
      } else {
        // ❌ Error toast
        toastification.show(
          type: ToastificationType.error,
          style: ToastificationStyle.flatColored,
          title: const Text('Error'),
          description: Text('${body["error"]?["message"] ?? "Unknown error"}'),
          autoCloseDuration: const Duration(seconds: 3),
          alignment: Alignment.topLeft,
          borderSide: const BorderSide(color: Colors.red, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: Colors.red, linearMinHeight: 4.h),
          icon: const Icon(Icons.error, color: Colors.red),
        );
      }
    } catch (e) {
      printMyLog("Error in toggleFavorite: $e");
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.flatColored,
        title: const Text('Error'),
        description: const Text("Something went wrong"),
        autoCloseDuration: const Duration(seconds: 3),
        alignment: Alignment.topLeft,
        borderSide: const BorderSide(color: Colors.red, width: 2),
        foregroundColor: mediumGray,
        backgroundColor: whiteColor,
        progressBarTheme: ProgressIndicatorThemeData(color: Colors.red, linearMinHeight: 4.h),
        icon: const Icon(Icons.error, color: Colors.red),
      );
    } finally {
      isFavoriteLoading(false);
    }
  }*/

  void scrollToTabPosition(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void toggleFavorite(String assetId) async {
    final assetList = getBuyNowListDataModel.value.data?.assetList;
    final index = assetList?.indexWhere((a) => a.id.toString() == assetId);

    if (index != null && index != -1) {
      // 🔹 1. Optimistically toggle favorite (instant UI update)
      assetList![index].isFavorite = !(assetList[index].isFavorite ?? false);
      getBuyNowListDataModel.refresh();
    }

    try {
      // 🔹 2. Auth check before API
      if (token == null || userId!.isEmpty || await isTokenExpired()) {
        // rollback optimistic update since user is not logged in
        if (index != null && index != -1) {
          assetList![index].isFavorite = !(assetList[index].isFavorite ?? false);
          getBuyNowListDataModel.refresh();
        }

        // redirect to login page
        Get.toNamed(Pages.routeLoginPage);
        return;
      }
      // 🔹 2. Call API in background
      final result = await BuyService.favoriteApi(assetId);
      final statusCode = result["statusCode"];
      final body = result["data"];

      if (statusCode != 200 || body["data"] == null) {
        // 🔹 3. Rollback if API failed
        if (index != null && index != -1) {
          assetList![index].isFavorite = !(assetList[index].isFavorite ?? false);
          getBuyNowListDataModel.refresh();
        }
        Get.snackbar(
          "Error",
          body["message"] ?? "Something went wrong!",
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          colorText: black131313,
          backgroundColor: whiteColor,
        );
      }
    } catch (e) {
      // 🔹 Rollback if exception
      if (index != null && index != -1) {
        assetList![index].isFavorite = !(assetList[index].isFavorite ?? false);
        getBuyNowListDataModel.refresh();
      }
      Get.snackbar(
        "Error",
        "Something went wrong",
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: black131313,
        backgroundColor: whiteColor,
      );
      print("Favorite API error: $e");
    }
  }

  Future<void> getInTouchApi({
    required String name,
    required String email,
    required String description,
}) async {
    // Show loader
    isGetInTouchLoading(true);
    try {
      final result = await BuyService.getInTouchApi(
        name: name,
        email: email,
        description: description,
      );



      if (result["statusCode"] == 200) {
        _showToast(
          message: result["data"]["message"] ?? "Success",
          type: ToastificationType.success,
          color: Colors.green,
        );

      } else {
        _showToast(
          message: result["data"]["message"] ?? "Error occurred",
          type: ToastificationType.error,
          color: Colors.orange,
        );
      }
      Get.back();
    } catch (e) {

      _showToast(
        message: "Something went wrong!",
        type: ToastificationType.error,
        color: Colors.orange,
      );
      Get.back();
    } finally {

      isGetInTouchLoading.value = false;
    }
  }

  void _showToast({
    required String message,
    required ToastificationType type,
    required Color color,
  }) {
    toastification.show(
      type: type,
      style: ToastificationStyle.flatColored,
      title: Text(type == ToastificationType.success ? "Success" : "Error"),
      description: Text(message),
      autoCloseDuration: const Duration(seconds: 4),
      alignment: Alignment.topLeft,
      borderSide: BorderSide(color: color, width: 2),
      foregroundColor: Colors.black87,
      backgroundColor: Colors.white,
      progressBarTheme: ProgressIndicatorThemeData(
        color: color,
        linearMinHeight: 4.h,
      ),
      icon: Icon(
        type == ToastificationType.success
            ? Icons.check_circle
            : Icons.warning_rounded,
        color: color,
      ),
    );
  }


  @override
  void onClose() {
    // TODO: implement onClose
    scrollController2.dispose();
    super.onClose();
    focus.dispose();
    super.dispose();
  }

  void clearBuyFilter(){
    minPriceController.clear();
    maxPriceController.clear();
    isSearchingController.clear();
    isSelectedBrands.clear();
    formattedStartDate.value = '';
    formattedEndDate.value = '';

    getBuyNowListData(
      selectedCategoryId,
      sortByString.value,
      orderByString.value,
      selectedBuyNow1.value,
      minPriceController.text,
      maxPriceController.text,
      formattedStartDate.value,
      formattedEndDate.value,
      isSearchingController.text,
      isSelectedBrands.text,
      currentTabIndex.value,
        false,
        false
    );
    isActive.value = true;
  }
///old working

/*
  Future<void> getMuseumApi(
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
    isItemLoading.value=true;
    int items = isShowAll.value ? 70 : 10;

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      userId = preferences.getString("UserID") ?? '';
      token = preferences.getString("token");

      print("🚀 Calling Buy Now API...");
      final data = await MuseumService.getMuseumApi(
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
      print("print here");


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


///new API
  Future<void> getMuseumApi(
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
      int calledTabIndex,
      bool loadMore,
      bool showAll,
      ) async {
    // Set loading states
    if (!loadMore && !showAll) {
      isActive.value = true;
    } else if (loadMore) {
      isItemLoading.value = true;
    } else if (showAll) {
      isShowAllLoading.value = true;
    }

    int items = showAll ? totalItemBuyList.value : 10;
    print("items==>$items");

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      userId = preferences.getString("UserID") ?? '';
      token = preferences.getString("token");

      print("🚀 Calling Museum API...");
      final data = await MuseumService.getMuseumApi(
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

      // Handle data update
      if (currentPage.value == 1 || showAll) {
        print("Setting new Museum data (first page or show all)");
        getBuyNowListDataModel.value = newData;
      } else {
        print("Appending Museum data (load more)");
        final oldList = getBuyNowListDataModel.value.data?.assetList ?? [];
        final updatedList = [...oldList, ...?newData.data?.assetList];
        getBuyNowListDataModel.update((val) {
          val?.data?.assetList = updatedList;
          val?.data?.pageMeta = newData.data?.pageMeta; // update meta
        });
      }

      // Update total items
      totalItemBuyList.value =
          getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 10;

      // Determine if all items are loaded
      final currentItemCount =
          getBuyNowListDataModel.value.data?.assetList?.length ?? 0;
      final totalItems =
          getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 0;

      if (showAll) {
        isShowAll.value = true;
        print("Show all completed - isShowAll set to true");
      } else if (currentItemCount >= totalItems && totalItems > 0) {
        isShowAll.value = true;
        print("All museum items loaded through pagination - isShowAll set to true");
      }

      print(
          "Museum items: $currentItemCount / $totalItems, isShowAll: ${isShowAll.value}");

    } catch (e) {
      print("❌ Error in getMuseumApi: $e");
    } finally {
      // Reset all loading states
      isItemLoading.value = false;
      isActive.value = false;
      isShowAllLoading.value = false;
    }
  }

}