import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/controller/home_controller/home_page_controller_v1.dart';
import 'package:shaerylproject/controller/service_controller/service_controller_v1.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/widgets/common_app_bar.dart' as commonAppBar;
import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';
class ServicesScreenV1 extends StatelessWidget {
  ServicesScreenV1({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  ServicesControllerV1 servicesControllerV1 =Get.find();
  HomePageControllerV1 homePageControllerV1 =Get.find();
  @override
  Widget build(BuildContext context) {


    return SafeArea(
      child: Scaffold(

        key: _scaffoldKey,

        drawer: Drawer(
          width: double.infinity,
          backgroundColor: black131313,
          child: const commonAppBar.DrawerOpen(),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                commonAppBar.CommonAppBar1(
                  scaffoldKey: _scaffoldKey,
                  scrollController: _scrollController,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: servicesControllerV1.scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        verSpace(60.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: getIvyPrestoCustomText(
                                  StringFile.services,
                                  40.sp,
                                  black131313,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Container(
                          key: servicesControllerV1.howToBuyGlobalKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                verSpace(100.h),
                                getIvyPrestoCustomText(StringFile.howToBuy, 33.sp, black131313, weight: FontWeight.w600),
                                Divider(color: black131313),
                                verSpace(35.h),
                                getIvyPrestoCustomText(
                                  StringFile.auction,
                                  29.sp,
                                  black131313,
                                ),
                                verSpace(30.h),
                                getCustomText(
                                  StringFile.masterfully,
                                  14.sp,
                                  black131313,
                                ),
                                verSpace(50.h),
                                CustomAppButton(
                                  text: StringFile.learnMore,
                                  color: black131313,
                                  textColor: backgroundColor,
                                  buttonTapped: () {
                                    Get.toNamed(Pages.routeAuction);
                                  },
                                ),
                                verSpace(80.h),
                                getIvyPrestoCustomText(
                                  StringFile.privateSales,
                                  29.sp,
                                  black131313,
                                ),
                                verSpace(30.h),
                                getCustomText(
                                  StringFile.forClients,
                                  14.sp,
                                  black131313,
                                ),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () async {
                                        final Uri emailUri = Uri(
                                          scheme: 'mailto',
                                          path: StringFile.salesId,
                                        );
                                        if (await canLaunchUrl(emailUri)) {
                                          await launchUrl(emailUri);
                                        } else {
                                          Get.snackbar(
                                            "Error",
                                            'Could not open email app',
                                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                                            colorText: black131313,
                                          );
                                        }
                                      },
                                      child: getCustomText(
                                        StringFile.salesId,
                                        14.sp,
                                        black131313,

                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Get.toNamed(Pages.routeBuyPage);
                                      },
                                      child: getCustomText(StringFile.browseNow, 16.sp, black131313, weight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                verSpace(80.h),
                                getIvyPrestoCustomText(
                                  StringFile.individualsOrganisations,
                                  30.sp,
                                  black131313,
                                  height: 1.h,
                                ),
                                verSpace(30.h),
                                getCustomText(
                                  StringFile.notJustForPrivate,
                                  14.sp,
                                  black131313,
                                ),
                              ],
                            ),
                          ),
                        ),
                        verSpace(60.h),
                        Container(
                          width: double.infinity,
                          color: backgroundColor,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 245.h,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage(AppImages.servicesWatchImage),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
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
                                    ),
                                    verSpace(20.h),
                                    getIvyPrestoCustomText(
                                      StringFile.participate,
                                      25.sp,
                                      black131313,
                                      weight: FontWeight.w600,
                                    ),
                                    verSpace(20.h),
                                    getCustomText(
                                      StringFile.fromTheComforts,
                                      17.sp,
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
                                    homePageControllerV1.asABuyerList.length,
                                        (index) => Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            getIvyPrestoCustomText("${homePageControllerV1.asABuyerList[index]["num"]}", 45.sp, black131313),
                                            horSpace(10.w),
                                            Expanded(
                                              child: getCustomText("${homePageControllerV1.asABuyerList[index]["text"]}", 20.sp, black131313, weight: FontWeight.w500, maxLines: 2),
                                            ),
                                          ],
                                        ),
                                        verSpace(20.h),
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: "${homePageControllerV1.asABuyerList[index]["text1"]} ",
                                                style: TextStyle(
                                                  fontFamily: 'YourFontFamily',
                                                  fontSize: 13.sp,
                                                  color: black131313,
                                                ),
                                              ),
                                              TextSpan(
                                                text: "${homePageControllerV1.asABuyerList[index]["text3"]}",
                                                style: TextStyle(
                                                  fontFamily: 'YourFontFamily',
                                                  fontSize: 13.sp,
                                                  color: black131313,
                                                  decoration: TextDecoration.underline,
                                                  decorationThickness: 1.2,
                                                  decorationColor: black131313,
                                                ),
                                             /*   recognizer: TapGestureRecognizer()
                                                  ..onTap = () {
                                                    Get.toNamed(Pages.routeAuction);
                                                  },*/
                                              ),
                                            ],
                                          ),
                                          textAlign: TextAlign.left,
                                        ),
                                        verSpace(25.h),
                                        InkWell(
                                          onTap: () {
                                            Get.toNamed(index == 0
                                                ? Pages.routeAuction
                                                : index == 1
                                                ? Pages.routeMuseumMobilePage
                                                : Pages.routeFaqPage);
                                          },
                                          child: getCustomText("${homePageControllerV1.asABuyerList[index]["text2"]}", 13.sp, black131313, decorationThickness: 1.2, decorationColor: black131313, textDecoration: TextDecoration.underline),
                                        ),
                                        verSpace(40.h),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              verSpace(20.h),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                child: getCustomText(
                                  StringFile.weOffer,
                                  15.sp,
                                  black131313,
                                ),
                              ),
                              verSpace(40.h),
                            ],
                          ),
                        ),
                        verSpace(60.h),
                        Container(
                          width: double.infinity,
                          color: black131313,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                verSpace(70.h),
                                getIvyPrestoCustomText(StringFile.canNotFindWhat, 30.sp, backgroundColor, weight: FontWeight.w600),
                                verSpace(40.h),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "${StringFile.atFutureGrailWeHave1} ",
                                        style: TextStyle(
                                          fontFamily: 'YourFontFamily',
                                          fontSize: 16.sp,
                                          color: backgroundColor,
                                        ),
                                      ),
                                      TextSpan(
                                        text: StringFile.emailId,
                                        style: TextStyle(
                                          fontFamily: 'YourFontFamily',
                                          fontSize: 16.sp,
                                          color: backgroundColor,
                                          decoration: TextDecoration.underline,
                                          decorationThickness: 1.2,
                                          decorationColor: backgroundColor,
                                        ),
                                       /* recognizer: TapGestureRecognizer()
                                          ..onTap = () async {
                                            final Uri emailUri = Uri(
                                              scheme: 'mailto',
                                              path: StringFile.emailId,
                                            );
                                            if (await canLaunchUrl(emailUri)) {
                                              await launchUrl(emailUri);
                                            } else {
                                              Get.snackbar(
                                                "Error",
                                                'Could not open email app',
                                                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                                                colorText: black131313,
                                              );
                                            }
                                          },*/
                                      ),
                                      TextSpan(
                                        text: " ${StringFile.withDetails}",
                                        style: TextStyle(
                                          fontFamily: 'YourFontFamily',
                                          fontSize: 16.sp,
                                          color: backgroundColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.left,
                                ),
                                verSpace(70.h),
                              ],
                            ),
                          ),
                        ),
                        verSpace(85.h),
                        Container(
                          key: servicesControllerV1.howToSellGlobalKey,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                getIvyPrestoCustomText(StringFile.howToSell, 28.sp, black131313, weight: FontWeight.w600),
                                verSpace(6.h),
                                Divider(color: taupeGray),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    verSpace(20.h),
                                    getCustomText(
                                      StringFile.aSaSELLER,
                                      14.sp,
                                      black131313,
                                      weight: FontWeight.w300,
                                    ),
                                    verSpace(20.h),
                                    getIvyPrestoCustomText(StringFile.receiveAFair, 25.sp, black131313, weight: FontWeight.w500, letterSpacing: 1.5),
                                    verSpace(20.h),
                                    getCustomText(
                                      StringFile.sellingPreOwned,
                                      16.sp,
                                      black131313,
                                      weight: FontWeight.w300,
                                    ),
                                    verSpace(15.h),
                                  ],
                                ),
                                verSpace(20.h),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: List.generate(
                                    homePageControllerV1.aSaSELLERList.length,
                                        (index) => Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            getIvyPrestoCustomText("${homePageControllerV1.aSaSELLERList[index]["num"]}", 45.sp, black131313),
                                            horSpace(16.w),
                                            Expanded(
                                              child: getCustomText("${homePageControllerV1.aSaSELLERList[index]["text"]}", 20.sp, black131313, weight: FontWeight.w500, font: 'NeueHaasDisplay'),
                                            ),
                                          ],
                                        ),
                                        verSpace(20.h),
                                        getCustomText(
                                          "${homePageControllerV1.aSaSELLERList[index]["text1"]}",
                                          13.sp,
                                          black131313,
                                        ),
                                        verSpace(25.h),
                                        getCustomText("${homePageControllerV1.aSaSELLERList[index]["text2"]}", 13.sp, black131313, decorationThickness: 1.2, decorationColor: black131313, textDecoration: TextDecoration.underline),
                                        verSpace(40.h),
                                      ],
                                    ),
                                  ),
                                ),
                                verSpace(10.h),
                                getCustomText(
                                  StringFile.weOfferOne,
                                  15.sp,
                                  black131313,
                                  textAlign: TextAlign.center,
                                ),
                                verSpace(100.h),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          height: 245.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(AppImages.servicesLanding),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          color: black131313,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                verSpace(40.h),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: List.generate(
                                    servicesControllerV1.howToSellList.length,
                                        (index) => Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        getCustomText(
                                          '${servicesControllerV1.howToSellList[index]["text"]}'.toUpperCase(),
                                          14.sp,
                                          taupeGray,
                                        ),
                                        verSpace(20.h),
                                        getIvyPrestoCustomText(
                                          "${servicesControllerV1.howToSellList[index]["text1"]}",
                                          28.sp,
                                          backgroundColor,
                                          weight: FontWeight.w500,
                                          letterSpacing: 1.3,
                                          height: 1.1,
                                        ),
                                        verSpace(20.h),
                                        getCustomText(
                                          "${servicesControllerV1.howToSellList[index]["text2"]}",
                                          14.sp,
                                          backgroundColor,
                                        ),
                                        index == 0 ? verSpace(70.h) : verSpace(10.h),
                                      ],
                                    ),
                                  ),
                                ),
                                getCustomText(
                                  StringFile.duringAppraisals,
                                  14.sp,
                                  backgroundColor,
                                ),
                                verSpace(10.h),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: List.generate(
                                    servicesControllerV1.duringList.length,
                                        (index) => Padding(
                                      padding: const EdgeInsets.only(bottom: 5.0),
                                      child: getCustomText(
                                        servicesControllerV1.duringList[index],
                                        14.sp,
                                        backgroundColor,
                                      ),
                                    ),
                                  ),
                                ),
                                verSpace(70.h),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          key: servicesControllerV1.postSaleServiceGlobalKey,
                          width: double.infinity,
                          color: backgroundColor,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                verSpace(40.h),
                                getCustomText(
                                  StringFile.ourServiceSupport,
                                  15.sp,
                                  taupeGray,
                                ),
                                verSpace(15.h),
                                getIvyPrestoCustomText(StringFile.smoothAndSeamless, 28.sp, black131313, weight: FontWeight.w600),
                                verSpace(20.h),
                                getCustomText(
                                  StringFile.asCollectors,
                                  17.sp,
                                  black131313,
                                ),
                                verSpace(40.h),
                                Column(
                                  children: List.generate(
                                    servicesControllerV1.ourServiceSupportList.length,
                                        (index) => Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        verSpace(00.h),
                                        Divider(
                                          color: Colors.black12,
                                        ),
                                        verSpace(30.h),
                                        Container(
                                          height: 361.h,
                                          width: double.infinity.w,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(2),
                                            color: black131313,
                                          ),
                                          child: Center(
                                            child: Image.asset(
                                              "${servicesControllerV1.ourServiceSupportList[index]["image"]}",
                                              height: index == 1 ? 300.h : 240.h,
                                              width: index == 1 ? 300.h : 240.w,
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                        verSpace(40.h),
                                        getCustomText(servicesControllerV1.ourServiceSupportList[index]["text"], 20.sp, black131313, weight: FontWeight.w600),
                                        verSpace(15.h),
                                        getCustomText(
                                          servicesControllerV1.ourServiceSupportList[index]["text1"],
                                          16.sp,
                                          black131313,
                                        ),
                                        verSpace(10.h),
                                        getCustomText(
                                          servicesControllerV1.ourServiceSupportList[index]["text2"],
                                          14.sp,
                                          black131313,
                                        ),
                                        index == 0 ? verSpace(20.h) : const SizedBox(),
                                        index == 0
                                            ? Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            getCustomText(
                                              StringFile.globalShipping,
                                              14.sp,
                                              black131313,
                                              height: 1.6,
                                            ),
                                            verSpace(10.h),
                                            getCustomText(
                                              StringFile.shouldYouBe,
                                              14.sp,
                                              black131313,
                                              height: 1.6,
                                            ),
                                          ],
                                        )
                                            : index == 2
                                            ? Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            getCustomText(
                                              StringFile.locatedInTheHeart,
                                              14.sp,
                                              black131313,
                                              height: 1.6,
                                            ),
                                            verSpace(10.h),
                                            getCustomText(
                                              StringFile.dualKey,
                                              14.sp,
                                              black131313,
                                              height: 1.6,
                                            ),
                                          ],
                                        )
                                            : const SizedBox(),
                                        verSpace(10.h),
                                        index == 1
                                            ? getCustomText(
                                          StringFile.inPartnershipWithChubbInsurance,
                                          13.sp,
                                          black131313,
                                        )
                                            : index == 3
                                            ? getCustomText(
                                          StringFile.byNFTs,
                                          13.sp,
                                          black131313,
                                        )
                                            : getCustomText(
                                          StringFile.inPartnershipWithMalaAmit,
                                          13.sp,
                                          black131313,
                                        ),
                                        verSpace(index == 3 ? 20 : 50.h),
                                      ],
                                    ),
                                  ),
                                ),
                                getCustomText(
                                  StringFile.whyUseNFTs,
                                  15.sp,
                                  black131313,
                                  weight: FontWeight.w600,
                                ),
                                verSpace(20.h),
                                getCustomText(
                                  StringFile.asTheseDigital,
                                  14.sp,
                                  black131313,
                                ),
                                verSpace(20.h),
                                getCustomText(
                                  StringFile.havingNFTs,
                                  14.sp,
                                  black131313,
                                ),
                                verSpace(80.h),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: StringFile.pleaseDropUsAnEmail,
                                        style: TextStyle(
                                          fontFamily: 'YourFontFamily',
                                          fontSize: 15.sp,
                                          color: black131313,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextSpan(
                                        text: StringFile.pleaseDropUsAnEmail1,
                                        style: TextStyle(
                                          fontFamily: 'YourFontFamily',
                                          fontSize: 15.sp,
                                          color: black131313,
                                          decoration: TextDecoration.underline,
                                          decorationThickness: 1.2,
                                          fontWeight: FontWeight.w600,
                                          decorationColor: black131313,
                                        ),
                                  /*      recognizer: TapGestureRecognizer()
                                          ..onTap = () async {
                                            final Uri emailUri = Uri(
                                              scheme: 'mailto',
                                              path: StringFile.emailId,
                                            );
                                            if (await canLaunchUrl(emailUri)) {
                                              await launchUrl(emailUri);
                                            } else {
                                              Get.snackbar(
                                                "Error",
                                                'Could not open email app',
                                                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                                                colorText: black131313,
                                              );
                                            }
                                          },*/
                                      ),
                                      TextSpan(
                                        text: StringFile.pleaseDropUsAnEmail2,
                                        style: TextStyle(
                                          fontFamily: 'YourFontFamily',
                                          fontSize: 15.sp,
                                          color: black131313,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.left,
                                ),
                                verSpace(60.h),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          color: black131313,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Column(
                              children: [
                                verSpace(90.h),
                                getAssetImage(
                                  AppImages.malcaAmitLogo,
                                  151.w,
                                  104.h,
                                ),
                                verSpace(70.h),
                                getIvyPrestoCustomText(
                                  StringFile.ourTrustedPartner,
                                  30.sp,
                                  backgroundColor,
                                  weight: FontWeight.w400,
                                ),
                                verSpace(30.h),
                                getCustomText(
                                  StringFile.malcaAmitUpholds,
                                  14.sp,
                                  backgroundColor,
                                  textAlign: TextAlign.center,
                                ),
                                verSpace(30.h),
                                CustomAppButton(
                                  text: StringFile.learnMore,
                                  color: backgroundColor,
                                  textColor: black131313,
                                  buttonTapped: () async {
                                    final url = StringFile.malcaAmitLink;
                                    if (await canLaunch(url)) {
                                      await launch(url, forceWebView: true, enableJavaScript: true);
                                    } else {
                                      throw 'Could not launch $url';
                                    }
                                  },
                                ),
                                verSpace(110.h),
                              ],
                            ),
                          ),
                        ),
                        verSpace(50.h),
                        Container(
                          key: servicesControllerV1.bespokeServiceGlobalKey,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                getIvyPrestoCustomText(
                                  StringFile.bespokeServices,
                                  33.sp,
                                  black131313,
                                  weight: FontWeight.w600,
                                ),
                                Divider(color: black131313),
                                verSpace(40.h),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: List.generate(
                                    servicesControllerV1.bespokeServicesList.length,
                                        (index) => Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        getCustomText(servicesControllerV1.bespokeServicesList[index]["text"], 20.sp, black131313, weight: FontWeight.w500),
                                        getCustomText(
                                          servicesControllerV1.bespokeServicesList[index]["text1"],
                                          19.sp,
                                          black131313,
                                        ),
                                        verSpace(10.h),
                                        getCustomText(
                                          servicesControllerV1.bespokeServicesList[index]["text2"],
                                          14.sp,
                                          black131313,
                                        ),
                                        index == 1 ? const SizedBox() : verSpace(25.h),
                                        getCustomText(
                                          servicesControllerV1.bespokeServicesList[index]["text3"],
                                          14.sp,
                                          black131313,
                                        ),
                                        verSpace(50.h),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        verSpace(20.h),
                        Center(
                          child: InkWell(
                            onTap: () async {
                              final Uri emailUri = Uri(
                                scheme: 'mailto',
                                path: StringFile.salesId,
                              );
                              if (await canLaunchUrl(emailUri)) {
                                await launchUrl(emailUri);
                              } else {
                                Get.snackbar(
                                  "Error",
                                  'Could not open email app',
                                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                                  colorText: black131313,
                                );
                              }
                            },
                            child: getCustomText(
                              StringFile.salesId,
                              16.sp,
                              black131313,
                              textDecoration: TextDecoration.underline,
                              decorationColor: black131313,
                              decorationThickness: 1.5,
                            ),
                          ),
                        ),
                        verSpace(20.h),
                        Container(
                          height: 300.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            image: DecorationImage(image: AssetImage(AppImages.serviceBgSec), fit: BoxFit.fill),
                          ),
                        ),
                        verSpace(75.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              getCustomText(
                                StringFile.assetFractionalisation,
                                20.sp,
                                black131313,
                                // weight: FontWeight.w500,
                              ),
                              getCustomText(
                                StringFile.aLowerBarrierOfEntry,
                                20.sp,
                                black131313,
                              ),
                              verSpace(25.h),
                              getCustomText(
                                StringFile.whenTheValue,
                                14.sp,
                                black131313,
                              ),
                              verSpace(25.h),
                              getCustomText(
                                StringFile.thisIsAGreat,
                                14.sp,
                                black131313,
                              ),
                              verSpace(30.h),
                              getCustomText(
                                StringFile.whyUseFractionalisation,
                                15.sp,
                                black131313,
                              ),
                              verSpace(20.h),
                              getCustomText(
                                StringFile.fractionalisationOffers,
                                14.sp,
                                black131313,
                              ),
                              verSpace(20.h),
                              getCustomText(
                                StringFile.doNote,
                                14.sp,
                                black131313,
                              ),
                              verSpace(30.h),
                              getCustomText(
                                StringFile.fractionalisationAtAuctions,
                                15.sp,
                                black131313,
                              ),
                              verSpace(20.h),
                              getCustomText(
                                StringFile.typically,
                                14.sp,
                                black131313,
                              ),
                            ],
                          ),
                        ),
                        verSpace(75.h),
                        const FooterBarMobile(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(left: 10.w, right: 10.w, top: 720.h),
              child: Container(
                height: 50.h,
                width: double.infinity.w,
                decoration: BoxDecoration(color: backgroundColor, border: Border.all(color: black131313)),
                child: Padding(
                  padding: EdgeInsets.only(left: 8.0.w),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Obx(
                          () => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          servicesControllerV1.serviceList.length,
                              (index) {
                            return Padding(
                              padding: EdgeInsets.only(right: 8.0.w),
                              child: InkWell(
                                onTap: () {

                                 /* servicesControllerV1.selectIndex.value = index; // Update the selected index
                                  servicesControllerV1.scrollToTabPosition(
                                    [
                                      servicesControllerV1.howToBuyGlobalKey,
                                      servicesControllerV1.howToSellGlobalKey,
                                      servicesControllerV1.postSaleServiceGlobalKey,
                                      servicesControllerV1.bespokeServiceGlobalKey,
                                    ][index],
                                  );

                                  // Reset the flag after a short delay to allow scrolling logic to complete
                                  Future.delayed(Duration(seconds: 1), () {
                                   // _isUpdatingIndexFromTap = false;
                                  });
                                  print('Selected index in onTap 2: $index');*/

                                  servicesControllerV1.scrollToTabPosition(
                                    servicesControllerV1.sectionKeys[index],
                                    index,
                                  );
                                },
                                child: getCustomText(servicesControllerV1.serviceList[index], 11.sp, servicesControllerV1.selectIndex.value == index ? black131313 : taupeGray, weight: servicesControllerV1.selectIndex.value == index ? FontWeight.w800 : FontWeight.w400),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
        floatingActionButton:  Obx(()=>Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3), // 👈 white border
          ),
          child: FloatingActionButton(
            onPressed: () {
              if (servicesControllerV1.isAtTop.value) {
                servicesControllerV1.scrollToBottom();
              } else {
                servicesControllerV1.scrollToTop();
              }
            },
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30), // Gives it a rounded pill shape

            ),

            elevation: 8,
            splashColor: Colors.white,
            child: Icon(
              servicesControllerV1.isAtTop.value
                  ? Icons.arrow_downward
                  : Icons.arrow_upward,
              color: Colors.white,
              size: 28, // Slightly larger icon
            ),
          ),
        )),
      ),

    );
  }



}
