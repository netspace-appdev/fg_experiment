import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/utils/widgets/button.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart' as getX;
import '../../utils/app_images/app_images.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../controller/about_us_controller/about_us_controller.dart';

class AboutUsScreen extends StatefulWidget {
  const AboutUsScreen({super.key});

  @override
  State<AboutUsScreen> createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final AboutUsController aboutUsController = Get.put(AboutUsController());
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
    });
  }

  void _startAnimating() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(10);
    }
  }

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  verSpace(60.h),
                  getIvyPrestoCustomText(
                    StringFile.aboutUs,
                    40.sp,
                    black131313,
                  ),
                  verSpace(60.h),
                  getIvyPrestoCustomText(
                    StringFile.whoWeAre,
                    28.sp,
                    black131313,
                  ),
                  verSpace(25.h),
                  getCustomText(
                    StringFile.byUnlocking,
                    14.sp,
                    black131313,
                  ),
                  verSpace(58.h),
                  Obx(() => Column(
                        children: [
                          Column(
                            children: List.generate(
                              aboutUsController.visibleList.length,
                              (index) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(0.0),
                                    child: Image.asset(
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      height: 350,
                                      alignment: Alignment.topCenter,
                                      '${aboutUsController.visibleList[index]['image']}',
                                    ),
                                  ),
                                  verSpace(20.h),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      getIvyPrestoCustomText(
                                        aboutUsController.visibleList[index]['text'],
                                        26.sp,
                                        black131313,
                                      ),
                                      horSpace(10.w),
                                      getCustomText(
                                        aboutUsController.visibleList[index]['text1'],
                                        16.sp,
                                        black131313,
                                        weight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                  getCustomText(
                                    aboutUsController.visibleList[index]['text2'],
                                    17.sp,
                                    black131313,
                                  ),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      InkWell(
                                        onTap: () async {
                                          final Uri emailUri = Uri(
                                            scheme: 'mailto',
                                            path: "${aboutUsController.visibleList[index]['email']}",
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
                                        child: getIvyPrestoCustomText(
                                          "${aboutUsController.visibleList[index]['email']}",
                                          16.sp,
                                          Colors.blue,
                                        ),
                                      ),
                                      getCustomText(
                                        ", ${aboutUsController.visibleList[index]['number']}",
                                        16.sp,
                                        black131313,
                                      ),
                                    ],
                                  ),
                                  verSpace(8.h),
                                  getCustomText(
                                    aboutUsController.visibleList[index]['detail'],
                                    15.sp,
                                    black131313,
                                  ),
                                  verSpace(50.h),
                                ],
                              ),
                            ),
                          ),
                          verSpace(10.h),
                          if (aboutUsController.visibleList.length < aboutUsController.aboutUsList1.length)
                            CustomAppButton(
                              text: StringFile.loadMore,
                              color: black131313,
                              textColor: whiteColor,
                              buttonTapped: () {
                                aboutUsController.loadMoreItems();
                              },
                            ),
                        ],
                      )),
                ],
              ),
            ),
            verSpace(30.h),
            Container(
              height: 250.h,
              width: double.infinity,
              decoration: BoxDecoration(image: DecorationImage(fit: BoxFit.cover, image: AssetImage(AppImages.aboutUsImage))),
            ),
            verSpace(40.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  getIvyPrestoCustomText(StringFile.valueProposition, 30.sp, black131313, weight: FontWeight.w600),
                  verSpace(20.h),
                  getCustomText(
                    StringFile.weTransform,
                    14.sp,
                    black131313,
                  ),
                  verSpace(100.h),
                  getIvyPrestoCustomText(StringFile.ourCoreValues, 30.sp, black131313, weight: FontWeight.w600),
                  verSpace(10.h),
                  getCustomText(
                    StringFile.futureGrailIsEmpowered,
                    14.sp,
                    black131313,
                  ),
                  verSpace(45.h),
                  const Divider(
                    color: Colors.black12,
                  ),
                  verSpace(15.h),
                  Column(
                    children: List.generate(
                        aboutUsController.ourServiceSupportList.length,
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
                                      "${aboutUsController.ourServiceSupportList[index]["image"]}",
                                      height: 200.h,
                                      width: 200.w,
                                    ),
                                  ),
                                ),
                                verSpace(30.h),
                                getCustomText(aboutUsController.ourServiceSupportList[index]["text"], 20.sp, black131313, weight: FontWeight.w600),
                                verSpace(5.h),
                                getCustomText(
                                  aboutUsController.ourServiceSupportList[index]["text1"],
                                  14.sp,
                                  black131313,
                                ),
                                verSpace(20.h),
                                const Divider(
                                  color: Colors.black12,
                                ),
                                verSpace(15.h),
                              ],
                            )),
                  ),
                ],
              ),
            ),
            verSpace(40.h),
            const FooterBarMobile(),
          ],
        ),
      ),
    );
  }
}
