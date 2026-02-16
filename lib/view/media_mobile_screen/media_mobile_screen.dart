import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../controller/media_controller/media_controller.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final MediaController mediaController = Get.put(MediaController());
  final ScrollController _scrollController = ScrollController();
  late DateTime date;
  String formattedDate = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      date = DateTime.now();
      formattedDate = DateFormat('MMMM d, y').format(date);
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
    return WillPopScope(
      onWillPop: () async {
        setState(() {
          mediaController.showAll.value = false; // Reset to false when navigating away
        });
        return true; // Allow the pop event to proceed
      },
      child: Scaffold(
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
                padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    verSpace(80.h),
                    getIvyPrestoCustomText(
                      StringFile.latestStories,
                      40.sp,
                      black131313,
                    ),
                  ],
                ),
              ),
              verSpace(50.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(
                    mediaController.mediaLatestStories.length,
                    (index) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 300.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            image: DecorationImage(
                              fit: index == 0 ? BoxFit.cover : BoxFit.fill,
                              image: AssetImage(
                                '${mediaController.mediaLatestStories[index]['image']}',
                              ),
                            ),
                          ),
                        ),
                        verSpace(20.h),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            getIvyPrestoCustomText(
                              mediaController.mediaLatestStories[index]['text'],
                              25.sp,
                              black131313,
                            ),
                            verSpace(10.h),
                            getCustomText(
                              mediaController.mediaLatestStories[index]['text1'],
                              14.sp,
                              black131313,
                            ),
                            verSpace(15.h),
                            Row(
                              children: [
                                getCustomText(
                                  mediaController.mediaLatestStories[index]['date'],
                                  14.sp,
                                  black131313,
                                ),
                                horSpace(100.w),
                                InkWell(
                                  onTap: () async {
                                    if (index == 0) {
                                      final url = StringFile.financeYahooLink;
                                      if (await canLaunch(url)) {
                                        await launch(url, forceWebView: true, enableJavaScript: true);
                                      } else {
                                        throw 'Could not launch $url';
                                      }
                                    } else if (index == 1) {
                                      final url = StringFile.straitstimesLink;
                                      if (await canLaunch(url)) {
                                        await launch(url, forceWebView: true, enableJavaScript: true);
                                      } else {
                                        throw 'Could not launch $url';
                                      }
                                    }
                                  },
                                  child: getCustomText(
                                    StringFile.readMore,
                                    14.sp,
                                    black131313,
                                    textDecoration: TextDecoration.underline,
                                    decorationColor: black131313,
                                    decorationThickness: 2,
                                  ),
                                ),
                              ],
                            ),
                            verSpace(30.h),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                color: black131313,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    verSpace(80.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                      child: Row(
                        children: [
                          getIvyPrestoCustomText(
                            StringFile.allStories,
                            40.sp,
                            backgroundColor,
                          ),
                          horSpace(5.w),
                          getIvyPrestoCustomText(
                            "(6)",
                            15.sp,
                            backgroundColor,
                          ),
                        ],
                      ),
                    ),
                    verSpace(50.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                      child: Obx(
                        () {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(
                              mediaController.showAll.value ? mediaController.allStories.length : (mediaController.allStories.length > 6 ? 6 : mediaController.allStories.length),
                              (index) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 400.h,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: whiteColor,
                                      image: DecorationImage(
                                        fit: BoxFit.fill,
                                        image: AssetImage('${mediaController.allStories[index]['image']}'),
                                      ),
                                    ),
                                  ),
                                  verSpace(20.h),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      getIvyPrestoCustomText(
                                        mediaController.allStories[index]['text'],
                                        25.sp,
                                        backgroundColor,
                                      ),
                                      verSpace(10.h),
                                      getCustomText(
                                        mediaController.allStories[index]['text1'],
                                        14.sp,
                                        backgroundColor,
                                      ),
                                      verSpace(15.h),
                                      Row(
                                        children: [
                                          getCustomText(
                                            mediaController.allStories[index]['date'],
                                            14.sp,
                                            backgroundColor,
                                          ),
                                          horSpace(100.w),
                                          InkWell(
                                            onTap: () async {
                                              final url = mediaController.allStories[index]['url'];
                                              if (await canLaunch(url)) {
                                                await launch(url, forceWebView: true, enableJavaScript: true);
                                              } else {
                                                throw 'Could not launch $url';
                                              }
                                            },
                                            child: getCustomText(
                                              mediaController.allStories[index]['readMore'],
                                              14.sp,
                                              backgroundColor,
                                              textDecoration: TextDecoration.underline,
                                              decorationColor: backgroundColor,
                                              decorationThickness: 2,
                                            ),
                                          ),
                                        ],
                                      ),
                                      verSpace(70.h),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    verSpace(120.h),
                    Divider(color: Colors.grey.shade900),
                    const FooterBarMobile(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
