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
import '../../controller/CommonAppBar1Controller/CommonAppBar1Controller.dart';
import '../../controller/auction_controller/auction_video_controller.dart';
import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../controller/drawer_controller_v1/drawer_controller_v1.dart';
import '../../controller/home_controller/home_controller.dart';
import '../../routes/navigation_routes.dart';
import '../../view/home_mobile_screen/home_page.dart';
import '../app_images/app_images.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../view/login_screen/login_screen.dart';
import '../../controller/auction_controller/auction_controller_v1.dart';


final HomePageControllerV1 homePageControllerV1=Get.find();

final ProductController productController = Get.find();
final LoginController loginController = Get.find();
final AuctionControllerV1 controller = Get.find();

class CommonAppBar1 extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final ScrollController scrollController;
  final bool colorCheck;
  final void Function()? onTap;

  const CommonAppBar1({
    super.key,
    required this.scaffoldKey,
    required this.scrollController,
    this.colorCheck = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CommonAppBar1Controller(scrollController: scrollController));

    return SizedBox(
      height: 84.h,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            ///  Marquee controlled by `isAppBarVisible`
            Obx(() {
              return controller.isAppBarVisible.value
                  ? const SizedBox()
                  : Container(
                color: black131313,
                height: 22.0.h,
                child: Marquee(
                  text: StringFile.browseOurAuctionCatalogue.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                  ),
                  blankSpace: 20.0,
                  velocity: 50.0,
                  pauseAfterRound: const Duration(seconds: 1),
                ),
              );
            }),

            ///  AppBar Row
            Container(
              height: 58.h,
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /// Drawer Button
                  InkWell(
                    onTap: () => scaffoldKey.currentState?.openDrawer(),
                    child: getAssetImage(
                      AppImages.navBar,
                      20.w,
                      20.h,
                      color: colorCheck ? backgroundColor : black131313,
                    ),
                  ),

                  /// Logo
                  InkWell(
                    onTap: () {
                      auctionController.showCatalogueAuctionWidget.value = true;
                      auctionController.selectedTab.value = 'calendar';
                      auctionController.selectedAuction.value = 0;
                      HomePageControllerV1 homePageControllerV1 = Get.find();
                      //homePageControllerV1.currentIndex.value=0;
                      Get.toNamed(Pages.routeHomev1);
                    },
                    child: SvgPicture.asset(
                      AppImages.appLogo,
                      height: 28.h,
                      width: 172.w,
                      color: colorCheck ? backgroundColor : black131313,
                    ),
                  ),

                  /// Profile Button
                  InkWell(
                    onTap: () => controller.handleButtonTap(context),
                    child: getAssetImage(
                      AppImages.profilePic,
                      20.w,
                      20.h,
                      color: colorCheck ? backgroundColor : black131313,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(80.h);
}



class DrawerOpen extends StatelessWidget {
  final void Function()? onTap;
  const DrawerOpen({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final DrawerControllerV1 controller = Get.find();

    return GestureDetector(
      onTap: onTap,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          /// Header Section
          Padding(
            padding: EdgeInsets.only(top: 50.h, right: 16.w, left: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// Close Button
                InkWell(
                  onTap: () => Get.back(),
                  child: Icon(Icons.close, color: backgroundColor),
                ),

                /// Logo
                InkWell(
                  onTap: () {
                    if (Get.currentRoute == Pages.routeHomev1) {
                      Get.toNamed(Pages.routeHomev1);
                    } else {
                      Get.toNamed(Pages.routeHomev1);
                    }
                  },
                  child: SvgPicture.asset(
                    AppImages.logoImage,
                    height: 28.h,
                    width: 172.w,
                  ),
                ),

                /// Profile Button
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

          /// Drawer Menu Items
          ...homePageControllerV1.drawerList.map((item) {
            return ListTile(
              title: getCustomText(item, 20.sp, backgroundColor),
              onTap: () async {
                // if(item == StringFile.auctionv1){
                //     controller.showCatalogueAuctionWidget.value = true;
                //   }
                controller.handleDrawerItemTap(item, context);
              } 
            );
          }).toList(),

          verSpace(50.h),

          /// Footer Section
          Padding(
            padding: EdgeInsets.only(bottom: 50.h, right: 16.w, left: 16.w),
            child: Row(
              children: [
                /// Address + Parking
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

                /// Contact Info + Social Links
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => controller.email(),
                        child: getCustomText(
                          StringFile.emailId,
                          13.sp,
                          backgroundColor,
                          weight: FontWeight.w500,
                          textDecoration: TextDecoration.underline,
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
                        onTap: () => controller.openInstagram(),
                        child: getCustomText(
                          StringFile.instagram,
                          13.sp,
                          backgroundColor,
                          weight: FontWeight.w500,
                          textDecoration: TextDecoration.underline,
                        ),
                      ),
                      verSpace(7.h),
                      InkWell(
                        onTap: () => controller.openYouTube(),
                        child: getCustomText(
                          StringFile.youtube,
                          13.sp,
                          backgroundColor,
                          weight: FontWeight.w500,
                          textDecoration: TextDecoration.underline,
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

