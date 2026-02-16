import 'dart:convert';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import '../../api_service/api_call.dart';
import '../../api_service/v1_service/home_service.dart';
import '../../model/brand_public_model/brand_public_model.dart';
import '../../model/caraousals_model/caraousals_model.dart';
import 'package:shaerylproject/model/caraousals_model/home_caraousals_model.dart' as home_caraousals_model;
import 'package:carousel_slider/carousel_slider.dart' as carousel;
import 'package:http/http.dart' as http;
import '../../model/featured_data_home_page_model/CombinedProduct.dart';
import '../../model/featured_data_home_page_model/featured_data_home_page_model.dart';
import '../../model/featured_data_home_page_model/featured_home_assets_highlight_model.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import 'package:flutter/material.dart';

import '../../utils/theme_data/color_util.dart';
import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../login_controller/login_controller.dart';

class HomePageControllerV1 extends GetxController {

  var homeCaraousalsList = <home_caraousals_model.Datum>[].obs;
  RxBool isLoading = false.obs;
  RxBool isActiveFeatured = false.obs;
  final RxInt currentIndex = 0.obs;
  RxInt totalItems = 0.obs;
  final carousel.CarouselSliderController carouselController = carousel.CarouselSliderController();
  var mobileAuctions = <home_caraousals_model.Datum>[].obs; // filtered list
  Rx<FeaturedDataHomePageModel> featuredDataHomePageModel = FeaturedDataHomePageModel().obs;
  Rx<FeaturedHomeAssetsHighlightModel> featuredHomeAssetsHighlightModel = FeaturedHomeAssetsHighlightModel().obs;
  RxInt itemsToFetch = 5.obs;
  //pancode
  int auctionPage = 1;
  int highlightPage = 1;
  int pageSize =5; //5; // or whatever your backend expects
  bool hasMoreAuction = true;
  bool hasMoreHighlight = true;

  RxBool isLoadingNew = false.obs;
  RxBool isLoadingBrand = false.obs;
  RxList<CombinedProduct> combinedList = <CombinedProduct>[].obs;
  Rx<BrandPublicModel> brandPublicModel = BrandPublicModel().obs;

  final PageController pageController1 = PageController();
  RxInt currentPage = 0.obs;
  var isTextFieldVisible = false.obs;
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

  final formKey = GlobalKey<FormState>();
  TextEditingController subscribeController = TextEditingController();

  Map<String, String> routeMap = {

    // StringFile.auction: Pages.routeAuction,
    StringFile.auction: Pages.routeAuctionV1,
    // StringFile.auctionv1: Pages.routeAuctionV1,
    StringFile.museum: Pages.routeMuseumScreenV1,
    StringFile.services: Pages.routeServicesScreenV1,
    //StringFile.buy: Pages.routeBuyPage,
    StringFile.buy: Pages.routeBuyScreenV1,
    StringFile.sell: Pages.routeSellPage,
    StringFile.about: Pages.routeAboutUsPage,
    StringFile.faq: Pages.routeFaqPage,
    StringFile.media: Pages.routeMediaPage,
     // StringFile.events: Pages.routeEventsScreen,
    StringFile.events: Pages.routeEventScreenV1,
    StringFile.contact: Pages.routeContactScreenV1,
  };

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
  List<String> drawerList = [
    // StringFile.auction,
    StringFile.auctionv1,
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

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    loadMoreCombined();
    getHomeCaraousalsData();

    brandPublicListDataApi();
  }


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

  void signUpMethod() async{
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    String userID = preferences.getString("UserID") ?? '';
    (token == null || userID.isEmpty || await homePageControllerV1.isTokenExpired()) ? Get.toNamed(Pages.routeSignUpStep1) : Get.snackbar("Sign Up", "You Are Already login", margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15), colorText: black131313, backgroundColor: whiteColor);
  }
  void onPageChanged(int index) {
    currentPage.value = index;
  }
  Future<void> getHomeCaraousalsData() async {
    isLoading.value = true;

    try {
      // Call service method instead of writing HTTP code here
      final responseMap = await HomeService.getHomeCaraousalsDataApi();

      var newData = home_caraousals_model.HomeCaraousalsModel.fromJson(responseMap);

      if (newData.data != null && newData.data!.isNotEmpty) {
        homeCaraousalsList.value = newData.data!;


        mobileAuctions.value = newData.data!
            .where((auction) => auction.datumFor == "mobile")
            .toList();

        final urls = [
          ...mobileAuctions.map((e) => e.imageUrl),
          ...mobileAuctions.map((e) => e.imageUrl1 ?? "")
        ];

        await preloadCarouselImages(urls);
      } else {
        printMyLog("Home carousel data is null or empty.");
      }

    } catch (e) {
      printMyLog('Error occurred while fetching carousel data: $e');
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> preloadCarouselImages(List<String> urls) async {
    for (final url in urls) {
      if (url.isNotEmpty) {
        precacheImage(NetworkImage(url), Get.context!);
      }
    }
  }

  Future<void> loadMoreCombined() async {
    print("loadMoreCombined---->");
    if (isLoadingNew.value || (!hasMoreAuction && !hasMoreHighlight)) return;
    isLoadingNew .value= true;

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

    isLoadingNew.value = false;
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



  Future<void> brandPublicListDataApi() async {
    isLoadingBrand.value = true;

    try {
      // Call service method instead of writing HTTP code here
      final responseMap = await HomeService.brandPublicListDataApi();

      brandPublicModel.value =  BrandPublicModel.fromJson(responseMap);



    } catch (e) {
      printMyLog('Error occurred while fetching carousel data: $e');
    } finally {
      isLoadingBrand.value = false;
    }
  }

  Future<void> subscribeApi({required email}) async {
    isLoadingBrand.value = true;

    try {
      final responseMap = await HomeService.subscribeApi(email: email);

      if (responseMap["message"]?.toString().toLowerCase() == "newsletter subscribed") {
        // Success
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Success'),
          description: Text('${responseMap["message"]}'),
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
        isTextFieldVisible.value = false;
      } else {
        // Failure (when API returns a different message)
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Error'),
          description: Text('${responseMap["error"]['message']}'),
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
      // Exception handling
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
      printMyLog('Error occurred while subscribing: $e');
    } finally {
      isLoadingBrand.value = false;
    }
  }

  Future<void> logoutApi() async {
    printMyLog("User logged out successfully");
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




    Get.offAllNamed(Pages.routeLoginPage);
    print("pref--->${preferences}");
    printMyLog("User logged out successfully");
  }
}