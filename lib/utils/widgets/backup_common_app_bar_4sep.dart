import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:marquee/marquee.dart';
import 'package:shaerylproject/controller/auction_controller/auction_mobile_controller.dart';
import 'package:shaerylproject/controller/home_controller/home_page_controller_v1.dart';
import 'package:shaerylproject/controller/login_controller/login_controller.dart';
import 'package:shaerylproject/controller/museum_controller/museum_controller_v1.dart';
import 'package:shaerylproject/controller/product_controller/product_controller.dart';
import 'package:shaerylproject/model/auction_lot_numbers_id_model/auction_lot_numbers_id_model.dart';
import 'package:shaerylproject/model/get_lot_numbers_detail_model/get_lot_numbers_detail_model.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/view/auction_mobile_screen/auction_mobile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controller/auction_controller/auction_video_controller.dart';
import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../controller/home_controller/home_controller.dart';
import '../../routes/navigation_routes.dart';
import '../../view/home_mobile_screen/home_page.dart';
import '../app_images/app_images.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../view/login_screen/login_screen.dart';
import '../../controller/auction_controller/auction_controller_v1.dart';


final HomePageControllerV1 homePageControllerV1=Get.find();
final ProductController productController = Get.put(ProductController());
final LoginController loginController = Get.put(LoginController());
final AuctionControllerV1 controller = Get.put(AuctionControllerV1());

class CommonAppBar1 extends StatefulWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final ScrollController scrollController;
  final bool colorCheck;
  final void Function()? onTap;

  const CommonAppBar1({
    super.key,
    required this.scaffoldKey,
    this.colorCheck = false,
    required this.scrollController,
    this.onTap,
  });

  @override
  State<CommonAppBar1> createState() => _CommonAppBar1State();

  @override
  // TODO: implement preferredSize
  Size get preferredSize => Size.fromHeight(80.h);
}

class _CommonAppBar1State extends State<CommonAppBar1> {
  bool isActive = true;
  String? token;
  RxBool isAppBarVisible = false.obs;


  void _scrollListener() {
    if (widget.scrollController.hasClients) {
      // Adjust the visibility based on scroll offset
      if (widget.scrollController.offset > 10) {
        if (!isAppBarVisible.value) {
          isAppBarVisible.value = true;
        }
      } else {
        if (isAppBarVisible.value) {
          isAppBarVisible.value = false;
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Call the asynchronous method
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.scrollController.hasClients) {
        widget.scrollController.addListener(_scrollListener);
      }
    });
    initializeState();
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_scrollListener);
    super.dispose();
  }

  Future<void> initializeState() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    // Perform asynchronous operations here

    token = preferences.getString("token");
    if (token == null) {
      setState(() {
        isActive = false;
      });
      return;
    }
    setState(() {
      isActive = false;
    });
  }
/*
  void stopActivity() {
    // Your activity stop logic here
    setState(() {
      final videoController = museumController.videoPlayerController;
      if (videoController != null && videoController.value.isInitialized) {
        if (videoController.value.isPlaying) {
          videoController.pause();
        } else {}
      } else {
        // Handle the case where the controller is null or not initialized
        printMyLog('VideoPlayerController is either null or not initialized.');
      }
    });

    ///for clear filter pancode
    buyNowPageController.minPriceController.clear();
    buyNowPageController.maxPriceController.clear();
    buyNowPageController.startDateController.clear();
    buyNowPageController.endDateController.clear();
    buyNowPageController.isSearchingController.clear();
    buyNowPageController.isSelectedBrands.clear();
    buyNowPageController.formattedStartDate.value = '';
    buyNowPageController.formattedEndDate.value = '';

    buyNowPageController.getBuyNowListData(
      selectedCategoryId,
      buyNowPageController.sortByString.value,
      buyNowPageController.orderByString.value,
      buyNowPageController.selectedBuyNow1.value,
      buyNowPageController.minPriceController.text,
      buyNowPageController.maxPriceController.text,
      buyNowPageController.formattedStartDate.value,
      buyNowPageController.formattedEndDate.value,
      buyNowPageController.isSearchingController.text,
      buyNowPageController.isSelectedBrands.text,
      0

    );

  }*/

  Future<void> _handleButtonTap() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    token = preferences.getString("token") ?? '';
    printMyLog("Token===$token");
    if (token!.isEmpty ||
        userID.isEmpty ||
        await homePageControllerV1.isTokenExpired()) {
      Get.toNamed(Pages.routeLoginPage);
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) => Dialog(
          alignment: Alignment.topRight,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.r)),
          backgroundColor: whiteColor,
          insetPadding: EdgeInsets.only(left: 210.w, right: 10.w, top: 60.h),
          child: Container(
            // width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    Get.back();
                    Get.toNamed(Pages.routeMyProfile);
                    // stopActivity();
                  },
                  child: getCustomText(
                    'MyProfile',
                    18.sp,
                    black131313,
                  ),
                ),
                SizedBox(height: 10.h),
                InkWell(
                  onTap: () {
                    Get.back();
                    Get.toNamed(Pages.routeMyDashboard);
                    //  stopActivity();
                  },
                  child: getCustomText(
                    'MyDashboard',
                    18.sp,
                    black131313,
                  ),
                ),
                SizedBox(height: 10.h),
                InkWell(
                  onTap: () {
                    homePageControllerV1.logoutApi();
                    //  stopActivity();
                  },
                  child: getCustomText(
                    'Logout',
                    18.sp,
                    black131313,
                  ),
                ),
              ],
            ).paddingAll(10.w),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84.h,
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          children: [
            Obx(() {
              return isAppBarVisible.value
                  ? const SizedBox()
                  : Container(
                color: black131313,
                height: 22.0.h, // Adjust height as needed
                child: Marquee(
                  text:
                  StringFile.browseOurAuctionCatalogue.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                  ),
                  blankSpace: 20.0, // Space between repeated texts
                  velocity: 50.0, // Speed of the marquee
                  pauseAfterRound: Duration(
                      seconds:
                      1), // Pause duration at the end of each scroll
                ),
              );
            }),
            Container(
              height: 58.h,
              width: double.infinity,
              color: Colors.transparent,
              padding: EdgeInsets.only(top: 0.h),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        widget.scaffoldKey.currentState?.openDrawer();
                      },
                      child: getAssetImage(
                        AppImages.navBar,
                        20.w,
                        20.h,
                        color:
                        widget.colorCheck ? backgroundColor : black131313,
                      ),
                    ),
                    // InkWell(
                    //   onTap: () {
                    //     Get.toNamed(Pages.routeHome);
                    //   },
                    //   child: getAssetImage(
                    //     AppImages.futureGrailImage,
                    //     160.w,
                    //     25.h,
                    //     color: widget.colorCheck ? backgroundColor : black131313,
                    //   ),
                    // ),
                    InkWell(
                      onTap: () {
                        auctionController.showCatalogueAuctionWidget.value = true;
                        auctionController.selectedTab.value = 'calendar';
                        auctionController.selectedAuction.value = 0;
                        HomePageControllerV1 homePageControllerV1=Get.find();
                        // homePageControllerV1.currentIndex.value=0;
                        Get.toNamed(Pages.routeHomev1);
                        // stopActivity();
                      },
                      child: SvgPicture.asset(
                        AppImages.appLogo,
                        height: 28.h,
                        width: 172.w,
                        color:
                        widget.colorCheck ? backgroundColor : black131313,
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        _handleButtonTap();
                      },
                      child: getAssetImage(
                        AppImages.profilePic,
                        20.w,
                        20.h,
                        color:
                        widget.colorCheck ? backgroundColor : black131313,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Size get preferredSize => Size.fromHeight(80.h);
}

class DrawerOpen extends StatefulWidget {
  final void Function()? onTap;
  const DrawerOpen({super.key, this.onTap});

  @override
  State<DrawerOpen> createState() => _DrawerOpenState();
}

class _DrawerOpenState extends State<DrawerOpen> {
  final BuyNowControllerV1 buyNowControllerV1=Get.find();
  void _email() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: StringFile.emailId,
      query: Uri.encodeFull('subject=Hello\'s&body=Hi! I\'m'),
    );
    if (await canLaunch(emailUri.toString())) {
      await launch(emailUri.toString());
    } else {
      throw 'Could not launch $emailUri';
    }
  }


  ///pan code
/*  void stopActivity() {
    print("stopActivity===>");
    final videoController = museumController.videoPlayerController;

    if (videoController != null) {
      if (videoController.value.isInitialized) {
        if (videoController.value.isPlaying) {
          videoController.pause();
          print("Video paused.");
        }
      }

      // 💣 Disposing the controller
      videoController.dispose();
      museumController.videoPlayerController = null;
      print("Video controller disposed.");

    } else {
      print("VideoPlayerController is either null or not initialized.");
    }

  }*/


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: 50.h, right: 16.w, left: 16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Icon(
                    Icons.close,
                    color: backgroundColor,
                  ),
                ),
                InkWell(
                  onTap: ()  {
                    if (Get.currentRoute == Pages.routeHomev1) {

                      // Get.to(const HomeScreen(index: 0));
                      Get.toNamed(Pages.routeHomev1);
                      printMyLog('currentRoute==>${Get.currentRoute}');
                      // If already on HomeScreen, navigate with the argument to scroll
                    } else {
                      printMyLog('currentRoute ==> ${Get.currentRoute}');
                      // Get.toNamed(Pages.routeHome);
                      Get.toNamed(Pages.routeHomev1);
                    }

                    //  stopActivity();
                    // Get.toNamed(Pages.routeHome);
                  },
                  child: SvgPicture.asset(
                    AppImages.logoImage,
                    height: 28.h,
                    width: 172.w,
                  ),
                ),
                InkWell(
                  onTap: () async {
                    SharedPreferences preferences =
                    await SharedPreferences.getInstance();
                    String userID = preferences.getString("UserID") ?? '';
                    String token = preferences.getString("token") ?? '';
                    (userID.isNotEmpty && token.isNotEmpty)
                        ? Get.toNamed(Pages.routeMyProfile)

                        : Get.offAll(() => const LoginScreen());
                  },
                  child: getAssetImage(AppImages.profilePic, 20.w, 20.h),
                ),
              ],
            ),
          ),
          verSpace(50.h),
          ...homePageControllerV1.drawerList.map((item) {
            return ListTile(
              title: getCustomText(
                item,
                20.sp,
                backgroundColor,
              ),
              onTap: () async {
                print("mus--->${item}");


                if( loginController.emailController.text.isNotEmpty){
                  loginController.emailController.clear();
                }
                if(loginController.passwordController.text.isNotEmpty){
                  loginController.passwordController.clear();
                }
                if (item == StringFile.auction) {
/*
                  if(item == StringFile.auctionv1){

                     controller.showCatalogueAuctionWidget.value = true;
                  }

                  ///pancode
                  buyNowPageController.isSelectedBrands.clear();
                  buyNowPageController.isSearchingController.clear();


                  auctionController.showCatalogueAuctionWidget.value = true;
                  auctionController.selectedAuction.value = 0;
                  auctionController.selectedTab.value = 'calendar';
                  auctionController.selectedCategoryId.value ='';
                  auctionController.isSearchingController.clear();

                  productController.previousAuctionId!.value = productController.auctionId!.value;
                  debugPrint("Previous Auction ID: ${productController.previousAuctionId!.value}");
                   productController.lastAuctionId = null;
                   productController.lastLotNumber = null;*/

                  if(item == StringFile.auctionv1){

                    controller.showCatalogueAuctionWidget.value = true;
                  }
                  auctionController.showCatalogueAuctionWidget.value = true;
                  auctionController.selectedAuction.value = 0;
                  auctionController.selectedTab.value = 'calendar';
                  auctionController.selectedCategoryId.value ='';
                  auctionController.isSearchingController.clear();

                  productController.previousAuctionId!.value = productController.auctionId!.value;
                  debugPrint("Previous Auction ID: ${productController.previousAuctionId!.value}");
                  productController.lastAuctionId = null;
                  productController.lastLotNumber = null;
                }
                /*      if (item == StringFile.buyNow) {


                  buyNowPageController.isSelectedBrands.clear();
                  buyNowPageController.isSearchingController.clear();



                  if (buyNowPageController.pageController.hasClients && buyNowPageController.pageController.positions.length == 1) {
                    buyNowPageController.pageController.jumpToPage(0);

                    buyNowPageController.selectedBuyNow.value = buyNowPageController.buyNowList1[0];
                  } else {
                    print("PageController is not attached to any PageView.");
                  }
                  if(buyNowPageController.isSelectedBrands.text.isNotEmpty){
                    buyNowPageController.isSelectedBrands.clear();
                  }
                  if(buyNowPageController.isSearchingController.text.isNotEmpty){
                    buyNowPageController.isSearchingController.clear();
                  }


                }*/
                ///v1 code
                if (item == StringFile.buyNow) {
                  BuyNowControllerV1 buyNowControllerV1 =Get.find();
                  for (var item in buyNowControllerV1.buyNowData) {
                    precacheImage(AssetImage(item["image"]), context);
                  }
                  buyNowControllerV1.selectedBuyNow.value = buyNowControllerV1.buyNowList1[0];
                  buyNowControllerV1.selectedBuyNow1.value = buyNowControllerV1.buyNowList2[0];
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

                ///this condition is not equal to museum
                if (item != StringFile.museum){
                  if (Get.isRegistered<MuseumControllerV1>()) {
                    Get.find<MuseumControllerV1>().youtubeController.pauseVideo();
                    Get.find<MuseumControllerV1>().youtubeController.close();
                    Get.delete<MuseumControllerV1>();
                    print("MuseumControllerV1 deleted===>");
                  }

                }

                ///v1 code end
                SharedPreferences preferences =
                await SharedPreferences.getInstance();
                preferences.setString(
                    "routeName",
                    homePageControllerV1.routeMap[item] ??
                        Pages.routeDefaultPage);
                print("preferences.getStrin--->${preferences.getString("routeName")}");
                Get.back();
                print("preferences.getStrin next--->${homePageControllerV1.routeMap[item] ??
                    Pages.routeDefaultPage}");
                Get.toNamed(homePageControllerV1.routeMap[item] ??
                    Pages.routeDefaultPage);
                // stopActivity();


              },
            );
          }).toList(),
          verSpace(50.h),
          Padding(
            padding: EdgeInsets.only(bottom: 50.h, right: 16.w, left: 16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      getCustomText(
                        StringFile.addressName,
                        14.sp,
                        backgroundColor,
                        weight: FontWeight.w400,
                      ),
                      getCustomText(
                        "(${StringFile.parkingAvailable})",
                        14.sp,
                        backgroundColor,
                        weight: FontWeight.w400,
                      ),
                    ],
                  ),
                ),
                horSpace(20.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => _email(),
                        child: getCustomText(
                          StringFile.emailId,
                          13.sp,
                          backgroundColor,
                          weight: FontWeight.w500,
                          textDecoration: TextDecoration.underline,
                          decorationColor: backgroundColor,
                          decorationThickness: 1.5,
                        ),
                      ),
                      verSpace(7.h),
                      getCustomText(
                        StringFile.number,
                        13.sp,
                        backgroundColor,
                        weight: FontWeight.w500,
                      ),
                      verSpace(7.h),
                      InkWell(
                        onTap: () async {
                          final url = StringFile.instagramLink;
                          if (await canLaunch(url)) {
                            await launch(url,
                                forceWebView: true, enableJavaScript: true);
                          } else {
                            throw 'Could not launch $url';
                          }
                        },
                        child: getCustomText(
                          StringFile.instagram,
                          13.sp,
                          backgroundColor,
                          weight: FontWeight.w500,
                          textDecoration: TextDecoration.underline,
                          decorationColor: backgroundColor,
                          decorationThickness: 1.5,
                        ),
                      ),
                      verSpace(7.h),
                      InkWell(
                        onTap: () async {
                          final url = StringFile.youTubeLink;
                          if (await canLaunch(url)) {
                            await launch(url,
                                forceWebView: true, enableJavaScript: true);
                          } else {
                            throw 'Could not launch $url';
                          }
                        },
                        child: getCustomText(
                          StringFile.youtube,
                          13.sp,
                          backgroundColor,
                          weight: FontWeight.w500,
                          textDecoration: TextDecoration.underline,
                          decorationColor: backgroundColor,
                          decorationThickness: 1.5,
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
