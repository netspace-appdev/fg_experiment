import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/controller/sign_up_controller/sign_up_controller.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/view/home_mobile_screen/home_page.dart';
import 'package:shaerylproject/view/sign_up_screen/sign_up_step_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../utils/widgets/custom_widgets.dart';
import '../../controller/home_controller/home_controller.dart';
import '../../controller/home_controller/home_page_controller_v1.dart';
import '../../routes/navigation_routes.dart';
import '../app_images/app_images.dart';
import '../constants/constants.dart';

class FooterBarMobile extends StatefulWidget {
  const FooterBarMobile({super.key});

  @override
  State<FooterBarMobile> createState() => _FooterBarMobileState();
}

class _FooterBarMobileState extends State<FooterBarMobile> {

  final SignUpController signUpController = Get.put(SignUpController());
  final HomePageControllerV1 homePageControllerV1=Get.find();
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

  String? token;
  Future<void> _handleButtonTap() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    token = preferences.getString("token") ?? '';
    printMyLog("Token===$token");
    if (token!.isEmpty || userID.isEmpty || await homePageControllerV1.isTokenExpired()) {
      Get.toNamed(Pages.routeLoginPage);
    } else {
      Get.toNamed(
        Pages.routeHomev1,
      );
    }
  }

  Future<void> _handleButtonTap1() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    token = preferences.getString("token") ?? '';
    print("Token: $token");

    if (token!.isEmpty || userID.isEmpty || await homePageControllerV1.isTokenExpired()) {
      Get.toNamed(Pages.routeLoginPage);
    } else {
      // Check if the current route is already the HomeScreen
      if (Get.currentRoute == Pages.routeHomev1) {//routeHome

        //Get.to(const HomeScreen(index: 0));
        Get.to(Pages.routeHomev1);

      } else {
        printMyLog('currentRoute ==> ${Get.currentRoute}');
        Get.toNamed(Pages.routeHomev1);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: black131313,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 50.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    getCustomText(
                      "Sitemap",
                      14.sp,
                      taupeGray,
                      weight: FontWeight.w500,
                    ),
                    SizedBox(height: 15.h),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(
                          homePageControllerV1.sitemapList.length,
                          (index) => Padding(
                            padding: EdgeInsets.only(bottom: 5.w),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () async {
                                    // // Get.toNamed(
                                    // //     homePageController.footerRouteMap[index] ?? Pages.routeDefaultPage);
                                    // String routeName =
                                    //     homePageController.footerRouteMap[
                                    //             homePageController
                                    //                 .sitemapList[index]] ??
                                    //         Pages.routeDefaultPage;
                                    //
                                    // print('Navigating to route: $routeName');
                                    // Get.toNamed(routeName);
                                    // Check if the current item is "login" and handle it separately
                                    String itemName = homePageControllerV1.sitemapList[index];
                                    String routeName;

                                    if (itemName == StringFile.login) {
                                      // Set the route specifically for login
                                      await _handleButtonTap1();
                                      // routeName = Pages.routeLoginPage;
                                    } else {
                                      // Use the route from footerRouteMap or default if not found
                                      routeName = homePageControllerV1.footerRouteMap[itemName] ?? Pages.routeDefaultPage;
                                      print('Navigating to route: $routeName');
                                      Get.toNamed(routeName);
                                    }
                                  },
                                  child: getCustomText(
                                    homePageControllerV1.sitemapList[index],
                                    15.sp,
                                    backgroundColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                  ],
                ),
                SizedBox(width: 120.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    getCustomText(
                      "Account",
                      14.sp,
                      taupeGray,
                      weight: FontWeight.w500,
                    ),
                    SizedBox(height: 15.h),
                    Padding(
                      padding: EdgeInsets.only(bottom: 5.w),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              if (Get.currentRoute == Pages.routeSignUpStep1) {
                                Get.to(const SignUpStep1Screen(index: 0));
                                printMyLog('currentRoute==>${Get.currentRoute}');
                                // If already on HomeScreen, navigate with the argument to scroll
                              } else {
                                printMyLog('currentRoute ==> ${Get.currentRoute}');
                                Get.toNamed(Pages.routeSignUpStep1);
                              }
                              Get.toNamed(Pages.routeSignUpStep1);
                            },
                            child: getCustomText(
                              StringFile.signup1,
                              14.sp,
                              backgroundColor,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 50.h),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                getCustomText(
                  StringFile.contact,
                  14.sp,
                  taupeGray,
                  weight: FontWeight.w500,
                ),
                SizedBox(height: 15.h),
                Row(
                  children: [
                    getAssetImage(AppImages.emailLogo, 19, 19),
                    horSpace(8.w),
                    InkWell(
                      onTap: () => _email(),
                      child: getCustomText(
                        StringFile.emailId,
                        14.sp,
                        backgroundColor,
                        weight: FontWeight.w500,
                        textDecoration: TextDecoration.underline,
                        decorationColor: backgroundColor,
                        decorationThickness: 1.5,
                      ),
                    ),
                  ],
                ),
                verSpace(7.h),
                Row(
                  children: [
                    getAssetImage(AppImages.phoneLogo, 19, 19),
                    horSpace(8.w),
                    getCustomText(
                      StringFile.number,
                      14.sp,
                      backgroundColor,
                      weight: FontWeight.w500,
                    ),
                  ],
                ),
                verSpace(7.h),
                Row(
                  children: [
                    getAssetImage(AppImages.instagramLogo, 19.03, 19.03),
                    horSpace(8.w),
                    InkWell(
                      onTap: () async {
                        final url = StringFile.instagramLink;
                        if (await canLaunch(url)) {
                          await launch(url, forceWebView: true, enableJavaScript: true);
                        } else {
                          throw 'Could not launch $url';
                        }
                      },
                      child: getCustomText(
                        StringFile.instagram,
                        14.sp,
                        backgroundColor,
                        weight: FontWeight.w500,
                        textDecoration: TextDecoration.underline,
                        decorationColor: backgroundColor,
                        decorationThickness: 1.5,
                      ),
                    ),
                  ],
                ),
                verSpace(7.h),
                Row(
                  children: [
                    getAssetImage(AppImages.youtubeLogo, 19.03, 19.03),
                    SizedBox(width: 6.w),
                    InkWell(
                      onTap: () async {
                        final url = StringFile.youTubeLink;
                        if (await canLaunch(url)) {
                          await launch(url, forceWebView: true, enableJavaScript: true);
                        } else {
                          throw 'Could not launch $url';
                        }
                      },
                      child: getCustomText(
                        StringFile.youtube,
                        14.sp,
                        backgroundColor,
                        weight: FontWeight.w500,
                        textDecoration: TextDecoration.underline,
                        decorationColor: backgroundColor,
                        decorationThickness: 1.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 60.h),
            getCustomText(
              StringFile.address,
              14.sp,
              taupeGray,
              weight: FontWeight.w500,
            ),
            SizedBox(height: 15.h),
            getCustomText(
              StringFile.addressName,
              14.sp,
              backgroundColor,
              weight: FontWeight.w400,
            ),
            getCustomText(
              "(${StringFile.freeParking})",
              14.sp,
              backgroundColor,
              weight: FontWeight.w400,
            ),
            SizedBox(height: 70.h),
            InkWell(
              onTap: () {
                Get.toNamed(Pages.routePrivacyPolicy);
              },
              child: getCustomText(
                StringFile.privacyPolicy,
                14.sp,
                backgroundColor,
                weight: FontWeight.w400,
                textDecoration: TextDecoration.underline,
                decorationColor: backgroundColor,
                decorationThickness: 1.5,
              ),
            ),
            SizedBox(height: 40.h),
            InkWell(
              onTap: () {
                Get.toNamed(Pages.routeTermsAndConditions);
              },
              child: getCustomText(
                StringFile.termsAndConditions,
                14.sp,
                backgroundColor,
                weight: FontWeight.w400,
                textDecoration: TextDecoration.underline,
                decorationColor: backgroundColor,
                decorationThickness: 1.5,
              ),
            ),
            SizedBox(height: 40.h),
            getCustomText(
              StringFile.futureGrailAll,
              14.sp,
              backgroundColor,
              weight: FontWeight.w400,
            ),
            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }
}
