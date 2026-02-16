import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:marquee/marquee.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/view/auction_mobile_screen/auction_mobile_screen.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controller/login_controller/login_controller.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../controller/home_controller/home_controller.dart';
import 'package:get/get.dart' as getX;
import 'package:flutter/gestures.dart';
import '../product_page_mobile_register_screen/product_page_register_form_screen.dart';
import 'brad_view_collection_screen.dart';
import 'dart:ui' as ui;
import 'package:carousel_slider/carousel_slider.dart' as carousel;

class HomeScreen extends StatefulWidget {
  final int index;
  const HomeScreen({super.key, this.index = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomePageController homePageController = Get.put(HomePageController());
  final LoginController loginController = Get.put(LoginController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ValueNotifier<int> currentPageNotifier = ValueNotifier<int>(0);
  final PageController pageController1 = PageController();
  final PageController nextValueController = PageController();
  final ValueNotifier<int> homeCurrentPageNotifier = ValueNotifier<int>(0);
  int _currentPage = 0;
  int acutionPage = 5;
  List<String> backgroundImage = [
    "https://images.unsplash.com/photo-1721024309848-8a032872e2da?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxmZWF0dXJlZC1waG90b3MtZmVlZHw4fHx8ZW58MHx8fHx8",
    "https://plus.unsplash.com/premium_photo-1719930222000-8c4bffe200c8?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxmZWF0dXJlZC1waG90b3MtZmVlZHwxM3x8fGVufDB8fHx8fA%3D%3D",
  ];
  Timer? timer;
  // bool isActive = false;
  final ScrollController _scrollController = ScrollController();
  final carousel.CarouselSliderController _carouselController = carousel.CarouselSliderController();
   int _currentIndex = 0;
  // bool _isAppBarVisible = false;
  @override
  void dispose() {
    pageController1.dispose();
    currentPageNotifier.dispose();
    nextValueController.dispose();
    homeCurrentPageNotifier.dispose();
    _scrollController.removeListener(_scrollListener);
    super.dispose();
  }

  void _scrollListener() {
    // If scrolled past 100 pixels, show the AppBar
    if (_scrollController.offset > 10 && !homePageController.isAppBarVisible.value) {
      homePageController.isAppBarVisible.value = true;
    }
    // If scrolled back up, hide the AppBar
    else if (_scrollController.offset <= 10 && homePageController.isAppBarVisible.value) {
      homePageController.isAppBarVisible.value = false;
    }
  }

  void _startAnimating() {
    // Method to reset scroll position if called later
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(10); // Reset scroll position to top
    }
  }

  String? scrollTo;
  String? token;
  Future<void> _handleButtonTap() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    token = preferences.getString("token") ?? '';
    printMyLog("Token===$token");
    if (token!.isEmpty || userID.isEmpty || await homePageController.isTokenExpired()) {
      Get.toNamed(Pages.routeLoginPage);
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) => Dialog(
          alignment: Alignment.topRight,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0.r)),
          backgroundColor: whiteColor,
          insetPadding: EdgeInsets.only(left: 220.w, right: 10.w, top: 60.h),
          child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    Get.back();
                    Get.toNamed(Pages.routeMyProfile);
                  },
                  child: getCustomText(
                    StringFile.myProfileText,
                    17.sp,
                    black131313,
                  ),
                ),
                verSpace(12.h),
                InkWell(
                  onTap: () {
                    Get.back();
                    Get.toNamed(Pages.routeMyDashboard);
                  },
                  child: getCustomText(
                    StringFile.myDashboardText,
                    17.sp,
                    black131313,
                  ),
                ),
                verSpace(12.h),
                InkWell(
                  onTap: () {
                    homePageController.logoutApi();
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
  
  _handleButtonTapCarousel(String auctionRegistrationUrl) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString('routeName', Pages.routeHomev1);
    String userID = preferences.getString("UserID") ?? '';
    token = preferences.getString("token") ?? '';
    Uri uri = Uri.parse(auctionRegistrationUrl);
    String queryParameters = uri.query; 
    String auctionId = uri.queryParameters['auctionId'] ?? ""; 
    List<String> parts = queryParameters.split('=');
    String keyParameter = parts[0];
    if (token!.isEmpty || userID.isEmpty || await homePageController.isTokenExpired()) {
      Get.toNamed(Pages.routeLoginPage);
    } else if(auctionRegistrationUrl.isEmpty ){
       Get.toNamed(Pages.routeHomev1);
    } else if(keyParameter != "auctionId"){
       Get.toNamed(Pages.routeHomev1);
    } else {
       Get.toNamed(
        Pages.routeProductPageRegisterForm,
        arguments: {
          'eventId': auctionId,
          'determineButtonTextCallback': _determineButtonText,
        },
      );
    } 
  }
  Future<void> _determineButtonText() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    token = preferences.getString("token") ?? '';
  }
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.addListener(_scrollListener);
      homePageController.isActive.value = true;
      homePageController.isLoading.value = true;
      if (Get.arguments != null) {
        if (Get.arguments['showTextField'] == true) {
          homePageController.isTextFieldVisible.value = true;

          int index = Get.arguments['scrollToTabIndex'];
          switch (index) {
            case 0:
              auctionController.scrollToTabPosition(auctionController.getNotifiedGlobalKey);
              break;
          }
        }

        Future.delayed(
          const Duration(milliseconds: 2),
          () {
            // int index = Get.arguments['showHomePage'];
            switch (widget.index) {
              case 0:
                homePageController.scrollToTabPosition(homePageController.homePageKey);
                break;
            }
          },
        );
      }

      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
      timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
        if (_currentPage < 3) {
          _currentPage++;
        } else {
          _currentPage = 0;
        }

        if (homePageController.pageController.hasClients) {
          homePageController.pageController.animateToPage(
            _currentPage,
            duration: const Duration(milliseconds: 130),
            curve: Curves.easeIn,
          );
        }
      });
      homePageController.getCarouselPublicTypeHomeCall();
      homePageController.getAuctionHighlightList(homePageController.itemsToFetch.value);
      ///pancode
      homePageController.getAssetsHighlightNew(homePageController.itemsToFetch.value);
      homePageController.loadMoreCombined();
      homePageController.brandPublicListData();
      homePageController.getHomeCaraousalsData();
    });
    super.initState();
  }

  double getTextWidth(String text, TextStyle style) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 2,
      textDirection: ui.TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity);

    return textPainter.size.width;
  }

  @override
  Widget build(BuildContext context) {


    return WillPopScope(

      onWillPop: () async {
        exit(0);
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawer: Drawer(
          width: double.infinity,
          backgroundColor: black131313,
          child: const DrawerOpen(),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  Container(
                    key: homePageController.homePageKey,
                    height: 820.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(AppImages.homePageBanner),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Semi-transparent overlay
                        Container(
                          height: 820.h,
                          width: double.infinity,
                          color: Colors.black.withOpacity(0.5), // Adjust the opacity as needed
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 16.w, left: 16, top: 40.h, bottom: 15.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Spacer(),
                              getCustomText(
                                StringFile.weAreAnOnline1,
                                28.sp,
                                whiteColor,
                                font: 'IvyPrestoHeadline',
                                weight: FontWeight.w600,
                                letterSpacing: 2.3,
                              ),
                              Row(
                                children: [
                                  getCustomText(
                                    StringFile.houseFor,
                                    28.sp,
                                    whiteColor,
                                    font: 'IvyPrestoHeadline',
                                    weight: FontWeight.w600,
                                    letterSpacing: 2.3,
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        StringFile.treasured,
                                        style: TextStyle(
                                          fontSize: 28.sp,
                                          color: backgroundColor,
                                          fontStyle: FontStyle.italic,
                                          fontFamily: 'IvyPrestoHeadline',
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 2.3,
                                        ),
                                      ),
                                      Container(
                                        height: 1.5.h,
                                        width: 105.w,
                                        color: whiteColor,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    StringFile.timepieces,
                                    style: TextStyle(
                                      fontSize: 28.sp,
                                      color: backgroundColor,
                                      fontStyle: FontStyle.italic,
                                      fontFamily: 'IvyPrestoHeadline',
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 2.3,
                                    ),
                                  ),
                                  Container(
                                    height: 1.5.h,
                                    width: 120.w,
                                    color: whiteColor,
                                  ),
                                ],
                              ),
                              verSpace(30.h),
                              getCustomText(
                                StringFile.withAPremium,
                                18.sp,
                                backgroundColor,
                                font: "NeueHaasDisplayRoman",
                                weight: FontWeight.w100,
                              ),
                              verSpace(30.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: CustomAppButton(
                                      text: StringFile.browseOurPrivateSales,
                                      color: backgroundColor,
                                      textColor: black131313,
                                      fontFamily: "NeueHaasDisplayRoman",
                                      buttonTapped: () {
                                        //2 sep 2025
                                      //  Get.to(const BuyScreen(), arguments: {'initialIndex': 2});

                                      },
                                    ),
                                  ),
                                  horSpace(10.h),
                                   Expanded(
                                     child: CustomAppButton(
                                      text: StringFile.browseOur,
                                      color: black131313,
                                      textColor: backgroundColor,
                                      fontFamily: "NeueHaasDisplayRoman",
                                      buttonTapped: () {
                                        // Get.to(const VideoDrawerScreen());
                                        Get.to(const AuctionMobileScreen(), arguments: {'scrollTo': 'upcomming'});
                                      },
                                                                       ),
                                   ),
                                ],
                              ),
                              verSpace(10.h),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  verSpace(15.h),
                  // SizedBox(
                  //   height: 937.h,
                  //   width: double.infinity,
                  //   child: Stack(
                  //     children: [
                  //       PageView.builder(
                  //         controller: nextValueController,
                  //         itemCount: 3,
                  //         onPageChanged: (index) {
                  //           homeCurrentPageNotifier.value = index;
                  //         }, // Set the number of pages
                  //         itemBuilder: (context, index) {
                  //           return Padding(
                  //             padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  //             child: Column(
                  //               crossAxisAlignment: CrossAxisAlignment.start,
                  //               children: [
                  //                 Row(
                  //                   children: [
                  //                     Expanded(
                  //                       child: Container(
                  //                         height: 380.h,
                  //                         decoration: BoxDecoration(
                  //                           image: DecorationImage(
                  //                             fit: BoxFit.cover,
                  //                             image: AssetImage(
                  //                                 "${auctionController.leftBannersList[index]}"),
                  //                           ),
                  //                         ),
                  //                       ),
                  //                     ),
                  //                     Expanded(
                  //                       child: Container(
                  //                         height: 380.h,
                  //                         decoration: BoxDecoration(
                  //                           image: DecorationImage(
                  //                             fit: BoxFit.cover,
                  //                             image: AssetImage(
                  //                                 "${auctionController.rightBannersList[index]}"),
                  //                           ),
                  //                         ),
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //                 verSpace(15.h),
                  //                 getIvyPrestoCustomText(
                  //                   StringFile.futureGrailSpring,
                  //                   30.sp,
                  //                   black131313,
                  //                   weight: FontWeight.w600,
                  //                   font: 'IvyPrestoHeadline',
                  //                   letterSpacing: 1.5,
                  //                 ),
                  //                 verSpace(18.h),
                  //                 getCustomText(
                  //                   StringFile.online,
                  //                   17.sp,
                  //                   taupeGray,
                  //                   textDecoration: TextDecoration.underline,
                  //                   decorationColor: greyShade500,
                  //                   decorationThickness: 2,
                  //                 ),
                  //                 verSpace(7.h),
                  //                 getCustomText(
                  //                   StringFile.datetime1,
                  //                   16.sp,
                  //                   black131313,
                  //                   textDecoration: TextDecoration.underline,
                  //                   decorationColor: black131313,
                  //                   decorationThickness: 2,
                  //                 ),
                  //                 verSpace(30.h),
                  //                 getCustomText(StringFile.auctionClosingTime,
                  //                     14.sp, black131313,
                  //                     decorationColor: black131313,
                  //                     weight: FontWeight.w500),
                  //                 Row(
                  //                   mainAxisAlignment:
                  //                       MainAxisAlignment.spaceBetween,
                  //                   children: [
                  //                     getCustomText(
                  //                       StringFile.auctionClosingTime1,
                  //                       14.sp,
                  //                       black131313,
                  //                       decorationColor: black131313,
                  //                     ),
                  //                     getCustomText(
                  //                       StringFile.auctionLot1,
                  //                       14.sp,
                  //                       black131313,
                  //                       decorationColor: black131313,
                  //                     ),
                  //                   ],
                  //                 ),
                  //                 Row(
                  //                   mainAxisAlignment:
                  //                       MainAxisAlignment.spaceBetween,
                  //                   children: [
                  //                     getCustomText(
                  //                       StringFile.auctionClosingTime2,
                  //                       14.sp,
                  //                       black131313,
                  //                       decorationColor: black131313,
                  //                     ),
                  //                     getCustomText(
                  //                       StringFile.auctionLot2,
                  //                       14.sp,
                  //                       black131313,
                  //                       decorationColor: black131313,
                  //                     ),
                  //                   ],
                  //                 ),
                  //                 Row(
                  //                   mainAxisAlignment:
                  //                       MainAxisAlignment.spaceBetween,
                  //                   children: [
                  //                     getCustomText(
                  //                       StringFile.auctionClosingTime3,
                  //                       14.sp,
                  //                       black131313,
                  //                       decorationColor: black131313,
                  //                     ),
                  //                     getCustomText(
                  //                       StringFile.auctionLot3,
                  //                       14.sp,
                  //                       black131313,
                  //                       decorationColor: black131313,
                  //                     ),
                  //                   ],
                  //                 ),
                  //                 verSpace(20.h),
                  //                 getCustomText(
                  //                   StringFile.attractiveBuyers,
                  //                   16.sp,
                  //                   black131313,
                  //                 ),
                  //                 verSpace(40.h),
                  //                 CustomAppButton(
                  //                   text: StringFile.learnMore,
                  //                   color: black131313,
                  //                   textColor: backgroundColor,
                  //                   buttonTapped: () {
                  //                     Get.toNamed(
                  //                       Pages.routeServices,
                  //                     );
                  //                   },
                  //                 ),
                  //                 verSpace(12.h),
                  //                 CustomAppButton(
                  //                   text: StringFile.getNotified,
                  //                   color: backgroundColor,
                  //                   textColor: black131313,
                  //                   border: Border.all(color: black131313),
                  //                   buttonTapped: () {
                  //                     switch (index) {
                  //                       case 0:
                  //                         homePageController
                  //                             .isTextFieldVisible.value = true;
                  //                         auctionController.scrollToTabPosition(
                  //                             auctionController
                  //                                 .getNotifiedGlobalKey);
                  //                         break;
                  //                       case 1:
                  //                         homePageController
                  //                             .isTextFieldVisible.value = true;
                  //                         auctionController.scrollToTabPosition(
                  //                             auctionController
                  //                                 .getNotifiedGlobalKey);
                  //                         break;
                  //                       case 2:
                  //                         homePageController
                  //                             .isTextFieldVisible.value = true;
                  //                         auctionController.scrollToTabPosition(
                  //                             auctionController
                  //                                 .getNotifiedGlobalKey);
                  //                         break;
                  //                       default:
                  //                         return;
                  //                     }
                  //                   },
                  //                 ),
                  //                 verSpace(30.h),
                  //               ],
                  //             ),
                  //           );
                  //         },
                  //       ),
                  //       Positioned(
                  //         bottom: 0,
                  //         left: 13.w,
                  //         right: 13.w,
                  //         child: Row(
                  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //           children: [
                  //             GestureDetector(
                  //               onTap: () {
                  //                 int maxPage =
                  //                     2; // Since pages are zero-indexed, the maximum page index is 2 for a total of 3 pages.
                  //                 if (nextValueController.hasClients) {
                  //                   double? currentPage =
                  //                       nextValueController.page;
                  //                   if (currentPage != null && currentPage == 0) {
                  //                     // If the current page is the first page, go to the last page (index maxPage).
                  //                     nextValueController.animateToPage(
                  //                       maxPage,
                  //                       duration:
                  //                           const Duration(milliseconds: 300),
                  //                       curve: Curves.easeIn,
                  //                     );
                  //                   } else {
                  //                     // Otherwise, move to the previous page.
                  //                     nextValueController.previousPage(
                  //                       duration:
                  //                           const Duration(milliseconds: 300),
                  //                       curve: Curves.easeIn,
                  //                     );
                  //                   }
                  //                 }
                  //               },
                  //               child: Icon(
                  //                 Icons.arrow_back,
                  //                 color: black131313,
                  //               ),
                  //             ),
                  //             ValueListenableBuilder<int>(
                  //               valueListenable: homeCurrentPageNotifier,
                  //               builder: (context, currentPage, child) {
                  //                 return Text.rich(
                  //                   TextSpan(
                  //                     children: [
                  //                       TextSpan(
                  //                         text:
                  //                             "${(currentPage + 1).toString().padLeft(2, '0')} /",
                  //                         style: TextStyle(
                  //                           fontFamily: 'YourFontFamily',
                  //                           fontSize: 15.sp,
                  //                           color: black131313,
                  //                           fontWeight: FontWeight.w500,
                  //                         ),
                  //                       ),
                  //                       TextSpan(
                  //                         text:
                  //                             " ${(3).toString().padLeft(2, '0')}",
                  //                         style: TextStyle(
                  //                           fontFamily: 'YourFontFamily',
                  //                           fontSize: 15.sp,
                  //                           color: greyShade500,
                  //                           fontWeight: FontWeight.w500,
                  //                         ),
                  //                       ),
                  //                     ],
                  //                   ),
                  //                   textAlign: TextAlign.left,
                  //                 );
                  //               },
                  //             ),
                  //             GestureDetector(
                  //               onTap: () {
                  //                 int maxPage =
                  //                     2; // Since pages are zero-indexed, the maximum page index is 2 for a total of 3 pages.
                  //                 if (nextValueController.hasClients) {
                  //                   double? currentPage =
                  //                       nextValueController.page;
                  //                   if (currentPage != null &&
                  //                       currentPage == maxPage) {
                  //                     // If the current page is the last page, go back to the first page (index 0).
                  //                     nextValueController.animateToPage(
                  //                       0,
                  //                       duration:
                  //                           const Duration(milliseconds: 300),
                  //                       curve: Curves.easeIn,
                  //                     );
                  //                   } else {
                  //                     // Otherwise, move to the next page.
                  //                     nextValueController.nextPage(
                  //                       duration:
                  //                           const Duration(milliseconds: 300),
                  //                       curve: Curves.easeIn,
                  //                     );
                  //                   }
                  //                 }
                  //               },
                  //               child: Icon(
                  //                 Icons.arrow_forward_outlined,
                  //                 color: black131313,
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       )
                  //     ],
                  //   ),
                  // ),
                  // SizedBox(
                  //   height: 930.h,
                  //   width: double.infinity,
                  //   child: PageView.builder(
                  //     controller: nextValueController,
                  //     itemCount: 3,
                  //     onPageChanged: (index) {
                  //       homeCurrentPageNotifier.value = index;
                  //     }, // Set the number of pages
                  //     itemBuilder: (context, index) {
                  //       return Padding(
                  //         padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  //         child: Column(
                  //           crossAxisAlignment: CrossAxisAlignment.start,
                  //           children: [
                  //             Row(
                  //               children: [
                  //                 Expanded(
                  //                   child: Container(
                  //                     height: 380.h,
                  //                     decoration: BoxDecoration(
                  //                       image: DecorationImage(
                  //                         fit: BoxFit.cover,
                  //                         image: AssetImage("${auctionController.leftBannersList[index]}"),
                  //                       ),
                  //                     ),
                  //                   ),
                  //                 ),
                  //                 Expanded(
                  //                   child: Container(
                  //                     height: 380.h,
                  //                     decoration: BoxDecoration(
                  //                       image: DecorationImage(
                  //                         fit: BoxFit.cover,
                  //                         image: AssetImage("${auctionController.rightBannersList[index]}"),
                  //                       ),
                  //                     ),
                  //                   ),
                  //                 ),
                  //               ],
                  //             ),
                  //             verSpace(15.h),
                  //             getIvyPrestoCustomText(
                  //               StringFile.futureGrailSpring,
                  //               28.sp,
                  //               black131313,
                  //               weight: FontWeight.w600,
                  //               font: 'IvyPrestoHeadline',
                  //               letterSpacing: 1.5,
                  //             ),
                  //             verSpace(18.h),
                  //             getCustomText(
                  //               StringFile.online,
                  //               17.sp,
                  //               taupeGray,
                  //               textDecoration: TextDecoration.underline,
                  //               decorationColor: greyShade500,
                  //               decorationThickness: 2,
                  //             ),
                  //             verSpace(7.h),
                  //             getCustomText(
                  //               StringFile.datetime1,
                  //               16.sp,
                  //               black131313,
                  //               textDecoration: TextDecoration.underline,
                  //               decorationColor: black131313,
                  //               decorationThickness: 2,
                  //             ),
                  //             verSpace(30.h),
                  //             getCustomText(StringFile.auctionClosingTime, 14.sp, black131313, decorationColor: black131313, weight: FontWeight.w500),
                  //             Row(
                  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //               children: [
                  //                 getCustomText(
                  //                   StringFile.auctionClosingTime1,
                  //                   14.sp,
                  //                   black131313,
                  //                   decorationColor: black131313,
                  //                 ),
                  //                 getCustomText(
                  //                   StringFile.auctionLot1,
                  //                   14.sp,
                  //                   black131313,
                  //                   decorationColor: black131313,
                  //                 ),
                  //               ],
                  //             ),
                  //             Row(
                  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //               children: [
                  //                 getCustomText(
                  //                   StringFile.auctionClosingTime2,
                  //                   14.sp,
                  //                   black131313,
                  //                   decorationColor: black131313,
                  //                 ),
                  //                 getCustomText(
                  //                   StringFile.auctionLot2,
                  //                   14.sp,
                  //                   black131313,
                  //                   decorationColor: black131313,
                  //                 ),
                  //               ],
                  //             ),
                  //             Row(
                  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //               children: [
                  //                 getCustomText(
                  //                   StringFile.auctionClosingTime3,
                  //                   14.sp,
                  //                   black131313,
                  //                   decorationColor: black131313,
                  //                 ),
                  //                 getCustomText(
                  //                   StringFile.auctionLot3,
                  //                   14.sp,
                  //                   black131313,
                  //                   decorationColor: black131313,
                  //                 ),
                  //               ],
                  //             ),
                  //             verSpace(20.h),
                  //             getCustomText(
                  //               StringFile.attractiveBuyers,
                  //               16.sp,
                  //               black131313,
                  //             ),
                  //             verSpace(40.h),
                  //             CustomAppButton(
                  //               text: StringFile.learnMore,
                  //               color: black131313,
                  //               textColor: backgroundColor,
                  //               buttonTapped: () {
                  //                 Get.toNamed(
                  //                   Pages.routeServices,
                  //                 );
                  //               },
                  //             ),
                  //             verSpace(12.h),
                  //             CustomAppButton(
                  //               text: StringFile.getNotified,
                  //               color: backgroundColor,
                  //               textColor: black131313,
                  //               border: Border.all(color: black131313),
                  //               buttonTapped: () {
                  //                 switch (index) {
                  //                   case 0:
                  //                     homePageController.isTextFieldVisible.value = true;
                  //                     auctionController.scrollToTabPosition(auctionController.getNotifiedGlobalKey);
                  //                     break;
                  //                   case 1:
                  //                     homePageController.isTextFieldVisible.value = true;
                  //                     auctionController.scrollToTabPosition(auctionController.getNotifiedGlobalKey);
                  //                     break;
                  //                   case 2:
                  //                     homePageController.isTextFieldVisible.value = true;
                  //                     auctionController.scrollToTabPosition(auctionController.getNotifiedGlobalKey);
                  //                     break;
                  //                   default:
                  //                     return;
                  //                 }
                  //               },
                  //             ),
                  //             verSpace(30.h),
                  //           ],
                  //         ),
                  //       );
                  //     },
                  //   ),
                  // ),
                  // Padding(
                  //   padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //     children: [
                  //       GestureDetector(
                  //         onTap: () {
                  //           int maxPage = 2; // Since pages are zero-indexed, the maximum page index is 2 for a total of 3 pages.
                  //           if (nextValueController.hasClients) {
                  //             double? currentPage = nextValueController.page;
                  //             if (currentPage != null && currentPage == 0) {
                  //               // If the current page is the first page, go to the last page (index maxPage).
                  //               nextValueController.animateToPage(
                  //                 maxPage,
                  //                 duration: const Duration(milliseconds: 300),
                  //                 curve: Curves.easeIn,
                  //               );
                  //             } else {
                  //               // Otherwise, move to the previous page.
                  //               nextValueController.previousPage(
                  //                 duration: const Duration(milliseconds: 300),
                  //                 curve: Curves.easeIn,
                  //               );
                  //             }
                  //           }
                  //         },
                  //         child: Icon(
                  //           Icons.arrow_back,
                  //           color: black131313,
                  //         ),
                  //       ),
                  //       ValueListenableBuilder<int>(
                  //         valueListenable: homeCurrentPageNotifier,
                  //         builder: (context, currentPage, child) {
                  //           return Text.rich(
                  //             TextSpan(
                  //               children: [
                  //                 TextSpan(
                  //                   text: "${(currentPage + 1).toString().padLeft(2, '0')} /",
                  //                   style: TextStyle(
                  //                     fontFamily: 'YourFontFamily',
                  //                     fontSize: 15.sp,
                  //                     color: black131313,
                  //                     fontWeight: FontWeight.w500,
                  //                   ),
                  //                 ),
                  //                 TextSpan(
                  //                   text: " ${(3).toString().padLeft(2, '0')}",
                  //                   style: TextStyle(
                  //                     fontFamily: 'YourFontFamily',
                  //                     fontSize: 15.sp,
                  //                     color: greyShade500,
                  //                     fontWeight: FontWeight.w500,
                  //                   ),
                  //                 ),
                  //               ],
                  //             ),
                  //             textAlign: TextAlign.left,
                  //           );
                  //         },
                  //       ),
                  //       GestureDetector(
                  //         onTap: () {
                  //           int maxPage = 2; // Since pages are zero-indexed, the maximum page index is 2 for a total of 3 pages.
                  //           if (nextValueController.hasClients) {
                  //             double? currentPage = nextValueController.page;
                  //             if (currentPage != null && currentPage == maxPage) {
                  //               // If the current page is the last page, go back to the first page (index 0).
                  //               nextValueController.animateToPage(
                  //                 0,
                  //                 duration: const Duration(milliseconds: 300),
                  //                 curve: Curves.easeIn,
                  //               );
                  //             } else {
                  //               // Otherwise, move to the next page.
                  //               nextValueController.nextPage(
                  //                 duration: const Duration(milliseconds: 300),
                  //                 curve: Curves.easeIn,
                  //               );
                  //             }
                  //           }
                  //         },
                  //         child: Icon(
                  //           Icons.arrow_forward_outlined,
                  //           color: black131313,
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  Obx((){
                                // Filter the list to only include auctions for "mobile"
                                  final mobileAuctions = homePageController.homeCaraousalsList
                                      .where((auction) => auction.datumFor == "mobile")
                                      .toList();

                                  if (mobileAuctions.isEmpty) {
                                    return const SizedBox(
                                      height: 220,
                                      child: Center(child: Text("No Auctions Image Available")),
                                    );
                                  }
                                 return Container(
                                   color: backgroundColor,
                                   child: Column(
                                    children: [
                                      CarouselSlider.builder(
                                        carouselController: _carouselController,
                                        itemCount: mobileAuctions.length,
                                        itemBuilder: (context, index, realIndex) {
                                          final auction = mobileAuctions[index];
                                          return Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                auction.imageUrl.isNotEmpty
                                                    ? Container(
                                                       color: Colors.white,
                                                       margin: EdgeInsets.symmetric(horizontal: 8.w),
                                                      child: ConstrainedBox(
                                                        constraints: BoxConstraints(
                                                          maxWidth: MediaQuery.of(context).size.width,
                                                        ),
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          SizedBox(
                                                            child: Row(
                                                              children: [
                                                                Flexible(
                                                                flex: 1,
                                                                child: Container(
                                                                  margin: EdgeInsets.only(right: 4.w),
                                                                  child:  CachedNetworkImage(
                                                                  imageUrl: auction.imageUrl,
                                                                  width: double.infinity,
                                                                  height: 400.h,
                                                                  fit: BoxFit.cover,
                                                                  placeholder: (context, url) =>  SizedBox(
                                                                    width: 40, 
                                                                    height: 40, 
                                                                    child: Transform.scale(
                                                                      scale: 0.1, 
                                                                      child: const CircularProgressIndicator(
                                                                      ),
                                                                    ),
                                                                  ),
                                                                 errorWidget: (context, url, error) {
                                                                 print("Image load error: $error for URL: $url");
                                                                 return const Text("Failed to load image");
                                                                  },
                                                                  errorListener: (exception) {
                                                                 print("CachedNetworkImage exception: $exception");
                                                                  },
                                                                ),
                                                                ),
                                                                  ),
                                                                Flexible(
                                                                  flex: 1,
                                                                  child: Container(
                                                                    margin: EdgeInsets.only(left: 4.w),
                                                                    child: CachedNetworkImage(
                                                                  imageUrl: auction.imageUrl1!,
                                                                  width: double.infinity,
                                                                  height: 400.h,
                                                                  fit: BoxFit.cover,
                                                                  placeholder: (context, url) =>  SizedBox(
                                                                    width: 40, 
                                                                    height: 40, 
                                                                    child: Transform.scale(
                                                                      scale: 0.1, 
                                                                      child: const CircularProgressIndicator(
                                                                      ),
                                                                    ),
                                                                  ),
                                                                 errorWidget: (context, url, error) {
                                                                 print("Image load error: $error for URL: $url");
                                                                 return const Text("Failed to load image");
                                                                  },
                                                                  errorListener: (exception) {
                                                                 print("CachedNetworkImage exception: $exception");
                                                                  },
                                                                ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                    )                                   
                                                    : Container(
                                                        height: 400.h,
                                                        color: Colors.grey,
                                                        child: const Center(
                                                          child: Icon(Icons.image_not_supported),
                                                        ),
                                                      ),
                                                const SizedBox(height: 8),
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                                  child: Text(
                                                    auction.heading ?? "No Heading",
                                                    style: const TextStyle(
                                                        fontWeight: FontWeight.bold, fontSize: 25),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                                  child: Text(
                                                    auction.text ?? "",
                                                    style: const TextStyle(fontSize: 15),
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                SizedBox(height: 40.h),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(left: 10.0, right: 10.0),
                                                  child: CustomAppButton(
                                                    text: auction.buttonText!,
                                                    color: black131313,
                                                    textColor: backgroundColor,
                                                    buttonTapped: () {
                                                      // Get.toNamed(Pages.routeServices);
                                                       _handleButtonTapCarousel(auction.auctionRegistrationUrl!);
                                                    },
                                                  ),
                                                ),
                                              ],
                                            );
                                          
                                          // return Column(
                                          //   crossAxisAlignment: CrossAxisAlignment.start,
                                          //   children: [
                                          //     // Display image if available.
                                          //     auction.imageUrl.isNotEmpty
                                          //         // ? CachedNetworkImage(
                                          //         //     imageUrl: auction.imageUrl,
                                          //         //     height: 400.h,
                                          //         //     width: double.infinity,
                                          //         //     fit: BoxFit.cover,
                                          //         //   )
                                          //         ? CachedNetworkImage(
                                          //        imageUrl: auction.imageUrl,
                                          //        width: double.infinity,
                                          //        height: 400.h,
                                          //        fit: BoxFit.cover,
                                          //        placeholder: (context, url) =>  SizedBox(
                                          //         width: 40, 
                                          //         height: 40, 
                                          //         child: Transform.scale(
                                          //           scale: 0.1, 
                                          //           child: const CircularProgressIndicator(
                                          //           ),
                                          //         ),
                                          //       ),
                                          //        errorWidget: (context, url, error) {
                                          //          print("Image load error: $error for URL: $url");
                                          //          return const Text("Failed to load image");
                                          //        },
                                          //        errorListener: (exception) {
                                          //          print("CachedNetworkImage exception: $exception");
                                          //        },
                                          //      )
                                                                                      
                                          //         : Container(
                                          //             height: 400.h,
                                          //             color: Colors.grey,
                                          //             child: const Center(
                                          //               child: Icon(Icons.image_not_supported),
                                          //             ),
                                          //           ),
                                          //     const SizedBox(height: 8),
                                          //     Padding(
                                          //       padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                          //       child: Text(
                                          //         auction.heading ?? "No Heading",
                                          //         style: const TextStyle(
                                          //             fontWeight: FontWeight.bold, fontSize: 25),
                                          //         maxLines: 1,
                                          //         overflow: TextOverflow.ellipsis,
                                          //       ),
                                          //     ),
                                          //     const SizedBox(height: 4),
                                          //     Padding(
                                          //       padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                          //       child: Text(
                                          //         auction.text ?? "",
                                          //         style: const TextStyle(fontSize: 15),
                                          //         maxLines: 2,
                                          //         overflow: TextOverflow.ellipsis,
                                          //       ),
                                          //     ),
                                          //     // Some extra vertical space
                                          //     SizedBox(height: 40.h),
                                          //     Padding(
                                          //       padding:
                                          //           const EdgeInsets.only(left: 10.0, right: 10.0),
                                          //       child: CustomAppButton(
                                          //         text: auction.buttonText!,
                                          //         color: black131313,
                                          //         textColor: backgroundColor,
                                          //         buttonTapped: () {
                                          //           Get.toNamed(Pages.routeServices);
                                          //         },
                                          //       ),
                                          //     ),
                                          //   ],
                                          // );
                                       
                                        },
                                        options: CarouselOptions(
                                          height: 600.h,
                                          autoPlay: true,
                                          autoPlayInterval: const Duration(seconds: 3),
                                          viewportFraction: 1.0,
                                          onPageChanged: (index, reason) {
                                            setState(() {
                                              _currentIndex = index;
                                            });
                                          },
                                        ),
                                      ),
                                      // verSpace(20.h), 
                                      Padding(
                                        padding: EdgeInsets.only(left: 16.w, right: 16.w),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                _carouselController.previousPage(
                                                  duration: const Duration(milliseconds: 300),
                                                  curve: Curves.easeInOut,
                                                );
                                              },
                                              child: Icon(
                                                Icons.arrow_back,
                                                color: black131313,
                                              ),
                                            ),
                                              Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 12, vertical: 4),
                                              decoration: BoxDecoration(
                                                // color: Colors.black45,
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                "${_currentIndex + 1} / ${mobileAuctions.length}",
                                                style: const TextStyle(
                                                    color: Colors.black, fontSize: 16),
                                              ),
                                            ), 
                                              GestureDetector(
                                              onTap: () {
                                                _carouselController.nextPage(
                                                  duration: const Duration(milliseconds: 300),
                                                  curve: Curves.easeInOut,
                                                );
                                              },
                                              child: Icon(
                                                Icons.arrow_forward_outlined,
                                                color: black131313,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      verSpace(20.h),
                                    ],
                                   ),
                                 );
                              }),
                            
                  // verSpace(20.h),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: black131313,
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(left: 16.0.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          verSpace(100.h),
                          Padding(
                            padding: EdgeInsets.only(right: 16.0.w),
                            child: getIvyPrestoCustomText(
                              StringFile.featured,
                              28.sp,
                              backgroundColor,
                              weight: FontWeight.w600,
                              letterSpacing: 2.5,
                            ),
                          ),
                          verSpace(5.h),
                          Padding(
                            padding: EdgeInsets.only(right: 16.0.w),
                            child: getCustomText(StringFile.withMore, 15.sp, backgroundColor, weight: FontWeight.w300),
                          ),
                          verSpace(40.h),
                          ///old code


                          ///pancode
                          Obx(
                                () {
                              final auctionList = HomePageController.to.featuredDataHomePageModel.value.data?.auctions;
                              final canShowMore = HomePageController.to.hasMoreAuction || HomePageController.to.hasMoreHighlight;
                              return homePageController.isActive.value
                                  ? Center(
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 300.h,
                                  child: const Center(child: CircularProgressIndicator()),
                                ),
                              )
                                  :
                              Column(
                                children: [
                                  Column(
                                    children: List.generate(
                                        HomePageController.to.combinedList.length,
                                          (index) {
                                            final item = HomePageController.to.combinedList[index];
                                        return Padding(
                                          padding: EdgeInsets.only(
                                            right: 16.w,
                                          ),
                                          child: InkWell(
                                            onTap: ()  {
                                              print("item.source===>${item.source}");
                                             // commented on 2 sep 2025
                                            /*  if(item.source=="highlight"){
                                                buyNowPageController.selectedImageUrl.value="";
                                                Get.to(BuyNowDetailScreen(
                                                  key: UniqueKey(),
                                                  id: item.id,
                                                  category: [],
                                                  sortBy: "",
                                                  orderBy: "",
                                                  minPrice: "",
                                                  maxPrice: "",
                                                  from: "",
                                                  to: "",
                                                  brand:"" ,
                                                  buyType:item.rawData.buyType,
                                                ));
                                              }else{
                                                Get.to(ProductPageMobileRegister(
                                                  id: item.id,
                                                  assetId: '${item.assetId}',
                                                  endTime: item.endTime,
                                                  auctionId: item.auctionId,
                                                  currentLotNumber: item.currentLotNumber,
                                                  status : item.status,
                                                  // selectedCalendar: auctionController.selectedCalendar.value,
                                                ),
                                                );
                                              }*/





                                            },
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  // height: 300.h,
                                                  width: double.infinity.w,
                                                  color: backgroundColor,
                                                  child: Center(
                                                    child: Image.network(
                                                     "$imageUri/${item.thumbnailUrl}",
                                                      // height: 300.h,
                                                      width: double.infinity.w,
                                                      fit: BoxFit.cover,
                                                      loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                                        if (loadingProgress == null) {
                                                          return child;
                                                        }
                                                        return Center(
                                                          child: CircularProgressIndicator(
                                                            color: whiteColor,
                                                            value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                                          ),
                                                        );
                                                      },
                                                      errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                                                        return SizedBox(
                                                          height: 297.h,
                                                          width: 297.w,
                                                          child: Column(
                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                            children: [
                                                              Row(
                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                children: [
                                                                  Image.asset(
                                                                    AppImages.brokenImage,
                                                                    height: 40.h,
                                                                    width: 40.w,
                                                                  ),
                                                                  horSpace(6.w),
                                                                  const Text(
                                                                    'Watch',
                                                                    style: TextStyle(fontSize: 20),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                ),
                                                verSpace(10.h),
                                                //Highlights
                                                getCustomText(
                                                  "${item.name}",
                                                  18.sp,
                                                  backgroundColor,
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.only(right: 16.0.w),
                                                  child: getCustomText("${item.refNo}", 15.sp, taupeGray, weight: FontWeight.w300, maxLines: 2, overflow: TextOverflow.ellipsis),
                                                ),
                                                verSpace(60.h),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),

                                  canShowMore?
                                  Padding(
                                    padding: EdgeInsets.only(right: 15.0.w),
                                    child: CustomAppButton(
                                      text: StringFile.showMore,
                                      color: backgroundColor,
                                      textColor: black131313,
                                      buttonTapped: () {
                                        homePageController.loadMoreCombined();
                                      },
                                    ),
                                  )
                                     : const SizedBox()
                                ],
                              );
                            },
                          ),
                         
                          verSpace(10.h),
                          // Padding(
                          //   padding: EdgeInsets.only(right: 15.0.w),
                          //   child: CustomAppButton(
                          //     text: StringFile.goToAuction,
                          //     color: backgroundColor,
                          //     textColor: black131313,
                          //     buttonTapped: () {
                          //       Get.toNamed(Pages.routeAuction);
                          //     },
                          //   ),
                          // ),
                          ///old  code
                          /* if (!auctionController.isShowAll.value )
                            Padding(
                              padding: EdgeInsets.only(right: 15.0.w),
                              child: CustomAppButton(
                                text: StringFile.showMore,
                                color: backgroundColor,
                                textColor: black131313,
                                buttonTapped: () {
<<<<<<< HEAD
                                  // int assetsPageWise = homePageController.itemsToFetch.value + acutionPage;
                                  // homePageController.getAuctionHighlightList(homePageController.itemsToFetch.value + acutionPage);
                                  // for(int i=0; i<5; i++){
                                  //  if(assetsPageWise<=homePageController.totalItems.value){
                                  //   acutionPage++;
                                  //  }
                                  // }
                                  homePageController.itemsToFetch.value += 5;
                                  // if(auctionList.length < homePageController.itemsToFetch.value){
                                    // homePageController.isActive.value = false;
                                    homePageController.getAuctionHighlightList(homePageController.itemsToFetch.value);
                                    // homePageController.getAssetsHighlightList(homePageController.itemsToFetch.value);
=======
                                  *//*int assetsPageWise = homePageController.itemsToFetch.value + acutionPage;
                                  print("itemsToFetch====${homePageController.itemsToFetch.value} and ${acutionPage}");
                                  homePageController.getAuctionHighlightList(homePageController.itemsToFetch.value + acutionPage);
                                  for(int i=0; i<5; i++){
                                   if(assetsPageWise<=homePageController.totalItems.value){
                                    acutionPage++;
                                   }
                                  }*//*

                                  homePageController.loadMoreCombined();
>>>>>>> pankaj3
                                },
                              ),
                            ),*/
                          ///end


                          verSpace(20.h),
                          // Obx(() {
                          //   int currentItemCount = homePageController
                          //           .featuredDataHomePageModel
                          //           .value
                          //           .data
                          //           ?.auctions
                          //           ?.length ??
                          //       0;
                          //   final auctionList = HomePageController.to
                          //       .featuredDataHomePageModel.value.data?.auctions;
                          //   return currentItemCount < 10
                          //       ? (auctionList == null || auctionList.isEmpty)
                          //           ? const SizedBox()
                          //           : Padding(
                          //               padding: EdgeInsets.only(right: 15.0.w),
                          //               child: CustomAppButton(
                          //                 text: StringFile.showMore,
                          //                 color: Colors.transparent,
                          //                 border: Border.all(color: whiteColor),
                          //                 textColor: whiteColor,
                          //                 buttonTapped: () {
                          //                   homePageController
                          //                       .itemsToFetch.value += 5;
                          //                   homePageController
                          //                       .getAuctionHighlightList(
                          //                           homePageController
                          //                               .itemsToFetch.value);
                          //                   homePageController.isActive.value =
                          //                       true;
                          //                 },
                          //               ),
                          //             )
                          //       : const SizedBox
                          //           .shrink(); // Hide the button if item count is 10 or more
                          // }),
                          verSpace(50.h),
                        ],
                      ),
                    ),
                  ),

                  Obx(() {
                    final brandsList = HomePageController.to.brandPublicModel.value.data?.brands;
                    return homePageController.isLoading.value
                        ? Center(
                            child: SizedBox(
                              width: double.infinity,
                              height: 300.h,
                              child: const Center(child: CircularProgressIndicator()),
                            ),
                          )
                        : (brandsList == null || brandsList.isEmpty)
                            ? const SizedBox()
                            : Container(
                                height: 721.h,
                                width: double.infinity,
                                color: Colors.transparent,
                                child: Stack(
                                  children: [
                                    PageView.builder(
                                      controller: pageController1,
                                      itemCount: HomePageController.to.brandPublicModel.value.data?.brands?.length ?? 0,
                                      onPageChanged: (index) {
                                        currentPageNotifier.value = index;
                                      },
                                      itemBuilder: (context, index) {
                                        return Column(
                                          children: [
                                            SizedBox(
                                              height: 721.h,
                                              width: double.infinity,
                                              child: Stack(
                                                children: [
                                                  Positioned.fill(
                                                    child: Image.network(
                                                      '${HomePageController.to.brandPublicModel.value.data?.brands?[index].imageUrl}',
                                                      fit: BoxFit.cover,
                                                      loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                                        if (loadingProgress == null) {
                                                          // If the image has finished loading, display the image and text content
                                                          return Stack(
                                                            children: [
                                                              Positioned.fill(child: child),
                                                              Center(
                                                                child: Column(
                                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                                  children: [
                                                                    getIvyPrestoCustomText(
                                                                      HomePageController.to.brandPublicModel.value.data?.brands?[index].brandName ?? '',
                                                                      35.sp,
                                                                      whiteColor,
                                                                      weight: FontWeight.w500,
                                                                      textAlign: TextAlign.center,
                                                                    ),
                                                                    verSpace(10.h),
                                                                    InkWell(
                                                                      onTap: () {
                                                                     /*   Get.to(() => BradViewCollectionScreen(
                                                                              brandName: HomePageController.to.brandPublicModel.value.data?.brands?[index].brandName,
                                                                            ));*/
                                                                      },
                                                                      child: getCustomText(
                                                                        StringFile.viewCollection,
                                                                        23.sp,
                                                                        whiteColor,
                                                                        textAlign: TextAlign.center,
                                                                        decorationThickness: 1.2,
                                                                        decorationColor: whiteColor,
                                                                        textDecoration: TextDecoration.underline,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          );
                                                        } else {
                                                          // While the image is loading, show the loading indicator
                                                          return const Center(
                                                            child: CircularProgressIndicator(
                                                              color: Colors.blue,
                                                            ),
                                                          );
                                                        }
                                                      },
                                                      errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                                                        return const Center(
                                                          child: Icon(Icons.error, color: Colors.red),
                                                        ); // Display an error icon if the image fails to load
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(top: 670.h, left: 16.w, right: 16.w),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              if (pageController1.page! > 0) {
                                                pageController1.previousPage(
                                                  duration: const Duration(milliseconds: 300),
                                                  curve: Curves.easeIn,
                                                );
                                              }
                                            },
                                            child: Icon(
                                              Icons.arrow_back,
                                              color: whiteColor,
                                            ),
                                          ),
                                          ValueListenableBuilder<int>(
                                            valueListenable: currentPageNotifier,
                                            builder: (context, currentPage, child) {
                                              return Text.rich(
                                                TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: "${(currentPage + 1).toString().padLeft(2, '0')} /",
                                                      style: TextStyle(
                                                        fontFamily: 'YourFontFamily',
                                                        fontSize: 15.sp,
                                                        color: whiteColor,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: " ${(HomePageController.to.brandPublicModel.value.data?.brands?.length).toString().padLeft(2, '0')}",
                                                      style: TextStyle(
                                                        fontFamily: 'YourFontFamily',
                                                        fontSize: 15.sp,
                                                        color: greyShade500,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                textAlign: TextAlign.left,
                                              );
                                            },
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              if (pageController1.page! < (HomePageController.to.brandPublicModel.value.data?.brands?.length ?? 0) - 1) {
                                                pageController1.nextPage(
                                                  duration: const Duration(milliseconds: 300),
                                                  curve: Curves.easeIn,
                                                );
                                              }
                                            },
                                            child: Icon(
                                              Icons.arrow_forward_outlined,
                                              color: whiteColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              );
                  }),

                  Container(
                    width: double.infinity,
                    color: backgroundColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              verSpace(60.h),
                              getCustomText(
                                StringFile.aSaBUYER,
                                14.sp,
                                black131313,
                                weight: FontWeight.w300,
                              ),
                              verSpace(20.h),
                              getIvyPrestoCustomText(
                                StringFile.participate,
                                33.sp,
                                black131313,
                                weight: FontWeight.w600,
                              ),
                              verSpace(20.h),
                              getCustomText(
                                StringFile.fromTheComforts,
                                15.sp,
                                black131313,
                              ),
                              verSpace(20.h),
                            ],
                          ),
                        ),
                        Divider(color: taupeGray),
                        verSpace(20.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(
                              homePageController.asABuyerList.length,
                              (index) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      getIvyPrestoCustomText(
                                        "${homePageController.asABuyerList[index]["num"]}",
                                        40.sp,
                                        black131313,
                                      ),
                                      horSpace(20.w),
                                      Expanded(
                                        child: getCustomText("${homePageController.asABuyerList[index]["text"]}", 20.sp, black131313, maxLines: 2, weight: FontWeight.w800, font: 'NeueHaasDisplayRoman'),
                                      ),
                                    ],
                                  ),
                                  verSpace(20.h),
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "${homePageController.asABuyerList[index]["text1"]} ",
                                          style: TextStyle(
                                            fontFamily: 'YourFontFamily',
                                            fontSize: 15.sp,
                                            color: black131313,
                                          ),
                                        ),
                                        index == 0
                                            ? LinkTextSpan(
                                                url: StringFile.registrationPdf,
                                                text: 'step by step.',
                                                style: TextStyle(
                                                  fontSize: 15.sp,
                                                  // Example font size, adjust as needed
                                                  color: darkGray,
                                                  fontWeight: FontWeight.w400,
                                                  decoration: TextDecoration.underline,
                                                  decorationColor: Colors.black,
                                                  decorationThickness: 1.5,
                                                ),
                                              )
                                            : TextSpan(
                                                text: "${homePageController.asABuyerList[index]["text3"]}",
                                                style: TextStyle(
                                                  fontFamily: 'YourFontFamily',
                                                  fontSize: 15.sp,
                                                  color: black131313,
                                                  decoration: TextDecoration.underline,
                                                  decorationThickness: 1.2,
                                                  decorationColor: black131313,
                                                ),
                                                recognizer: TapGestureRecognizer()
                                                  ..onTap = () {
                                                    Get.to(
                                                      const AuctionMobileScreen(),
                                                      arguments: {'scrollTo': 'upcomming'},
                                                    );
                                                  },
                                              ),
                                      ],
                                    ),
                                    textAlign: TextAlign.left,
                                  ),
                                  verSpace(25.h),
                                  InkWell(
                                    onTap: () async {
                                      if (index == 0) {
                                        Get.toNamed(Pages.routeBuyPage);
                                      } else if (index == 1) {
                                        Get.toNamed(Pages.routeMuseumMobilePage);
                                      } else if (index == 2) {
                                        Get.toNamed(Pages.routeFaqPage, arguments: 3);
                                      }
                                    },
                                    child: getCustomText("${homePageController.asABuyerList[index]["text2"]}", 13.sp, black131313, decorationThickness: 1.2, decorationColor: black131313, textDecoration: TextDecoration.underline),
                                  ),
                                  verSpace(40.h),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Divider(color: taupeGray),
                        verSpace(30.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                          child: getCustomText(
                            StringFile.weOffer,
                            15.sp,
                            black131313,
                          ),
                        ),
                        verSpace(40.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                          child: CustomAppButton(
                            text: "Find Out More",
                            color: black131313,
                            textColor: backgroundColor,
                            buttonTapped: () {
                              Get.toNamed(Pages.routeAuction);
                            },
                          ),
                        ),
                        verSpace(80.h),
                      ],
                    ),
                  ),

                  Container(
                    height: 245.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      // color: Colors.red,
                      image: DecorationImage(
                        image: AssetImage(AppImages.homeMobileImage),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    color: black131313,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              verSpace(60.h),
                              getCustomText(
                                StringFile.aSaSELLER,
                                14.sp,
                                backgroundColor,
                                weight: FontWeight.w300,
                              ),
                              verSpace(20.h),
                              getIvyPrestoCustomText(StringFile.receiveAFair, 28.sp, backgroundColor),
                              verSpace(20.h),
                              getCustomText(StringFile.sellingPreOwned, 14.sp, backgroundColor, weight: FontWeight.w300),
                              verSpace(15.h),
                            ],
                          ),
                        ),
                        Divider(color: Colors.grey.shade900),
                        verSpace(20.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(
                              homePageController.aSaSELLERList.length,
                              (index) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      getIvyPrestoCustomText("${homePageController.aSaSELLERList[index]["num"]}", 45.sp, backgroundColor),
                                      horSpace(20.w),
                                      Expanded(
                                        child: getCustomText(
                                          "${homePageController.aSaSELLERList[index]["text"]}",
                                          20.sp,
                                          backgroundColor,
                                          weight: FontWeight.w800,
                                          font: 'NeueHaasDisplayRoman',
                                        ),
                                      ),
                                    ],
                                  ),
                                  verSpace(20.h),
                                  getCustomText(
                                    "${homePageController.aSaSELLERList[index]["text1"]}",
                                    13.sp,
                                    backgroundColor,
                                  ),
                                  verSpace(25.h),
                                  InkWell(
                                    onTap: () {
                                      Get.toNamed(index == 0
                                          ? Pages.routeSellPage
                                          : index == 1
                                              ? Pages.routeServices
                                              : Pages.routeFaqPage);
                                    },
                                    child: getCustomText("${homePageController.aSaSELLERList[index]["text2"]}", 13.sp, backgroundColor, decorationThickness: 1.2, decorationColor: backgroundColor, textDecoration: TextDecoration.underline),
                                  ),
                                  verSpace(40.h),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Divider(color: Colors.grey.shade900),
                        verSpace(30.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                          child: getCustomText(
                            StringFile.weOfferOneOf,
                            15.sp,
                            backgroundColor,
                          ),
                        ),
                        verSpace(40.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                          child: CustomAppButton(
                            text: "Find Out More",
                            color: backgroundColor,
                            textColor: black131313,
                            buttonTapped: () {
                              Get.toNamed(Pages.routeSellPage);
                            },
                          ),
                        ),
                        verSpace(100.h),
                      ],
                    ),
                  ),


                  Container(
                    width: double.infinity,
                    color: backgroundColor,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          verSpace(60.h),
                          getCustomText(
                            StringFile.ourServiceSupport,
                            15.sp,
                            taupeGray,
                          ),
                          verSpace(20.h),
                          getIvyPrestoCustomText(StringFile.smoothAndSeamless, 28.sp, black131313, weight: FontWeight.w500),
                          verSpace(20.h),
                          getCustomText(
                            StringFile.asCollectors,
                            15.sp,
                            black131313,
                          ),
                          verSpace(30.h),
                          Column(
                            children: List.generate(
                                homePageController.ourServiceSupportList.length,
                                (index) => Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          height: 350.h,
                                          width: double.infinity.w,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(2),
                                            color: black131313,
                                          ),
                                          child: Center(
                                            child: Image.asset(
                                              "${homePageController.ourServiceSupportList[index]["image"]}",
                                              height: 240.h,
                                              width: 240.w,
                                            ),
                                          ),
                                        ),
                                        verSpace(30.h),
                                        getCustomText(homePageController.ourServiceSupportList[index]["text"], 20.sp, black131313, weight: FontWeight.w600),
                                        verSpace(5.h),
                                        getCustomText(
                                          homePageController.ourServiceSupportList[index]["text1"],
                                          14.sp,
                                          black131313,
                                        ),
                                        verSpace(10.h),
                                        getCustomText(
                                          homePageController.ourServiceSupportList[index]["text2"],
                                          14.sp,
                                          black131313,
                                        ),
                                        verSpace(20.h),
                                      ],
                                    )),
                          ),
                          verSpace(50.h),
                        ],
                      ),
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(AppImages.watch6),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Column(
                      children: [
                        verSpace(60.h),
                        Text.rich(
                          textAlign: TextAlign.center,
                          TextSpan(
                            children: [
                              TextSpan(
                                text: StringFile.weWantTo,
                                style: TextStyle(
                                  fontFamily: 'YourFontFamily',
                                  // Replace with your font family
                                  fontSize: 25.sp,
                                  // Example font size, adjust as needed
                                  color: whiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: StringFile.democratise,
                                style: TextStyle(
                                  fontFamily: 'YourFontFamily',
                                  // Replace with your font family
                                  fontSize: 25.sp,
                                  // Example font size, adjust as needed
                                  color: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                  decorationColor: greyShade500,
                                  decorationThickness: 1.5,
                                ),
                              ),
                              TextSpan(
                                text: StringFile.watchCollecting,
                                style: TextStyle(
                                  fontFamily: 'YourFontFamily',
                                  // Replace with your font family
                                  fontSize: 25.sp,
                                  // Example font size, adjust as needed
                                  color: whiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: StringFile.accessible,
                                style: TextStyle(
                                  fontFamily: 'YourFontFamily',
                                  // Replace with your font family
                                  fontSize: 25.sp,
                                  // Example font size, adjust as needed
                                  color: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                  decorationColor: greyShade500,
                                  decorationThickness: 1.5,
                                ),
                              ),
                              TextSpan(
                                text: StringFile.toAll,
                                style: TextStyle(
                                  fontFamily: 'YourFontFamily',
                                  // Replace with your font family
                                  fontSize: 25.sp,
                                  // Example font size, adjust as needed
                                  color: whiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        verSpace(10.h),
                        getCustomText(StringFile.notSolely, 15.sp, backgroundColor, weight: FontWeight.w300),
                        verSpace(320.h),
                        Text.rich(
                          textAlign: TextAlign.center,
                          TextSpan(
                            children: [
                              TextSpan(
                                text: StringFile.because,
                                style: TextStyle(
                                  fontFamily: 'YourFontFamily',
                                  // Replace with your font family
                                  fontSize: 25.sp,
                                  // Example font size, adjust as needed
                                  color: whiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: StringFile.knowledge,
                                style: TextStyle(
                                  fontFamily: 'YourFontFamily',
                                  // Replace with your font family
                                  fontSize: 25.sp,
                                  // Example font size, adjust as needed
                                  color: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                  decorationColor: greyShade500,
                                  decorationThickness: 1.5,
                                ),
                              ),
                              TextSpan(
                                text: StringFile.isPower,
                                style: TextStyle(
                                  fontFamily: 'YourFontFamily',
                                  // Replace with your font family
                                  fontSize: 25.sp,
                                  // Example font size, adjust as needed
                                  color: whiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          // Adjust text alignment as needed
                        ),
                        verSpace(340.h),
                        getCustomText(StringFile.findOutMore, 15.sp, backgroundColor, weight: FontWeight.w300),
                        verSpace(20.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                          child: CustomAppButton(
                            text: StringFile.aboutUs,
                            color: backgroundColor,
                            textColor: black131313,
                            buttonTapped: () {
                              Get.toNamed(Pages.routeAboutUsPage);
                            },
                          ),
                        ),
                        verSpace(80.h),
                      ],
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    color: backgroundColor,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(
                              homePageController.joinData.length,
                              (index) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  verSpace(20.h),
                                  Container(
                                    height: 400.h,
                                    width: double.infinity.w,
                                    decoration: BoxDecoration(image: DecorationImage(image: AssetImage("${homePageController.joinData[index]["image"]}"), fit: BoxFit.cover)),
                                  ),
                                  verSpace(15.h),
                                  getCustomText(
                                    "${homePageController.joinData[index]["text"]}",
                                    15.sp,
                                    black131313,
                                  ),
                                  verSpace(10.h),
                                  getIvyPrestoCustomText(
                                    "${homePageController.joinData[index]["text1"]}",
                                    25.sp,
                                    black131313,
                                    weight: FontWeight.w500,
                                  ),
                                  verSpace(10.h),
                                  getCustomText(
                                    "${homePageController.joinData[index]["text2"]}",
                                    15.sp,
                                    black131313,
                                  ),
                                  verSpace(20.h),
                                ],
                              ),
                            ),
                          ),
                          verSpace(90.h),
                          Center(
                            child: getIvyPrestoCustomText(
                              StringFile.joinOurCommunity,
                              25.sp,
                              black131313,
                              weight: FontWeight.w500,
                            ),
                          ),
                          verSpace(60.h),
                          getIvyPrestoCustomText(
                            StringFile.futureGrailAccount,
                            24.sp,
                            black131313,
                            weight: FontWeight.w500,
                          ),
                          verSpace(20.h),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(
                              homePageController.futureGrailAccountList.length,
                              (index) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  verSpace(3.h),
                                  getCustomText(
                                    homePageController.futureGrailAccountList[index],
                                    15.sp,
                                    black131313,
                                    weight: FontWeight.w400,
                                  ),
                                  verSpace(3.h),
                                  if (index != homePageController.futureGrailAccountList.length - 1)
                                    Divider(
                                      color: taupeGray,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          verSpace(30.h),
                          CustomAppButton(
                            text: StringFile.signUp,
                            color: black131313,
                            textColor: backgroundColor,
                            buttonTapped: () async {
                              SharedPreferences preferences = await SharedPreferences.getInstance();
                              String? token = preferences.getString("token");
                              String userID = preferences.getString("UserID") ?? '';
                              (token == null || userID.isEmpty || await homePageController.isTokenExpired()) ? Get.toNamed(Pages.routeSignUpStep1) : getX.Get.snackbar("Sign Up", "You Are Already login", margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15), colorText: black131313, backgroundColor: whiteColor);
                            },
                          ),
                          verSpace(80.h),
                          getIvyPrestoCustomText(
                            StringFile.futureGrailNewsletter,
                            24.sp,
                            black131313,
                            weight: FontWeight.w500,
                          ),
                          verSpace(20.h),
                          Column(
                            key: auctionController.getNotifiedGlobalKey,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(
                              homePageController.futureGrailNewsletterList.length,
                              (index) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  verSpace(3.h),
                                  getCustomText(
                                    homePageController.futureGrailNewsletterList[index],
                                    15.sp,
                                    black131313,
                                    weight: FontWeight.w400,
                                  ),
                                  verSpace(3.h),
                                  if (index != homePageController.futureGrailNewsletterList.length - 1)
                                    Divider(
                                      color: taupeGray,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          verSpace(10.h),
                          Obx(
                            () => homePageController.isTextFieldVisible.value
                                ? Form(
                                    key: homePageController.formKey,
                                    child: PersonalInfoTextField(
                                      validator: (value) {
                                        if (value?.isEmpty ?? true) {
                                          return 'Please enter email address.';
                                        }
                                        return null;
                                      },
                                      hintText: StringFile.enterYourEmail,
                                      controller: homePageController.subscribeController,
                                      focusedBorderColor: false,
                                      enabledBorder: true,
                                      fontWeight: FontWeight.w400,
                                      title: '',
                                    ),
                                  )
                                : Container(),
                          ),
                          verSpace(30.h),
                          CustomAppButton(
                            text: StringFile.subscribe,
                            color: backgroundColor,
                            textColor: black131313,
                            border: Border.all(color: black131313, width: 1),
                            buttonTapped: () {
                              homePageController.isTextFieldVisible.value = true;

                              if (homePageController.formKey.currentState?.validate() ?? false) {
                                homePageController.subscribeApi(context);
                              }
                            },
                          ),
                          verSpace(80.h),
                        ],
                      ),
                    ),
                  ),
                  const FooterBarMobile(),
                ],
              ),
            ),

            Obx(
              () {
                return homePageController.isAppBarVisible.value
                    ? Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: AnimatedOpacity(
                          opacity: homePageController.isAppBarVisible.value ? 1.0 : 0.0, // Controls visibility
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            color: backgroundColor,
                            child: CommonAppBar1(
                              scaffoldKey: _scaffoldKey,
                              scrollController: _scrollController,
                            ),
                          ), // Replace AppBar with CommonAppBar1
                        ),
                      )
                    : Column(
                        children: [
                          Container(
                            color: black131313,
                            height: 23.0, // Adjust height as needed
                            child: Marquee(
                              text: StringFile.browseOurAuctionCatalogue.toUpperCase(),
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w400, fontSize: 11.sp, fontFamily: 'NeueHaasDisplayRoman'),
                              blankSpace: 20.0, // Space between repeated texts
                              velocity: 20.0, // Speed of the marquee
                              // pauseAfterRound: Duration(
                              //     seconds:
                              //         1), // Pause duration at the end of each scroll
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: 16.0.w, right: 16.w, top: 20.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  onTap: () {
                                    _scaffoldKey.currentState?.openDrawer();
                                  },
                                  child: getAssetImage(AppImages.navBar, 20.w, 20.h),
                                ),
                                SvgPicture.asset(
                                  AppImages.logoImage,
                                  height: 28.h,
                                  width: 172.w,
                                ),
                                InkWell(
                                  onTap: () async {
                                    _handleButtonTap();
                                  },
                                  child: getAssetImage(AppImages.profilePic, 20.w, 20.h),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
              },
            )
          ],
        ),
      ),
    );
  }
}
