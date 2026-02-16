import 'dart:convert';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:flutter/material.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/state_manager.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/model/auction_catalogue_Id_model/auction_catalogue_Id_model.dart';
import 'package:shaerylproject/model/auction_catalogue_model.dart' as auction_catalogue_model;
import 'package:shaerylproject/model/auction_catalogue_model.dart';
import 'package:shaerylproject/model/brand_name_model/brand_name_model.dart';
import 'package:shaerylproject/model/caraousals_model/caraousals_model.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;
import '../../model/auction_all_counts_model/auction_all_counts_model.dart';
import '../../model/auction_by_status_list_data_model/auction_by_status_list_data_model.dart';
import '../../model/auction_model/auction_model.dart';
import '../../model/category_list_model/category_list_model.dart';
import '../../model/get_auction_current_page_lot_number_model/get_auction_current_page_lot_number_model.dart';
import '../../view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';

class AuctionController extends GetxController {
  static AuctionController get to => Get.find();
  RxBool isActive = false.obs;
  RxBool isLotNumber = false.obs;
  RxBool isAuctionAllCounts = false.obs;
  RxBool isCategoryListData = false.obs;
  RxBool isCurrentPageLotNumber = false.obs;
  RxBool isShowAll = false.obs;
  RxBool isSearching = false.obs;
  RxBool isBrandsName = false.obs;
  List? idList;
  var auctionsList = <Auction>[].obs;
  var auctionsCatalogueList = <ListElement>[].obs;
  var auctionsCatalogueListById = <auction_catalogue_model.Row>[].obs;
  var auctionsCatalogueListByIdBackup = <auction_catalogue_model.Row>[].obs;
  var auctionsCaraousalsList = <Datum>[].obs;
  RxInt totalValue = 0.obs;
  Rx<CategoryListModel> categoryListModel = CategoryListModel().obs;
  Rx<AuctionByStatusListDataModel> detailModel = AuctionByStatusListDataModel().obs;
  Rx<AuctionCatalogueIdModel> detailAuctionCatalogueModel = AuctionCatalogueIdModel().obs;
  Rx<CaraousalsModel> caraousalsModel = CaraousalsModel().obs;
  RxBool isFavorite = false.obs;
  RxBool isCalendarDropdownOpen = false.obs; 
  RxBool isResultDropdownOpen = false.obs;
  var showCatalogueAuctionWidget = true.obs; 
  RxString selectedCategoryIdContoller = "".obs;
  RxBool isLoading = false.obs;
  
  // List<String> auctionList = [
  //   StringFile.upcoming,
  //   StringFile.allLive,
  //   StringFile.pasta
  // ];

  List<String> auctionList = [
    StringFile.calendar,
    StringFile.results,
  ];
  // List<String> auctionList = [
  //   StringFile.results,
  //    StringFile.calendar,
  // ];

  TextEditingController isSearchingController = TextEditingController();
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();
  TextEditingController minPriceController = TextEditingController();
  TextEditingController maxPriceController = TextEditingController();
  // TextEditingController isSelectedBrands = TextEditingController();
  List<String> select = [
    "upcomming",
    "live",
    "past",
  ];
  RxString selectedText = 'upcomming'.obs;
  RxString selectedCategoryId = "".obs;
  RxString selectedCalendar = ''.obs;
  // RxString selectedTab = 'upcomming'.obs;
  // RxInt selectedAuction = 0.obs;
  RxString selectedTab = 'calendar'.obs;
  RxInt selectedAuction = 0.obs;
  RxBool isCatalogueAuctionList = true.obs;
  List<String> auctionList1 = [StringFile.all, StringFile.modernIndependents, StringFile.vintageWatches, StringFile.pocketWatches];

  List<Map<String, dynamic>> fAQsAuctionBiddingList = [
    {
      "title": StringFile.beforeTheAuction,
    },
    {
      "title": StringFile.duringTheAuction,
    },
    {
      "title": StringFile.afterTheAuction,
    }
  ];

  var formattedStartDate = ''.obs;
  var formattedEndDate = ''.obs;
  List brands = [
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

  RxInt selectedValue = 0.obs;

  RxInt auctionOpen = 0.obs;
  final customerTEC = TextEditingController();
  List filterList = [
    // StringFile.dateTitleText,
    // StringFile.estimate,
    StringFile.brands,
  ];

  var selectMinPrice = 0.obs;
  @override
  void onInit() {
    super.onInit();
    resetWidget(); // Reset when screen is opened again
  }

  void toggleWidget() {
    showCatalogueAuctionWidget.value = !showCatalogueAuctionWidget.value; // Toggle value
  }

  void resetWidget() {
    showCatalogueAuctionWidget.value = true; // Always show first widget when returning
  }
  void updatePrice(int increment) {
    selectMinPrice.value += increment;
    minPriceController.text = selectMinPrice.value.toString();
    printMyLog("Updated Price: $selectMinPrice"); // Debug printMyLog
    printMyLog("Updated Price 1: ${minPriceController.text}"); // Debug printMyLog
    update();
  }

  var selectMaxPrice = 0.obs;

  void updateMaxPrice(int maxvalue) {
    selectMaxPrice.value += maxvalue;
    maxPriceController.text = selectMaxPrice.value.toString();
    printMyLog("Updated Price: $selectMaxPrice"); // Debug printMyLog
    printMyLog("Updated Price 1: ${maxPriceController.text}"); // Debug printMyLog
    update();
  }

  // final List<String> items = [];
  String? selectedLotNumValue;
  RxBool jumpToLot = false.obs;

  // RxInt itemsToFetch = 9.obs;
  RxBool favoriteData = false.obs;

  RxInt currentPage = 1.obs;
  RxBool hasMoreItems = true.obs;

  List leftBannersList = [
    AppImages.auctionLeftBanner1,
    AppImages.auctionLeftBanner2,
    AppImages.auctionLeftBanner3,
  ];
  List rightBannersList = [
    AppImages.auctionRightBanner1,
    AppImages.auctionRightBanner2,
    AppImages.auctionRightBanner3,
  ];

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

  List<RxBool>? selectFaq;
  GlobalKey getNotifiedGlobalKey = GlobalKey();

  List<Map<String, dynamic>> clientTestimonials = [
    {
      'image': AppImages.clientTestimonialImage,
      'text': StringFile.everyoneWho,
    },
    {
      'image': AppImages.clientTestimonialImage,
      'text': StringFile.canNotBelieve,
    },
    {
      'image': AppImages.sliderImage,
      'text': StringFile.noWhereElse,
    },
    {
      'image': AppImages.sliderImage,
      'text': StringFile.excellentAuction,
    },
    {
      'image': AppImages.sliderImage,
      'text': StringFile.anExcellentDestination,
    },
  ];
  PageController clientPageController = PageController();
  int clientCurrentPage = 0;

  GlobalKey getLiveAuctionKey = GlobalKey();

  final selectLotNumber = ''.obs;
  final selectedLotNumberIndex = (-1).obs;

  Rx<AuctionModel> auctionModel = AuctionModel().obs;
  // Rx<AuctionCatalogueModel> auctionCatalogueModel = AuctionCatalogueModel().obs;

  Rx<AuctionAllCountsModel> auctionAllCountsModel = AuctionAllCountsModel().obs;

  Rx<GetAuctionCurrentPageLotNumberModel> currentPageLotNumberModel = GetAuctionCurrentPageLotNumberModel().obs;

  Future<void> getAuctionData(String? auctionStatus, String? categoryId, String? searchBrand,
      // String? minPrice,
      // String? maxPrice,
      // String? from,
      // String? to,
      // String? brandName,
      // String? brandName,
      {bool fromTap = false}) async {
    isActive.value = true;
    if (fromTap) {
      auctionsList = <Auction>[].obs;
    }
    SharedPreferences preferences = await SharedPreferences.getInstance();
    int items = isShowAll.value ? 1000 : 9;

    try {
      // Build map with null safety checks
      var map = {
        if (categoryId != null && categoryId.isNotEmpty) "categoryId": categoryId,
        "includeNullBids": false,
        // if (minPrice != null && minPrice.isNotEmpty) "minPrice": minPrice,
        // if (maxPrice != null && maxPrice.isNotEmpty) "maxPrice": maxPrice,
        // if (from != null && from.isNotEmpty) "from": from,
        // if (to != null && to.isNotEmpty) "to": to,
        // if (brandName != null && brandName.isNotEmpty) "brandName": brandName,
        // if (brand != null && brand.isNotEmpty) "brand": brand,
      };

      // Build URL safely
      var url = "$baseUri/auction/by-status/?page=${currentPage.value}&items=$items&auctionStatus=$auctionStatus&searchBrand=$searchBrand&filter=${jsonEncode(map)}";

      // Send HTTP request
      var response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      // Logging
      printMyLog("url 1=====$url");
      printMyLog("Response Status Code=1: ${response.statusCode}");
      printMyLog("Response Body:  ${response.body}");

      // Check response status
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        var newData = AuctionByStatusListDataModel.fromJson(data);

        // Safely check if data exists
        if (newData.data != null && newData.data!.auctions != null && newData.data!.auctions!.isNotEmpty) {
          // Handle page logic
          if (currentPage.value == 1) {
            auctionsList.value = newData.data!.auctions!;
          } else {
            auctionsList.addAll(newData.data!.auctions!);
          }

          isActive.value = true;
          printMyLog("totalItems===>${newData.data!.pageMeta?.totalItems}");
          printMyLog("auctionsList===>${auctionsList.length}");
          // Update show all flag if all items are loaded

          printMyLog("auctionsList length: ${auctionsList.length}");
          printMyLog("totalItems: ${newData.data?.pageMeta?.totalItems}");
          totalValue.value = newData.data?.pageMeta?.totalItems ?? 0;

          if (auctionsList.length >= (newData.data?.pageMeta?.totalItems ?? 0)) {
            isShowAll.value = true; // All items loaded
          } else {
            isShowAll.value = false;
          }
          update();

          isActive.value = false;
        } else {
          printMyLog("Auctions data is null, empty, or no data present in auctions list.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    } finally {
      isActive.value = false;
    }

    // Log the first data ID if the list is not empty
    if (auctionsList.isNotEmpty) {
      printMyLog("First Data ID: ${auctionsList.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Future<void> getAuctionCatalogueData({bool fromTap = false}) async {
    isActive.value = true;
    if (fromTap) {
      // auctionsList = <Auction>[].obs;
      auctionsCatalogueList = <ListElement>[].obs;
    }
    SharedPreferences preferences = await SharedPreferences.getInstance();
    // int items = isShowAll.value ? 1000 : 9;
    int items = isShowAll.value ? 1000 : 400;

    try {
      /*
      Response Body: {"error":{"code":412,"type":"Precondition Failed","message":"\"auctionStatus\" is required",
      "data":{"message":"\"auctionStatus\" is required","path":["auctionStatus"],"type":"any.required","context":{"label":"auctionStatus","key":"auctionStatus"}}}}
      */

      // var url = "$baseUri/auctionCatalogue?page=${currentPage.value}&items=$items";
      var url = "$baseUri/auctionCatalogue?page=${currentPage.value}&items=$items";

      // Send HTTP request
      var response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      // Logging
      // printMyLog("url 1=====$url");
      // printMyLog("Response Status Code=1: ${response.statusCode}");
      // printMyLog("Response Body: ${response.body}");

      // 214
      printMyLog("Ram .... url:$url");
      printMyLog("Ram .... Response Status Code=1: ${response.statusCode}");
      printMyLog("Ram .... Response Body: ${response.body}");

      // Check response status
      if (response.statusCode == 200) {
        // final data = json.decode(response.body);
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        printMyLog("Ram .... jsonData $jsonData");

        var newData = AuctionCatalogueIdModel.fromJson(jsonData);

        printMyLog("Ram .... newData $newData");

        // // Safely check if data exists
        // if (newData.data != null &&
        //     newData.data!.auctions != null &&
        //     newData.data!.auctions!.isNotEmpty) {
        //   // Handle page logic
        //   if (currentPage.value == 1) {
        //     auctionsList.value = newData.data!.auctions!;
        //   } else {
        // auctionsList.addAll(newData.data!.auctions!);
        //   }

        // Safely check if data exists
        if (newData.data != null && newData.data!.list!.isNotEmpty) {
          // Handle page logic
          if (currentPage.value == 1) {
            auctionsCatalogueList.value = newData.data!.list!;
          } else {
            auctionsCatalogueList.addAll(newData.data!.list!);
          }

          isActive.value = true;
          printMyLog("Ram .... auctionsCatalogueList${auctionsCatalogueList.length}");

          // Update show all flag if all items are loaded

          printMyLog("auctionsCatalogueList length: ${auctionsCatalogueList.length}");
          printMyLog("Ram .... totalItems: ${newData.data?.pageMeta?.totalItems}");
          // totalValue.value = newData.data?.pageMeta?.totalItems ?? 0;
          // printMyLog("Ram .... totalValue.value: ${totalValue.value}");
          // if (auctionsList.length >= (newData.data?.pageMeta?.totalItems ?? 0)) {
          //   isShowAll.value = true; // All items loaded
          // } else {
          //   isShowAll.value = false;
          // }

          update();

          isActive.value = false;
        } else {
          printMyLog("Auctions data is null, empty, or no data present in auctions list.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    } finally {
      isActive.value = false;
    }

    // Log the first data ID if the list is not empty
    if (auctionsCatalogueList.isNotEmpty) {
      printMyLog("First Data ID: ${auctionsCatalogueList.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Future<void> getAuctionCatalogueDataById({int? id, String? categoryId, String? searchBrand, bool fromTap = false, bool loadMore = false, bool showAll = false, bool fetchSameCount = false, }) async {
    isActive.value = true;
    if (fromTap) {
      auctionsCatalogueListById = <auction_catalogue_model.Row>[].obs;
    }
    // Determine item count based on flags
    // int items;
  
    // print( "fetchSameCount: $fetchSameCount, auctionsCatalogueListByIdBackup.length: ${auctionsCatalogueListByIdBackup.length}");
    // if (fetchSameCount) {
    //   // Fetch same number of items as currently in the list
    //   items = auctionsCatalogueListByIdBackup.length;
    // } else if (isShowAll.value) {
    //   items = 1000; // Fetch all items (existing behavior)
    // } else {
    //   items = 9; // Default pagination (existing behavior)
    // }
  // Reset logic
  if (fromTap || !loadMore) {
    auctionsCatalogueListById = <auction_catalogue_model.Row>[].obs;
    currentPage.value = 1;
    isShowAll.value = showAll; 
  }
    SharedPreferences preferences = await SharedPreferences.getInstance();
    // int items = isShowAll.value ? 1000 : 9;
      int items = isShowAll.value ? 1000 : 10;
    
    try {
      var map = {
        if (categoryId != null && categoryId.isNotEmpty) "categoryId": categoryId,
        "includeNullBids": false,
      };

      var url = "$baseUri/auctionCatalogue/$id/assets?page=${currentPage.value}&items=$items&searchBrand=$searchBrand&filter=${jsonEncode(map)}";
    
      var response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );
      printMyLog("Ram getAuctionCatalogueDataById.... url:$url");
      printMyLog("Ram getAuctionCatalogueDataById.... Response Status Code=1: ${response.statusCode}");
      printMyLog("Ram getAuctionCatalogueDataById.... Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        var newData = AuctionCatalogueModel.fromJson(data);

        if (newData.data != null && newData.data!.rows != null && newData.data!.rows!.isNotEmpty) {
          // Handle page logic
          if (currentPage.value == 1) {
            auctionsCatalogueListById.value = newData.data!.rows!;
          } else {
            auctionsCatalogueListById.addAll(newData.data!.rows!);
           
            print('auctionsCatalogueListById length: ${auctionsCatalogueListById.length}');
          }
          isActive.value = true;
          printMyLog("Siya Ram totalItems===>${newData.data!.count}");

          totalValue.value = newData.data!.count!;
          if (auctionsCatalogueListById.length >= totalValue.value) {
            isShowAll.value = true; // All items loaded
          } else {
            isShowAll.value = false;
          }

          update();

          isActive.value = false;
        } else {
          printMyLog("Auctions data is null, empty, or no data present in auctions list.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }

      // if (response.statusCode == 200) {
      //   final data = json.decode(response.body);
      //   var newData = AuctionCatalogueModel.fromJson(data);

      //   if (newData.data?.rows?.isNotEmpty ?? false) {
      //     if (currentPage.value == 1) {
      //       auctionsCatalogueListById.value = newData.data!.rows!;
      //     } else {
      //       auctionsCatalogueListById.addAll(newData.data!.rows!);
      //     }
      //     print("auctionsCatalogueListById length: ${auctionsCatalogueListById.length}");
      //   } else {
      //     print("Auctions data is null or empty.");
      //   }
      // } else {
      //   print('Failed to load data: ${response.statusCode}');
      // }
    } catch (e) {
      printMyLog('Error occurred: $e');
    } finally {
      isActive.value = false;
    }

    // Log the first data ID if the list is not empty
    if (auctionsList.isNotEmpty) {
      printMyLog("First Data ID: ${auctionsList.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }
  
 
  Future<void> getAuctionCaraousalsData() async {
    isActive.value = true;
   
    SharedPreferences preferences = await SharedPreferences.getInstance();
    
    try {
      var url = "$baseUri/caraousal/public?type=auction";
      var response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );
      print('Ram ....getAuctionCaraousalsData ${response.body}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        var newData = CaraousalsModel.fromJson(data);

        if (newData.data != null ) {
          auctionsCaraousalsList.value = newData.data!;
          isActive.value = true;
          if (auctionsList.length >= totalValue.value) {
            isShowAll.value = true; // All items loaded
          } else {
            isShowAll.value = false;
          }
          update();
          isActive.value = false;
        } else {
          printMyLog("Auctions data is null, empty, or no data present in auctions list.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }

    } catch (e) {
      printMyLog('Error occurred: $e');
    } finally {
      isActive.value = false;
    }

  }


  Future<void> getCategoryListData() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();

    try {
      var response = await http.get(
        Uri.parse("$baseUri/category?page=1&items=10&filter=${jsonEncode({"type": "buy"})}"),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        categoryListModel.value = CategoryListModel.fromJson(data);
        isCategoryListData.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (categoryListModel.value.data!.categoryList != null && categoryListModel.value.data!.categoryList!.isNotEmpty) {
      printMyLog("categoryListModel First Data ID: ${categoryListModel.value.data!.categoryList!.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Future<void> getAuctionAllCountsCall(String? searchBrandName) async {
    try {
      var uri = "$baseUri/auction/all/counts?searchBrand=$searchBrandName";

      var response = await http.get(
        Uri.parse(uri),
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url 1 : $uri");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        auctionAllCountsModel.value = AuctionAllCountsModel.fromJson(data);
        isAuctionAllCounts.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (auctionAllCountsModel.value.data != null) {
      printMyLog("count List : ${auctionAllCountsModel.value.data?.pastCount}");
    } else {
      printMyLog("count model or data is null or empty");
    }
  }

  Future<void> getCurrentPageLotNumberCall(String? auctionID, String? currentLotNo, String? id) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    try {
      var uri = "$baseUri/auction/current/page/lotNumber?auctionID=$auctionID&currentLotNo=$currentLotNo";
      var response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url: $uri");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        currentPageLotNumberModel.value = GetAuctionCurrentPageLotNumberModel.fromJson(data);
        isCurrentPageLotNumber.value = false;

        if (AuctionController.to.currentPageLotNumberModel.value.data != null) {
          // Navigate to ProductPageMobileRegister
          Get.to(
            () => ProductPageMobileRegister(
              id: id,
              auctionId: auctionID,
              currentLotNumber: currentLotNo,
            ),
          );
        } else {
          printMyLog("LotNumber model or data is null or empty");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (AuctionController.to.currentPageLotNumberModel.value.data != null) {
      printMyLog("LotNumber : ${AuctionController.to.currentPageLotNumberModel.value.data?.pageMeta?.previous}");
    } else {
      printMyLog("LotNumber model or data is null or empty");
    }
  }

  Future<void> getAuctionLotNumberCall(String? auctionStatus) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    try {
      var response = await http.get(
        Uri.parse("$baseUri/auction/by-status/lotNumber?auctionStatus=$auctionStatus"),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url: $baseUri/auction/by-status/lotNumber?auctionStatus=$auctionStatus");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        AuctionController.to.auctionModel.value = AuctionModel.fromJson(data);
        AuctionController.to.auctionModel.value.data?.sort((a, b) {
          final lotA = int.tryParse(a.lotNumber ?? '') ?? double.infinity.toInt();
          final lotB = int.tryParse(b.lotNumber ?? '') ?? double.infinity.toInt();
          return lotA.compareTo(lotB);
        });
        isLotNumber.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (AuctionController.to.auctionModel.value.data != null && AuctionController.to.auctionModel.value.data!.isNotEmpty) {
      printMyLog("categoryListModel First Data ID 1: ${AuctionController.to.auctionModel.value.data!.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Rx<BrandNameModel> brandNameModel = BrandNameModel().obs;
  Future<void> getBrandName() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    try {
      var response = await http.get(
        Uri.parse("$baseUri/brand"),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url: $baseUri/brand");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        brandNameModel.value = BrandNameModel.fromJson(data);

        isBrandsName.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (brandNameModel.value.data != null && brandNameModel.value.data!.brands!.isNotEmpty) {
      printMyLog("brands list: ${brandNameModel.value.data!.brands}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }
}
