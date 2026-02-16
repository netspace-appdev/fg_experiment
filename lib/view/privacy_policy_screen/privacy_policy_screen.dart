import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import '../../controller/events_controller/events_controller.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final EventsController eventsController = Get.put(EventsController());
  final ScrollController _scrollController = ScrollController();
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
        child: Column(
          children: [
            verSpace(15.h),
            Container(
              width: double.infinity,
              color: black131313,
              padding: EdgeInsets.symmetric(vertical: 100.h, horizontal: 20.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  getIvyPrestoCustomText(
                    StringFile.privacyPolicy,
                    48.sp,
                    whiteColor,
                    letterSpacing: 1.2,
                    weight: FontWeight.w900,
                    textAlign: TextAlign.center,
                  ),
                  verSpace(20.h),
                  Center(
                    child: getIvyPrestoCustomText(
                      StringFile.pleaseRead.toUpperCase(),
                      30.sp,
                      whiteColor,
                      weight: FontWeight.w500,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            verSpace(30.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  getCustomText(
                    StringFile.interpretationAndDefinitions,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.interpretation,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.definitions,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.forThePurposes,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.acknowledgement,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.theseAreThe,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.promotions,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.anyPromotions,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.userAccounts,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.whenYou,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.thirdPartySocialMediaService,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.youAgree,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.intellectualProperty,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.theServiceAndIts,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.yourFeedbackToUs,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.youAssignAll,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.linksToOtherWebsites,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.ourService,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.termination,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.weMay,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.asIsAndAsAvailable,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.notwithstanding,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.limitationOfLiability,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.theServiceIsProvided,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.governingLaw,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.theLawsOfTheCountry,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.disputesResolution,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.ifYouHaveAnyConcern,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.severabilityAndWaiver,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.severability,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.waiver,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.exceptAsProvidedHerein,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.translationInterpretation,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.theseTermsAndConditions,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                  getCustomText(
                    StringFile.changesToTheseTermsAndConditions,
                    25.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    StringFile.weReserveTheRight,
                    16.sp,
                    coolGray,
                  ),
                  verSpace(30.h),
                ],
              ),
            ),
            verSpace(
              40.h,
            ),
            Container(
              width: double.infinity,
              color: black131313,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Column(
                  children: [
                    verSpace(100.h),
                    getCustomText(
                      StringFile.followOurJourney.toUpperCase(),
                      30.sp,
                      whiteColor,
                      weight: FontWeight.w500,
                    ),
                    verSpace(10.h),
                    Center(
                      child: getCustomText(
                        StringFile.stayConnected.toUpperCase(),
                        17.sp,
                        backgroundColor,
                        weight: FontWeight.w400,
                      ),
                    ),
                    verSpace(40.h),
                    TextFormField(
                      controller: eventsController.emailController,
                      validator: (value) => getEmailValidation(value),
                      style: TextStyle(color: backgroundColor, fontSize: 14.sp, fontWeight: FontWeight.w400),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: whiteColor, // Change this to your desired color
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
                      buttonTapped: () {},
                    ),
                    verSpace(100.h),
                  ],
                ),
              ),
            ),
            verSpace(
              80.h,
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: getCustomText(
                      StringFile.connectWithUs,
                      35.sp,
                      black131313,
                      weight: FontWeight.w600,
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
                      4,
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
                                width: 120.w,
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: 120.w,
                        child: getCustomText(
                          'Events : ',
                          15.sp,
                          black131313,
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          final Uri emailUri = Uri(
                            scheme: 'mailto',
                            path: StringFile.eventsEmailId,
                          );
                          if (await canLaunch(emailUri.toString())) {
                            await launch(emailUri.toString());
                          } else {
                            throw 'Could not launch $emailUri';
                          }
                        },
                        child: getCustomText(
                          StringFile.eventsEmailId,
                          15.sp,
                          black131313,
                        ),
                      ),
                    ],
                  ),
                  verSpace(10.h),
                  getCustomText(
                    'Expert Contacts',
                    16.sp,
                    black131313,
                    weight: FontWeight.w500,
                    decorationThickness: 1.2,
                    decorationColor: black131313,
                    textDecoration: TextDecoration.underline,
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
                            fontSize: 13.sp,
                            color: black131313,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        TextSpan(
                          text: '100E Pasir Panjang Road B&D Building, #03-01/03-02 Singapore 118521 Free Parking Available at Our Carpark',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: black131313,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    // Adjust text alignment as needed
                  ),
                  verSpace(10.h),
                  getCustomText(
                    'Free Parking Available at Our Carpark',
                    15.sp,
                    black131313,
                  ),
                  verSpace(10.h),
                  getCustomText(
                    'Expert Contacts',
                    16.sp,
                    black131313,
                    weight: FontWeight.w500,
                    decorationThickness: 1.2,
                    decorationColor: black131313,
                    textDecoration: TextDecoration.underline,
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
                  verSpace(
                    30.h,
                  ),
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
                  CustomAppButton(
                    text: 'Go TO FAQ',
                    color: black131313,
                    textColor: backgroundColor,
                    buttonTapped: () {
                      Get.toNamed(Pages.routeFaqPage);
                    },
                  ),
                ],
              ),
            ),
            verSpace(
              60.h,
            ),
            const FooterBarMobile(),
          ],
        ),
      ),
    );
  }
}
