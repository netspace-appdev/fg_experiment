import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:shaerylproject/controller/login_controller/login_controller.dart';
import 'package:shaerylproject/controller/product_controller/product_controller.dart';
import 'package:shaerylproject/model/auction_lot_numbers_id_model/auction_lot_numbers_id_model.dart';
import 'package:shaerylproject/model/caraousals_model/home_caraousals_model.dart' as home_caraousals_model;
import 'package:shaerylproject/model/get_lot_numbers_detail_model/get_lot_numbers_detail_model.dart' hide Auction; //pancode -remove hide auction
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import '../../api_service/api_call.dart';
import '../../model/brand_public_model/brand_public_model.dart';
import '../../model/carousal_public_type_home_model/carousal_public_type_home_model.dart';
import '../../model/featured_data_home_page_model/CombinedProduct.dart';
import '../../model/featured_data_home_page_model/featured_data_home_page_model.dart';
import '../../model/featured_data_home_page_model/featured_home_assets_highlight_model.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/theme_data/color_util.dart';
import '../../view/login_screen/login_screen.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;

class HomePageController extends GetxController {
  static HomePageController get to => Get.find();
  final scrollController = ScrollController();
  GlobalKey homePageKey = GlobalKey();
  RxInt totalItems = 0.obs;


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

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Rx<CarouselPublicTypeHomeModel> carouselPublicTypeHomeModel = CarouselPublicTypeHomeModel().obs;

  Rx<FeaturedDataHomePageModel> featuredDataHomePageModel = FeaturedDataHomePageModel().obs;
  //pancode
  Rx<FeaturedHomeAssetsHighlightModel> featuredHomeAssetsHighlightModel = FeaturedHomeAssetsHighlightModel().obs;

  Rx<BrandPublicModel> brandPublicModel = BrandPublicModel().obs;
  Rx<home_caraousals_model.HomeCaraousalsModel> homeCaraousalsModel = home_caraousals_model.HomeCaraousalsModel().obs;
  var homeCaraousalsList = <home_caraousals_model.Datum>[].obs;
  // Rx<BrandCountModel> brandCountModel = BrandCountModel().obs;
  // Rx<ViewCollectionModel> viewCollectionModel = ViewCollectionModel().obs;
  RxBool isAppBarVisible = false.obs;
  List<String> featuredImageList = [
    AppImages.watch1,
    AppImages.watch2,
    AppImages.watch3,
    AppImages.watch4,
    AppImages.watch5,
  ];
  List<Map<String, dynamic>> asABuyerList = [
    {
      "num": 1,
      "text": StringFile.registerForAheAuction,
      "text1": StringFile.ourRegistration,
      "text2": StringFile.joinOurAuction,
      'text3': 'step by step.',
    },
    {
      "num": 2,
      "text": StringFile.previewTheLots,
      "text1": StringFile.makeAnAppointment,
      "text2": StringFile.visitOurMuseum,
      'text3': 'here.',
    },
    {
      "num": 3,
      "text": StringFile.submitYourBids,
      "text1": StringFile.duringTheAuctionBid,
      "text2": StringFile.readOurAuctionFAQ,
      'text3': '',
    },
  ];

  List<Map<String, dynamic>> aSaSELLERList = [
    {
      "num": 1,
      "text": StringFile.requestFor,
      "text1": StringFile.luxuryTimepieces,
      "text2": StringFile.howToGet,
    },
    {
      "num": 2,
      "text": StringFile.getReady,
      "text1": StringFile.uponMutually,
      "text2": StringFile.learnAbout,
    },
    {
      "num": 3,
      "text": StringFile.receivePayment,
      "text1": StringFile.ourCatalogues,
      "text2": StringFile.readOurFaq,
    },
  ];

  List<Map<String, dynamic>> ourServiceSupportList = [
    {
      "image": AppImages.serviceImage,
      "text": StringFile.shipping,
      "text1": StringFile.securingShipment,
      "text2": StringFile.from,
    },
    {
      "image": AppImages.serviceImage1,
      "text": StringFile.vault,
      "text1": StringFile.securingYour,
      "text2": StringFile.yourValued,
    },
    {
      "image": AppImages.serviceImage2,
      "text": StringFile.net,
      "text1": StringFile.uniqueDigital,
      "text2": StringFile.nonFungible,
    },
  ];

  List<Map<String, dynamic>> joinData = [
    {
      "image": AppImages.authenticationImage,
      "text": StringFile.authentication,
      "text1": StringFile.trustedExpert,
      "text2": StringFile.everySingle,
    },
    {
      "image": AppImages.describingATimepieceImage,
      "text": StringFile.describingATimepiece,
      "text1": StringFile.understanding,
      "text2": StringFile.asWeExamine,
    },
  ];

  List<String> futureGrailAccountList = [
    StringFile.getAccessTo,
    StringFile.ourFull,
    StringFile.browseItems,
    StringFile.auctionRegistration,
  ];

  List<String> futureGrailNewsletterList = [
    StringFile.beInformedOn,
    StringFile.upcomingAuctions,
    StringFile.latestNews,
  ];

  List<String> textList = ["Sitemap", "Account"];
  List<String> sitemapList = [
    StringFile.auction,
    StringFile.museum,
    StringFile.services,
    StringFile.events,
    StringFile.media,
    StringFile.aboutUs,
    StringFile.contact,
    StringFile.faq,
    StringFile.login,
  ];
  Map<String, String> footerRouteMap = {
    StringFile.auction: Pages.routeAuction,
    StringFile.museum: Pages.routeMuseumMobilePage,
    StringFile.services: Pages.routeServices,
    StringFile.events: Pages.routeEventsScreen,
    StringFile.media: Pages.routeMediaPage,
    StringFile.aboutUs: Pages.routeAboutUsPage,
    StringFile.contact: Pages.routeContactScreen,
    StringFile.faq: Pages.routeFaqPage,
    StringFile.login: Pages.routeLoginPage,
  };
  List<String> accountList = [
    StringFile.signup1,
  ];

  List<String> drawerList = [
    StringFile.auction,
    // StringFile.auctionv1,
    StringFile.museum,
    StringFile.services,
    StringFile.buy,
    StringFile.sell,
    StringFile.about,
    StringFile.faq,
    StringFile.media,
    StringFile.events,
    StringFile.contact,
  ];

  Map<String, String> routeMap = {

    StringFile.auction: Pages.routeAuctionV1,
    // StringFile.auctionv1: Pages.routeAuctionV1,
    //StringFile.museum: Pages.routeMuseumMobilePage,
    StringFile.museum: Pages.routeMuseumScreenV1,
    // StringFile.services: Pages.routeServices,
    StringFile.services: Pages.routeServicesScreenV1,

    //StringFile.buy: Pages.routeBuyPage,
    StringFile.buy: Pages.routeBuyScreenV1,
    StringFile.sell: Pages.routeSellPage,
    StringFile.about: Pages.routeAboutUsPage,
    StringFile.faq: Pages.routeFaqPage,
    StringFile.media: Pages.routeMediaPage,
    StringFile.events: Pages.routeEventsScreen,
    // StringFile.contact: Pages.routeContactScreen,
    StringFile.contact: Pages.routeContactScreenV1,
  };

  List<Map<String, dynamic>> nameList = [
    {
      'image': AppImages.sliderWatch1,
      "text": StringFile.patekPhilippe,
    },
    {
      'image': AppImages.sliderWatch2,
      "text": StringFile.audemarsPiguet,
    },
    {
      'image': AppImages.sliderWatch3,
      "text": StringFile.richardMille,
    },
    {
      'image': AppImages.sliderWatch4,
      "text": StringFile.fPJourne,
    },
    {
      'image': AppImages.sliderWatch1,
      "text": StringFile.patekPhilippe,
    },
    {
      'image': AppImages.sliderWatch2,
      "text": StringFile.audemarsPiguet,
    },
    {
      'image': AppImages.sliderWatch3,
      "text": StringFile.richardMille,
    },
    {
      'image': AppImages.sliderWatch4,
      "text": StringFile.fPJourne,
    },
  ];
  var isTextFieldVisible = false.obs;
  TextEditingController subscribeController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  getData(BuildContext context, {bool fromMain = false}) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    printMyLog("userId12121212==$userID");

    if (userID.isEmpty) {
      return;
    }
    update();
  }

  RxInt itemsToFetch = 5.obs;
  RxString selectedText = 'All'.obs;
  List<String> bradCountList = [StringFile.all, StringFile.auction, StringFile.privateSale, StringFile.buyNow];

  RxString selectedType = "all".obs;
  List typeList = [
    'all',
    'auction',
    "private sell",
    "buy now",
  ];

  final PageController pageController = PageController();

  // final PageController nextValueController = PageController();
  // final ValueNotifier<int> homeCurrentPageNotifier = ValueNotifier<int>(0);

  RxBool isActive = false.obs;
  RxBool isLoading = false.obs;
  RxBool isImageLoaded = false.obs;
  void setImageLoaded(bool value) {
    isImageLoaded.value = value;
  }

  //pancode
  int auctionPage = 1;
  int highlightPage = 1;
  int pageSize = 5; // or whatever your backend expects
  bool hasMoreAuction = true;
  bool hasMoreHighlight = true;
  bool isLoadingNew = false;
  RxList<CombinedProduct> combinedList = <CombinedProduct>[].obs;

  Future<void> loadMoreCombined() async {
    if (isLoadingNew || (!hasMoreAuction && !hasMoreHighlight)) return;
    isLoadingNew = true;

    List<CombinedProduct> newItems = [];

    try {
      // Auction
      if (hasMoreAuction) {
        var auctionRes = await http.get(Uri.parse("$baseUri/auction/highlight?page=$auctionPage&items=$pageSize&search="));
        if (auctionRes.statusCode == 200) {
          final data = json.decode(auctionRes.body);
          final model = FeaturedDataHomePageModel.fromJson(data);
          final auctions = model.data?.auctions ?? [];
          final mapped = mapAuctionList(auctions);
          newItems.addAll(mapped);
          if (mapped.length < pageSize) hasMoreAuction = false;
          auctionPage++;
        }
      }
      // Highlight (only if Auction is done)
      else if (hasMoreHighlight) {
        var highlightRes = await http.get(Uri.parse("$baseUri/assets/highlight?page=$highlightPage&items=$pageSize&search="));
        if (highlightRes.statusCode == 200) {
          final data = json.decode(highlightRes.body);
          final model = FeaturedHomeAssetsHighlightModel.fromJson(data);
          final highlights = model.data?.highlightAssetList ?? [];
          final mapped = mapHighlightList(highlights);
          newItems.addAll(mapped);
          if (mapped.length < pageSize) hasMoreHighlight = false;
          highlightPage++;
        }
      }
      combinedList.addAll(newItems);
    } catch (e, stackTrace) {
      print("Error in loadMoreCombined: $e\n$stackTrace");
    }

    isLoadingNew = false;
  }


  ///pancode end

  Future<bool> isTokenExpired() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? tokenIssueTimeString = preferences.getString("tokenIssueTime");

    if (tokenIssueTimeString != null) {
      DateTime tokenIssueTime = DateTime.parse(tokenIssueTimeString);
      // Check if 24 hours have passed since the token was issued
      return DateTime.now().difference(tokenIssueTime).inHours >= 24;
    }
    return true; // Treat as expired if token issue time is missing
  }

  //-----------------------api call-------------------

  Future<void> logoutApi() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove("token");
    await preferences.remove("email");
    await preferences.remove("UserID");
    await preferences.remove("tokenIssueTime");
    final loginController = Get.find<LoginController>();
    // final passwordController = Get.find<LoginController>();
    loginController.emailController.value = const TextEditingValue(text: "");
    loginController.passwordController.value = const TextEditingValue(text: "");
    //  await preferences.clear();
    await preferences.remove("routeName");
    await preferences.remove("routeName2");


    Get.to(() => const LoginScreen());

    printMyLog("User logged out successfully");
  }

  Future<void> getHomeCaraousalsData() async {
    isActive.value = true;

    SharedPreferences preferences = await SharedPreferences.getInstance();

    try {
      var url = "$baseUri/caraousal/public?type=home";
      var response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        var newData = home_caraousals_model.HomeCaraousalsModel.fromJson(data);

        if (newData.data != null ) {
          homeCaraousalsList.value = newData.data!;
          isActive.value = true;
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

  Future<void> getAuctionHighlightList(int? items) async {
    try {
      var response = await http.get(
        Uri.parse("$baseUri/auction/highlight?page=1&items=$items&search="),
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      print("here-->");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url===>$baseUri/auction/highlight?page=1&items=$items&search=");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null && data['data']['auctions'] != null) {
          HomePageController.to.featuredDataHomePageModel.value = FeaturedDataHomePageModel.fromJson(data);
          isActive.value = false;
          totalItems.value = HomePageController.to.featuredDataHomePageModel.value.data!.pageMeta!.totalItems!;
          print(" Ram.... Siya items: ${HomePageController.to.featuredDataHomePageModel.value.data?.pageMeta!.totalItems}");

          //pancode
          mapAuctionList(HomePageController.to.featuredDataHomePageModel.value.data!.auctions!);

        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (HomePageController.to.featuredDataHomePageModel.value.data?.auctions != null && HomePageController.to.featuredDataHomePageModel.value.data!.auctions!.isNotEmpty) {
      printMyLog("First Data Name ====> ${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?.first.assetEdition?.assetsData?.name}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  //pancode
  Future<void> getAssetsHighlightNew(int? items) async {
    try {
      var response = await http.get(
        Uri.parse("$baseUri/assets/highlight?page=1&items=$items&search="),
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url===>$baseUri/assets/highlight?page=1&items=$items&search=");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null && data['data']['highlightAssetList'] != null) {
          HomePageController.to.featuredHomeAssetsHighlightModel.value = FeaturedHomeAssetsHighlightModel.fromJson(data);

          mapHighlightList(HomePageController.to.featuredHomeAssetsHighlightModel.value.data!.highlightAssetList!);
          //pancode

        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (HomePageController.to.featuredDataHomePageModel.value.data?.auctions != null && HomePageController.to.featuredDataHomePageModel.value.data!.auctions!.isNotEmpty) {
      printMyLog("First Data Name ====> ${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?.first.assetEdition?.assetsData?.name}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  List<CombinedProduct> mapAuctionList(List<Auction> auctions) {
    return auctions.map((item) {

      return CombinedProduct(
        id: item.id ?? '',
        name: item.assetEdition?.assetsData?.name ?? '',
        thumbnailUrl: item.assetEdition?.assetsData?.thumbnailUrl,
        refNo: item.assetEdition?.assetsData?.refNo,
        source: "auction",

        assetId:item.assetEdition?.assetsData?.id,
        endTime:item.endTime.toString(),
        auctionId:item.auctionId,
        currentLotNumber:item.lotNumber.toString(),
        status:item.status.toString(),

        rawData: item,
      );
    }).toList();
  }

  List<CombinedProduct> mapHighlightList(List<HighlightAssetList> highlights) {
    return highlights.map((item) {
      return CombinedProduct(
        id: item.id ?? '',
        name: item.name ?? '',
        thumbnailUrl: item.thumbnailURL,
        refNo: item.refNo,
        source: "highlight",

        assetId:item.id,
        endTime:"",
        auctionId:"",
        currentLotNumber:item.lotNumber,
        status:"",


        rawData: item,
      );
    }).toList();
  }


  ///pan end

  Future<void> subscribeApi(BuildContext context) async {
    // Show loading dialog
    showDialog(
        context: context,
        builder: (context) {
          return Center(
            child: CircularProgressIndicator(
              color: colorBlue,
              strokeWidth: 1.5,
            ),
          );
        });

    try {
      var response = await http.post(Uri.parse("$baseUri/subscriber"), headers: {
        "Accept": "application/json"
      }, body: {
        "email": subscribeController.text,
      });

      printMyLog("StatusCode=====${response.statusCode}");
      printMyLog("body=====${response.body}");

      // Close the loading dialog
      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        printMyLog("object=====>${data["message"]}");
        printMyLog("subscribe=====${response.body}");
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Success'),
          description: Text('${data["message"]}'),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: BorderSide(color: greenColor, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: greenColor, linearMinHeight: 4.h),
          icon: Icon(
            Icons.check_circle,
            color: greenColor,
          ),
        );
        subscribeController.clear();
        isTextFieldVisible.value = false;
      } else {
        // Handle error response
        final data = json.decode(response.body);
        printMyLog('Error====>${data["message"]}');
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Error'),
          description: Text('${data["error"]['message']}'),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: BorderSide(color: orangeColor, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: orangeColor, linearMinHeight: 4.h),
          icon: Icon(
            Icons.warning_rounded,
            color: orangeColor,
          ),
        );
      }
    } catch (e) {
      printMyLog('error=====');
      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.flatColored,
        title: const Text('Error'),
        description: const Text('Something went wrong!'),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.topLeft,
        borderSide: BorderSide(color: orangeColor, width: 2),
        foregroundColor: mediumGray,
        backgroundColor: whiteColor,
        progressBarTheme: ProgressIndicatorThemeData(color: orangeColor, linearMinHeight: 4.h),
        icon: Icon(
          Icons.warning_rounded,
          color: orangeColor,
        ),
      );
    }
  }

  Future<void> brandPublicListData() async {
    try {
      var response = await http.get(
        Uri.parse("$baseUri/brand/public?page=1&items=10"),
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("3.url===>$baseUri/brand/public?page=1&items=10");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null && data['data']['brands'] != null) {
          HomePageController.to.brandPublicModel.value = BrandPublicModel.fromJson(data);
          isLoading.value = false;
        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (HomePageController.to.brandPublicModel.value.data?.brands != null && HomePageController.to.brandPublicModel.value.data!.brands!.isNotEmpty) {
      printMyLog("First Data Name ====> ${HomePageController.to.brandPublicModel.value.data?.brands?.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Future<void> getCarouselPublicTypeHomeCall() async {
    try {
      var response = await http.get(
        Uri.parse("$baseUri/caraousal/public?type=home"),
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url: $baseUri/caraousal/public?type=home");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        carouselPublicTypeHomeModel.value = CarouselPublicTypeHomeModel.fromJson(data);
        isActive.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (carouselPublicTypeHomeModel.value.data != null && carouselPublicTypeHomeModel.value.data!.isNotEmpty) {
      printMyLog("categoryListModel First Data ID: ${carouselPublicTypeHomeModel.value.data!.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }
}