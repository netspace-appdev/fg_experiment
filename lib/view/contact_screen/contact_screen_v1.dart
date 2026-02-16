import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/controller/home_controller/home_page_controller_v1.dart';
import 'package:shaerylproject/controller/service_controller/service_controller_v1.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controller/events_controller/events_controller.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/widgets/common_app_bar.dart' as commonAppBar;
import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';
class ContactScreenV1 extends StatelessWidget {
  ContactScreenV1({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  final EventsController eventsController = Get.put(EventsController());
  @override
  Widget build(BuildContext context) {


    return SafeArea(
      child: Scaffold(

        backgroundColor: backgroundColor,
        key: _scaffoldKey,
        appBar: commonAppBar.CommonAppBar1(
          scaffoldKey: _scaffoldKey,
          scrollController: _scrollController,
        ),
        drawer: Drawer(
          width: double.infinity,
          backgroundColor: black131313,
          child: const commonAppBar.DrawerOpen(),
        ),
        body: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            children: [
              verSpace(28.h),
              Container(
                height: 450.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(AppImages.contactPageImage),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 17.0.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      getIvyPrestoCustomText(StringFile.yourPlatformOfChoice, 25.sp, whiteColor, textAlign: TextAlign.center),
                      verSpace(40.h),
                      getCustomText(StringFile.weAreAnOnlineHouse, 15.sp, whiteColor, textAlign: TextAlign.start),
                    ],
                  ),
                ),
              ),
              verSpace(
                20.h,
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: getIvyPrestoCustomText(
                        StringFile.connectWithUs,
                        32.sp,
                        black131313,
                      ),
                    ),
                    verSpace(
                      20.h,
                    ),
                    getCustomText(
                      '${StringFile.email} : ',
                      18.sp,
                      black131313,
                      weight: FontWeight.w600,
                    ),
                    verSpace(15.h),
                    Column(
                      children: List.generate(
                        eventsController.connectWithUsList.length,
                            (index) {
                          void email() async {
                            final Uri emailUri = Uri(
                              scheme: 'mailto',
                              path: eventsController.connectWithUsList[index]['emailId'],
                            );
                            if (await canLaunch(emailUri.toString())) {
                              await launch(emailUri.toString());
                            } else {
                              throw 'Could not launch $emailUri';
                            }
                          }

                          return Padding(
                            padding: EdgeInsets.only(bottom: 10.0.h),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                SizedBox(
                                  width: 140.w,
                                  child: getCustomText(
                                    '${eventsController.connectWithUsList[index]['title']} : ',
                                    15.sp,
                                    black131313,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => email(),
                                  child: getCustomText(
                                    eventsController.connectWithUsList[index]['emailId'],
                                    15.sp,
                                    black131313,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Get.toNamed(Pages.routeAboutUsPage);
                      },
                      child: getCustomText(
                        StringFile.expertContacts,
                        16.sp,
                        black131313,
                        weight: FontWeight.w500,
                        textDecoration: TextDecoration.underline,
                        decorationColor: black131313,
                        decorationThickness: 1.5,
                      ),
                    ),
                    verSpace(
                      30.h,
                    ),
                    getCustomText(
                      StringFile.contactUs,
                      18.sp,
                      black131313,
                      weight: FontWeight.w600,
                    ),
                    verSpace(15.h),
                    Row(
                      children: [
                        getCustomText(
                          StringFile.phoneAndWhatsApp,
                          15.sp,
                          black131313,
                        ),
                        getCustomText(
                          '+65 8803 2217',
                          15.sp,
                          black131313,
                        ),
                      ],
                    ),
                    verSpace(10.h),
                    Text.rich(
                      textAlign: TextAlign.start,
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${StringFile.address} : ',
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: black131313,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          TextSpan(
                            text: '100E Pasir Panjang Road B&D Building, #03-01/03-02 Singapore 118521',
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: black131313,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    verSpace(5.h),
                    getCustomText(
                      'Free Parking Available at Our Carpark',
                      13.sp,
                      black131313,
                    ),
                    verSpace(10.h),
                    InkWell(
                      onTap: () {
                        Get.toNamed(Pages.routeAboutUsPage);
                      },
                      child: getCustomText(
                        StringFile.expertContacts,
                        16.sp,
                        black131313,
                        weight: FontWeight.w500,
                        textDecoration: TextDecoration.underline,
                        decorationColor: black131313,
                        decorationThickness: 1.5,
                      ),
                    ),
                    verSpace(
                      30.h,
                    ),
                    getCustomText(
                      StringFile.visitUs,
                      18.sp,
                      black131313,
                      weight: FontWeight.w600,
                    ),
                    verSpace(10.h),
                    getCustomText(
                      StringFile.museumTours,
                      15.sp,
                      black131313,
                    ),
                    verSpace(10.h),
                    Row(
                      children: [
                        getCustomText(
                          StringFile.appointmentBooking,
                          15.sp,
                          black131313,
                        ),
                        horSpace(10.w),
                        CustomAppButton(
                          height: 45.h,
                          horizontal: 10.w,
                          checkVertical: true,
                          text: StringFile.planYourVisit,
                          color: black131313,
                          textColor: backgroundColor,
                          buttonTapped: () async {
                            final url = StringFile.planYourVisitOpenLink;
                            if (await canLaunch(url)) {
                              await launch(url, forceWebView: true, enableJavaScript: true);
                            } else {
                              throw 'Could not launch $url';
                            }
                          },
                        ),
                      ],
                    ),
                    verSpace(
                      30.h,
                    ),
                    getCustomText(
                      StringFile.officeHours,
                      18.sp,
                      black131313,
                      weight: FontWeight.w600,
                    ),
                    verSpace(10.h),
                    getCustomText(
                      StringFile.time,
                      15.sp,
                      black131313,
                    ),
                    verSpace(30.h),
                    getCustomText(
                      StringFile.duringLiveAuctions,
                      18.sp,
                      black131313,
                      weight: FontWeight.w600,
                    ),
                    verSpace(10.h),
                    getCustomText(
                      StringFile.time1,
                      15.sp,
                      black131313,
                    ),
                    verSpace(35.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: CustomAppButton(
                        text: StringFile.goToOur,
                        color: black131313,
                        textColor: backgroundColor,
                        buttonTapped: () {
                          Get.toNamed(Pages.routeFaqPage);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              verSpace(
                80.h,
              ),
              const FooterBarMobile(),
            ],
          ),
        ),
      ),

    );
  }



}