import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/model/Get_auction_highlight_list_model/get_auction_highlight_list_model.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import '../../model/dashboard_counts_model/dashboard_counts_model.dart';
import '../../model/get_all_favorite_model/get_all_favorite_model.dart' as FavModel;
import '../../model/get_auction_dashboard_count_model/get_auction_dashboard_count_model.dart';
import '../../model/my_auction_model/my_auction_model.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;
import '../../utils/widgets/custom_widgets.dart';

class MyDashboardController extends GetxController {
  // static MyDashboardController get to => Get.find();
  static MyDashboardController get to => Get.put(MyDashboardController()); ///pancode

  Rx<FavModel.GetAllFavoriteModel> getAllFavoriteModel = FavModel.GetAllFavoriteModel().obs;

  Rx<GetAuctionHighlightListModel> getAuctionHighlightListModel = GetAuctionHighlightListModel().obs;
  Rx<DashboardCountsModel> dashboardCountsModel = DashboardCountsModel().obs;
  Rx<MyAuctionModel> myAuctionModel = MyAuctionModel().obs;
  List<Map<String, dynamic>> dashboard = [
    {
      // "image": AppImages.liveAuctions,
      "image": AppImages.iconDashImage,
      "text": StringFile.liveAuctions,
      "text1": "3",
    },
    {
      // "image": AppImages.myFractions,
      "image": AppImages.fractionImage,
      "text": StringFile.myFractions,
      "text1": "0",
    },
    {
      // "image": AppImages.myWatchVault,
      "image": AppImages.vaultImage,
      "text": StringFile.myWatchVault,
      "text1": "0",
    },
    {
      // "image": AppImages.myNFTs,
      "image": AppImages.nftsImage,
      "text": StringFile.myNFTs,
      "text1": "1",
    },
  ];

  RxInt selected = 0.obs;
  RxString selectedText = ''.obs;
  var selectedTotalItems = '0'.obs;

  List<String> auctionList = [
    'All',
    'Ongoing',
    'Won',
    'Closed',
  ];
  List<String> auctionSelectList = [
    '',
    'live',
    'bids',
    'past',
  ];

  RxBool isActive = false.obs;

  List hoverList = [
    'On-going auctions that I am approved to bid in.',
    'Ownership of your fractionalized watch assets.',
    'Storage of your assets in our vaults and safety deposit boxes.',
    'Proof of ownership for your digitized watches.',
  ];

  ///pancode
  RxList<FavModel.FavoriteList> favoriteList = <FavModel.FavoriteList>[].obs;

  RxInt currentPage = 1.obs;
  final int itemsPerPage = 10;
  RxBool isLoadingMore = false.obs;
  RxBool hasMoreData = true.obs;

  String formatBidAmount(String? bidAmount) {
    // Check if the bidAmount is null or empty
    if (bidAmount == null || bidAmount.isEmpty) {
      return '\$0';
    }

    double amount = double.tryParse(bidAmount) ?? 0.0;

    // Return "On Request" if amount is 0 (indicating a null or invalid amount)
    if (amount == 0.0) {
      return '\$0';
    }

    NumberFormat formatter = NumberFormat('#,###');

    return '\$${formatter.format(amount)}';
  }

  //------------------api call-----------------

  Future<void> getAuctionHighlightList() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    if (token == null) {
      printMyLog('Token is null. Cannot proceed with the API call.');
      return; // or handle accordingly
    }
    try {
      var response = await http.get(
        Uri.parse("$baseUri/auction/highlight?page=1&items=1000"),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url 1 : $baseUri/auction/highlight?page=1&items=1000");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null && data['data']['auctions'] != null) {
          MyDashboardController.to.getAuctionHighlightListModel.value = GetAuctionHighlightListModel.fromJson(data);
          isActive.value = false;
        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (getAuctionHighlightListModel.value.data?.auctions != null && getAuctionHighlightListModel.value.data!.auctions!.isNotEmpty) {
      printMyLog("First Data ID ====> ${getAuctionHighlightListModel.value.data?.auctions?.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Future<void> getDashboardCounts() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    if (token == null) {
      printMyLog('Token is null. Cannot proceed with the API call.');
      return; // or handle accordingly
    }
    try {
      var response = await http.get(
        Uri.parse("$baseUri/dashboard/counts"),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url 3: $baseUri/dashboard/counts ");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null) {
          MyDashboardController.to.dashboardCountsModel.value = DashboardCountsModel.fromJson(data);
          isActive.value = false;
        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (MyDashboardController.to.dashboardCountsModel.value.data != null) {
      printMyLog("First Data ID: ${MyDashboardController.to.dashboardCountsModel.value.data!.liveAuctionCount}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

/*  Future<void> getAllFavoriteCall() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    if (token == null) {
      printMyLog('Token is null. Cannot proceed with the API call.');
      return; // or handle accordingly
    }
    try {
      var response = await http.get(
        Uri.parse("$baseUri/favorite?page=1&items=10"),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url: $baseUri/favorite?page=1&items=1000");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null && data['data']['favoriteList'] != null) {
          MyDashboardController.to.getAllFavoriteModel.value = FavModel.GetAllFavoriteModel.fromJson(data);
          isActive.value = false;
        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList != null && MyDashboardController.to.getAllFavoriteModel.value.data!.favoriteList!.isNotEmpty) {
      printMyLog("First Data ID: ${MyDashboardController.to.getAllFavoriteModel.value.data!.favoriteList?.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }*/

  ///pancode


  Future<void> getAllFavoriteCall({bool isLoadMore = false}) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    print("token ---> $token");

    if (token == null) return;

    if (!isLoadMore) {
      currentPage.value = 1;
      hasMoreData.value = true;
      isActive.value = true; // show loading spinner initially
    }

    try {
      isLoadingMore.value = true;

      final response = await http.get(
        Uri.parse("$baseUri/favorite?page=${currentPage.value}&items=$itemsPerPage"),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      printMyLog("GET favorites page: ${currentPage.value}");
      printMyLog("response.body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final newModel = FavModel.GetAllFavoriteModel.fromJson(data);
        final newList = newModel.data?.favoriteList ?? [];

        if (isLoadMore) {
          final currentModel = getAllFavoriteModel.value;
          final currentList = currentModel.data?.favoriteList ?? [];

          currentList.addAll(newList);

          final updatedModel = FavModel.GetAllFavoriteModel(

            message: currentModel.message,
            data: FavModel.Data(
              favoriteList: currentList,
            ),
          );

          getAllFavoriteModel.value = updatedModel; // ✅ Force UI update
        } else {
          getAllFavoriteModel.value = newModel;
        }

        if (newList.length < itemsPerPage) {
          hasMoreData.value = false; // No more data available
        } else {
          currentPage.value += 1; // Prepare next page
        }
      } else {
        hasMoreData.value = false;
      }
    } catch (e) {
      printMyLog("Exception during getAllFavoriteCall: $e");
    } finally {
      isLoadingMore.value = false;
      isActive.value = false; // ✅ Hide loading spinner
    }
  }

  Future<void> getMyAuctionViewAllList(String? type) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    if (token == null) {
      printMyLog('Token is null. Cannot proceed with the API call.');
      return; // or handle accordingly
    }
    try {
      final url = type!.isEmpty ? Uri.parse("$baseUri/auction/my?page=1&items=1000") : Uri.parse("$baseUri/auction/my/$type?page=1&items=1000");

      var response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url: $url");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null && data['data']['auctions'] != null) {
          MyDashboardController.to.myAuctionModel.value = MyAuctionModel.fromJson(data);
          isActive.value = false;
        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (MyDashboardController.to.myAuctionModel.value.data?.auctions != null && MyDashboardController.to.myAuctionModel.value.data!.auctions!.isNotEmpty) {
      printMyLog("First Data ID ====> ${MyDashboardController.to.myAuctionModel.value.data?.auctions?.first.id}");
      printMyLog("length ====> ${MyDashboardController.to.myAuctionModel.value.data?.auctions?.length}");
      printMyLog("total Items ====> ${MyDashboardController.to.myAuctionModel.value.data?.pageMeta?.totalItems}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Rx<GetAuctionDashboardCountModel> getAuctionDashboardCountModel = GetAuctionDashboardCountModel().obs;
  RxBool isMyAuctionDashboardCount = false.obs;
  Future<void> myAuctionDashboardCount() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    if (token == null) {
      printMyLog('Token is null. Cannot proceed with the API call.');
      return; // or handle accordingly
    }
    try {
      var uri = "$baseUri/auction/my/dashboard/count";
      var response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url 4 : $uri");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null) {
          getAuctionDashboardCountModel.value = GetAuctionDashboardCountModel.fromJson(data);
          isMyAuctionDashboardCount.value = false;
        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (getAuctionDashboardCountModel.value.data != null) {
      printMyLog("First Data ID: ${getAuctionDashboardCountModel.value.data!.liveAuctions}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

/*  Future<void> favoriteApi(BuildContext context, String? assetId) async {
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
              child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ));
        });
    SharedPreferences preferences = await SharedPreferences.getInstance();
    var response = await http.post(Uri.parse("$baseUri/favorite"), headers: {
      "Accept": "application/json",
      'Authorization': 'Bearer ${preferences.getString("token")}',
    }, body: {
      "assetId": assetId
    });

    printMyLog("isFavoriteStatusCode=====${response.statusCode}");
    printMyLog("body=====${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      printMyLog("response=====${response.body}");
      printMyLog('value====>${data['data']['isFavorite']}');

      Navigator.of(context).pop();
      printMyLog("AKJ===1");
      // Update favoriteData based on the API response
      showCustomToast(
        title: 'Success',
        description: '${data["message"]}',
        type: ToastificationType.success,
        borderColor: greenColor,
        progressColor: greenColor,
        icon: Icons.check_circle,
      );
      getAllFavoriteCall();
    } else {
      Navigator.of(context).pop();
      final data = json.decode(response.body);
      String errorMessage = data['error']["message"] ?? "Unknown error";

      printMyLog("AKJ===2");
      printMyLog("AKJ===3 $errorMessage");

      getX.Get.snackbar(
        "Error",
        errorMessage,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: black131313,
        backgroundColor: whiteColor,
      );
    }
  }*/

///pancode
  Future<void> favoriteApi(BuildContext context, String? assetId) async {
    // Show loading dialog
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false, // prevent dismissing on outside tap
        builder: (context) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xff4285F4),
              strokeWidth: 1.5,
            ),
          );
        },
      );
    }

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();

      var response = await http.post(
        Uri.parse("$baseUri/favorite"),
        headers: {
          "Accept": "application/json",
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
        body: {"assetId": assetId},
      );

      // Close loading dialog safely
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      printMyLog("isFavoriteStatusCode=====${response.statusCode}");
      printMyLog("body=====${response.body}");

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        printMyLog("response=====${response.body}");
        printMyLog('value====>${data['data']['isFavorite']}');

        // Show success toast
        showCustomToast(
          title: 'Success',
          description: '${data["message"]}',
          type: ToastificationType.success,
          borderColor: greenColor,
          progressColor: greenColor,
          icon: Icons.check_circle,
        );

        // Refresh favorite list
        getAllFavoriteCall();
      } else {
        final String errorMessage = data['error']?["message"] ?? "Unknown error";

        getX.Get.snackbar(
          "Error",
          errorMessage,
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          colorText: black131313,
          backgroundColor: whiteColor,
        );
      }
    } catch (e) {
      // Ensure loading dialog is closed
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      getX.Get.snackbar(
        "Error",
        "Something went wrong",
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: black131313,
        backgroundColor: whiteColor,
      );

      printMyLog("Exception during favoriteApi: $e");
    }
  }

}
