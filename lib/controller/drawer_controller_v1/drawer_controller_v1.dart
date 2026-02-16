import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/controller/buy_controller/buy_scroll_controllerV1.dart';
import 'package:shaerylproject/controller/events_controller/event_controller_v1.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../routes/navigation_routes.dart';
import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/backup_common_app_bar_4sep.dart';
import '../../view/auction_mobile_screen/auction_mobile_screen.dart';
import '../auction_controller/auction_controller_v1.dart';
import '../buy_controller/buy_controller_v1.dart';
import '../login_controller/login_controller.dart';
import '../museum_controller/museum_controller_v1.dart';
import '../product_controller/product_controller.dart';

class DrawerControllerV1 extends GetxController {

  final ProductController productController = Get.put(ProductController());
  final LoginController loginController = Get.put(LoginController());
  final AuctionControllerV1 controller = Get.put(AuctionControllerV1());

  /// Handle email
  Future<void> email() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: StringFile.emailId,
      query: Uri.encodeFull('subject=Hello\'s&body=Hi! I\'m'),
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      throw 'Could not launch $emailUri';
    }
  }

  /// Handle navigation logic for drawer items
  Future<void> handleDrawerItemTap(String item, BuildContext context) async {
    // Clear login inputs if any
    if (loginController.emailController.text.isNotEmpty) {
      loginController.emailController.clear();
    }
    if (loginController.passwordController.text.isNotEmpty) {
      loginController.passwordController.clear();
    }
    print("item: 214 $item");
    if (item == StringFile.auctionv1) {
      // Reset auction v1 controller state for fresh load
      controller.showCatalogueAuctionWidget.value = true;
      controller.selectedTab.value = 'calendar';
      controller.selectedCategory.value = '';
      controller.isSearchingController.clear();
      controller.searchQuery.value = '';
      
      // Clear cached data to force refresh
      controller.clearCacheAndRefresh();
    }
    
    // if (item == StringFile.auction) {
      
    //   auctionController.showCatalogueAuctionWidget.value = true;
    //   auctionController.selectedAuction.value = 0;
    //   auctionController.selectedTab.value = 'calendar';
    //   auctionController.selectedCategoryId.value = '';
    //   auctionController.isSearchingController.clear();

    //   productController.previousAuctionId!.value =
    //       productController.auctionId!.value;
    //   productController.lastAuctionId = null;
    //   productController.lastLotNumber = null;
    // }

    if (item == StringFile.buyNow) {
      BuyNowControllerV1 buyNowControllerV1 = Get.find();
      for (var entry in buyNowControllerV1.buyNowData) {
        precacheImage(AssetImage(entry["image"]), context);
      }
      buyNowControllerV1.selectedBuyNow.value =
      buyNowControllerV1.buyNowList1[0];
      buyNowControllerV1.selectedBuyNow1.value =
      buyNowControllerV1.buyNowList2[0];
      buyNowControllerV1.getCategoryListData();
      buyNowControllerV1.getBuyNowListData(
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
    }

    /// Dispose Museum if not needed
    if (item != StringFile.museum) {
      if (Get.isRegistered<MuseumControllerV1>()) {
        Get.find<MuseumControllerV1>().youtubeController.pauseVideo();
        Get.find<MuseumControllerV1>().youtubeController.close();
        Get.delete<MuseumControllerV1>();
        debugPrint("MuseumControllerV1 deleted");
      }
    }
    if (item != StringFile.events) {
      if (Get.isRegistered<EventControllerV1>()) {
        Get.find<EventControllerV1>().youtubeController.pauseVideo();
        Get.find<EventControllerV1>().youtubeController.close();
        Get.delete<EventControllerV1>();
        debugPrint("EventControllerV1 deleted");
      }
    }
    if (item != StringFile.buy) {
      if (Get.isRegistered<BuyScrollControllerV1>()) {

        Get.delete<BuyScrollControllerV1>();
        debugPrint("BuyScrollControllerV1 deleted");
      }
    }

    /// Save last route in SharedPreferences
    SharedPreferences preferences = await SharedPreferences.getInstance();
    preferences.setString(
      "routeName",
      homePageControllerV1.routeMap[item] ?? Pages.routeDefaultPage,
    );

    /// Close drawer and navigate
    Get.back();
    Get.toNamed(homePageControllerV1.routeMap[item] ?? Pages.routeDefaultPage);
  }

  /// Open Instagram
  Future<void> openInstagram() async {
    final url = StringFile.instagramLink;
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }

  /// Open YouTube
  Future<void> openYouTube() async {
    final url = StringFile.youTubeLink;
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }
}
