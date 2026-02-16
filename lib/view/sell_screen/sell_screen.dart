import 'package:shaerylproject/controller/sell_controller/sell_controller.dart';
import 'package:shaerylproject/controller/service_controller/service_controller_v1.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/controller/home_controller/home_controller.dart';

import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';

class SellScreen extends StatefulWidget {
  const SellScreen({super.key});

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  final ScrollController _scrollController = ScrollController();
  //final HomePageController homePageController = Get.put(HomePageController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final SellPageController sellPageController = Get.put(SellPageController());
  final formKey = GlobalKey<FormState>();
  bool isAtTop = true;
  ServicesControllerV1 servicesControllerV1 =Get.put(ServicesControllerV1());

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

  GlobalKey getAnEstimateGlobalKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    //scroll code
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
       _scrollController.addListener(() {
      // Check if user scrolled down or up
      setState(() {
        // isAtTop = _scrollController.position.pixels == 0;
        isAtTop = _scrollController.position.pixels == 10;
      });
    });
    _scrollController.addListener(_scrollListener);
    });
  }
  // void scrollToBottom() {
  //   _scrollController.animateTo(
  //     _scrollController.position.maxScrollExtent,
  //     duration: const Duration(milliseconds: 500),
  //     curve: Curves.easeInOut,
  //   );
  // }

  // void scrollToTop() {
  //   _scrollController.animateTo(
  //     // 0,
  //     10,
  //     duration: const Duration(milliseconds: 500),
  //     curve: Curves.easeInOut,
  //   );
  // }
  void _scrollListener() {
    // Update state only when crossing the threshold
    final bool newIsAtTop = _scrollController.offset <= _scrollController.position.minScrollExtent + 10;
    if (newIsAtTop != isAtTop) {
      setState(() {
        isAtTop = newIsAtTop;
      });
    }
  }
   void scrollToBottom() {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      ).then((_) {
        setState(() => isAtTop = false);
      });
    }

    void scrollToTop() {
      _scrollController.animateTo(
        0, // Scroll to absolute top
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      ).then((_) {
        setState(() => isAtTop = true);
      });
    }

  //scroll code
  void _startAnimating() {
    // Method to reset scroll position if called later
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(10); // Reset scroll position to top
    }
  }

  //scroll code
  @override
  void dispose() {
     _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      key: _scaffoldKey,
      appBar: CommonAppBar1(
        scaffoldKey: _scaffoldKey,
        scrollController: _scrollController,
      ),
      drawer: Drawer(
        width: double.infinity,
        backgroundColor: black131313,
        child: const DrawerOpen(),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Form(
          key: formKey,
          child: Column(
            children: [
              verSpace(20.h),
              Container(
                key: getAnEstimateGlobalKey,
                // height: 490.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: black131313,
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(AppImages.sellImage),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      verSpace(170.h),
                      getIvyPrestoCustomText(
                        StringFile.sell,
                        40.sp,
                        whiteColor,
                      ),
                      verSpace(20.h),
                      getCustomText(StringFile.ourTeam, 17.sp, whiteColor, styles: FontStyle.italic, font: 'NeueHaasDisplay'),
                      verSpace(60.h),
                      CustomAppButton(
                        text: StringFile.getMyValuation,
                        textColor: black131313,
                        border: Border.all(color: backgroundColor, width: 1),
                        buttonTapped: () {
                          Get.toNamed(Pages.routeSellYourWatch);
                        },
                        color: whiteColor,
                      ),
                      verSpace(70.h),
                    ],
                  ),
                ),
              ),
              verSpace(50.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    verSpace(60.h),
                    getCustomText(
                      StringFile.aSaSELLER,
                      14.sp,
                      black131313,
                      weight: FontWeight.w300,
                    ),
                    verSpace(20.h),
                    getIvyPrestoCustomText(
                      StringFile.receiveAFairValuation,
                      30.sp,
                      black131313,
                    ),
                    verSpace(20.h),
                    getCustomText(
                      StringFile.sellingPreOwned,
                      14.sp,
                      black131313,
                      weight: FontWeight.w300,
                    ),
                    verSpace(15.h),
                    Divider(color: taupeGray),
                    verSpace(20.h),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(
                        homePageControllerV1.aSaSELLERList.length,
                        (index) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                getIvyPrestoCustomText("${homePageControllerV1.aSaSELLERList[index]["num"]}", 45.sp, black131313),
                                horSpace(20.w),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 8.h),
                                    child: getCustomText("${homePageControllerV1.aSaSELLERList[index]["text"]}", 20.sp, black131313, font: 'NeueHaasDisplay', weight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            verSpace(20.h),
                            Padding(
                              padding: EdgeInsets.only(left: 4.0.w),
                              child: getCustomText(
                                "${homePageControllerV1.aSaSELLERList[index]["text1"]}",
                                14.sp,
                                black131313,
                              ),
                            ),
                            verSpace(25.h),
                            InkWell(
                              onTap: () {
                                switch (index) {
                                  case 0:
                                    scrollToTabPosition(getAnEstimateGlobalKey);
                                    break;
                                  case 1:
                                    Get.toNamed(Pages.routeServices);
                                    break;
                                  case 2:
                                    Get.toNamed(Pages.routeFaqPage);
                                    break;
                                  default:
                                    break;
                                }
                              },
                              child: getCustomText("${homePageControllerV1.aSaSELLERList[index]["text2"]}", 13.sp, black131313, decorationThickness: 1.2, decorationColor: black131313, textDecoration: TextDecoration.underline),
                            ),
                            verSpace(40.h),
                          ],
                        ),
                      ),
                    ),
                    Divider(color: taupeGray),
                    verSpace(30.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: getCustomText(
                        StringFile.weOfferOneOf,
                        15.sp,
                        black131313,
                      ),
                    ),
                    verSpace(80.h),
                  ],
                ),
              ),
              Container(
                height: 250.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppImages.sellFrameImage),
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
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(
                              servicesControllerV1.howToSellList.length,
                              (index) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  verSpace(40.h),
                                  getCustomText(
                                    servicesControllerV1.howToSellList[index]["text"],
                                    14.sp,
                                    taupeGray,
                                  ),
                                  verSpace(30.h),
                                  getIvyPrestoCustomText(
                                    "${servicesControllerV1.howToSellList[index]["text1"]}",
                                    25.sp,
                                    backgroundColor,
                                    weight: FontWeight.w600,
                                    letterSpacing: 2.4,
                                    height: 1.4,
                                  ),
                                  verSpace(20.h),
                                  getCustomText(
                                    "${servicesControllerV1.howToSellList[index]["text2"]}",
                                    14.sp,
                                    backgroundColor,
                                  ),
                                  verSpace(10.h),
                                ],
                              ),
                            ),
                          ),
                          verSpace(10.h),
                          getCustomText(
                            StringFile.duringAppraisals,
                            14.sp,
                            backgroundColor,
                          ),
                          verSpace(20.h),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(
                              servicesControllerV1.duringList.length,
                              (index) => Padding(
                                padding: EdgeInsets.only(bottom: 4.0.h),
                                child: getCustomText(
                                  servicesControllerV1.duringList[index],
                                  14.sp,
                                  backgroundColor,
                                ),
                              ),
                            ),
                          ),
                          verSpace(70.h),
                          CustomAppButton(
                            text: StringFile.getYourValuation.toUpperCase(),
                            textColor: whiteColor,
                            border: Border.all(color: backgroundColor, width: 1),
                            buttonTapped: () {
                              Get.toNamed(Pages.routeSellYourWatch);
                            },
                            color: Colors.transparent,
                          ),
                          verSpace(80.h),
                        ],
                      ),
                    ),
                    verSpace(100.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: getIvyPrestoCustomText(
                              StringFile.followOurJourney,
                              30.sp,
                              backgroundColor,
                              weight: FontWeight.w600,
                            ),
                          ),
                          verSpace(20.h),
                          Center(
                            child: getIvyPrestoCustomText(
                              StringFile.stayConnected,
                              17.sp,
                              backgroundColor,
                              weight: FontWeight.w400,
                            ),
                          ),
                          verSpace(30.h),
                          TextFormField(
                            controller: sellPageController.subscribeEmailController,
                            validator: (value) => getEmailValidation(value),
                            style: TextStyle(color: backgroundColor, fontSize: 14.sp, fontWeight: FontWeight.w400),
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: backgroundColor, // Change this to your desired color
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: backgroundColor, // Change this to your desired color
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: backgroundColor, // Change this to your desired color
                                ),
                              ),
                              hintText: StringFile.enterYourEmail,
                              hintStyle: TextStyle(
                                color: taupeGray,
                                fontSize: 14.sp,
                              ),
                            ),
                          ),
                          verSpace(30.h),
                          CustomAppButton(
                            height: 60.h,
                            text: StringFile.subscribe.toUpperCase(),
                            color: Colors.transparent,
                            checkVertical: true,
                            border: Border.all(color: whiteColor),
                            textColor: backgroundColor,
                            buttonTapped: () {
                              if (formKey.currentState?.validate() ?? false) {
                                sellPageController.subscribeApi(context);
                              }
                            },
                          )
                        ],
                      ),
                    ),
                    verSpace(120.h),
                  ],
                ),
              ),
              const FooterBarMobile(),
            ],
          ),
        ),
      ),
      // floatingActionButton: AnimatedSwitcher(
      //   duration: const Duration(milliseconds: 300),
      //   transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
      //   child: FloatingActionButton(
      //     key: ValueKey<bool>(isAtTop),
      //     onPressed: isAtTop ? scrollToBottom : scrollToTop,
      //     backgroundColor: Colors.black,
      //     shape: RoundedRectangleBorder(
      //       borderRadius: BorderRadius.circular(30), // Gives it a rounded pill shape
      //     ),
      //     elevation: 8,
      //     splashColor: Colors.white,
      //     child: Icon(
      //       isAtTop ? Icons.arrow_downward : Icons.arrow_upward,
      //       color: Colors.white,
      //       size: 28, // Slightly larger icon
      //     ),
      //   ),
      
      // ),
       floatingActionButton: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: FloatingActionButton(
            key: ValueKey<bool>(isAtTop),
            onPressed: () {
              if (isAtTop) {
                scrollToBottom();
              } else {
                scrollToTop();
              }
            },
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 8,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                key: ValueKey<bool>(isAtTop),
                isAtTop ? Icons.arrow_downward : Icons.arrow_upward,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
    );
  }
}
