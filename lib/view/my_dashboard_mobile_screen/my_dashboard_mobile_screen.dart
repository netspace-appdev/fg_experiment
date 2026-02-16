import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/controller/dashboard_controller/my_dashboard_controller.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;


class MyDashboardMobileScreen extends StatefulWidget {
  const MyDashboardMobileScreen({super.key});

  @override
  State<MyDashboardMobileScreen> createState() => _MyDashboardMobileScreenState();
}

final MyDashboardController myDashboardController = Get.put(MyDashboardController());

class _MyDashboardMobileScreenState extends State<MyDashboardMobileScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  // bool isActive = false;
  String userID = '';
  String firstName = '';

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
      initializeState();
      myDashboardController.isActive.value = true;
    });
    super.initState();
  }

  Future<void> initializeState() async {
    myDashboardController.getAllFavoriteCall();
    myDashboardController.getAuctionHighlightList();
    myDashboardController.getDashboardCounts();
    SharedPreferences preferences = await SharedPreferences.getInstance();
    userID = preferences.getString("UserID") ?? '';
    firstName = preferences.getString("firstName") ?? '';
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
      body: Obx(
        () {
          return myDashboardController.isActive.value
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  controller: _scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            verSpace(50.h),
                            Center(
                              child: getIvyPrestoCustomText(
                                "${StringFile.helloYasmine}$firstName",
                                40.sp,
                                black131313,
                              ),
                            ),
                            verSpace(90.h),
                            getIvyPrestoCustomText(
                              StringFile.dashboard,
                              28.sp,
                              black131313,
                              weight: FontWeight.w600,
                              letterSpacing: 1.5,
                            ),
                          ],
                        ),
                      ),
                      verSpace(10.h),
                      SizedBox(
                        height: 266.h,
                        child: PageView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: 4,
                          itemBuilder: (context, index) {
                            final List countList = [
                              MyDashboardController.to.dashboardCountsModel.value.data?.liveAuctionCount ?? 0,
                              MyDashboardController.to.dashboardCountsModel.value.data?.fractionCount ?? 0,
                              MyDashboardController.to.dashboardCountsModel.value.data?.myVaultCount ?? 0,
                              MyDashboardController.to.dashboardCountsModel.value.data?.myNftCount ?? 0,
                            ];
                            return Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                              child: GestureDetector(
                                // onTap: () {
                                //   // Show a dialog or custom tooltip
                                //   // showDialog(
                                //   //   context: context,
                                //   //   builder: (BuildContext context) {
                                //   //     Future.delayed(
                                //   //         const Duration(
                                //   //             seconds: 4),
                                //   //             () {
                                //   //           Navigator.of(context)
                                //   //               .pop();
                                //   //         });
                                //   //     return Dialog(
                                //   //       shape: RoundedRectangleBorder(
                                //   //         borderRadius:
                                //   //         BorderRadius
                                //   //             .circular(
                                //   //             5),
                                //   //       ),
                                //   //       backgroundColor: black131313,
                                //   //       child: Padding(
                                //   //         padding: const EdgeInsets.all(8.0),
                                //   //         child: Text(
                                //   //           "On-going auctions that I am approved to bid in.",
                                //   //           style: TextStyle(fontSize: 13.sp, color: backgroundColor),
                                //   //         ),
                                //   //       ),
                                //   //     );
                                //   //   },
                                //   // );
                                //
                                // },
                                onTap: () {
                                  // Show a temporary dialog/tooltip positioned on top of the container
                                  showDialog(
                                    context: context,
                                    barrierColor: Colors.transparent,
                                    builder: (BuildContext context) {
                                      Future.delayed(const Duration(seconds: 4), () {
                                        Navigator.of(context).pop();
                                      });
                                      return Stack(
                                        alignment: Alignment.topCenter,
                                        children: [
                                          Positioned(
                                            top: MediaQuery.of(context).size.height * 0.35, // Adjust based on desired positioning
                                            child: Material(
                                              color: Colors.transparent,
                                              child: Container(
                                                padding: const EdgeInsets.all(8.0),
                                                decoration: BoxDecoration(
                                                  color: black131313,
                                                  borderRadius: BorderRadius.circular(5),
                                                ),
                                                child: Text(
                                                  myDashboardController.hoverList[index],
                                                  style: TextStyle(fontSize: 13.sp, color: backgroundColor),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                child: Container(
                                  height: 266.h,
                                  width: double.infinity,
                                  color: whiteColor,
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 15.0.w, right: 15.w, top: 15.h),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Image.asset(
                                            //   "${myDashboardController.dashboard[index]["image"]}",
                                            //   scale: 0.9,
                                            //   color: black131313,
                                            // ),
                                            SvgPicture.asset(
                                              "${myDashboardController.dashboard[index]["image"]}",
                                            )
                                          ],
                                        ),
                                        const Spacer(),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.only(bottom: 15.0.h),
                                              child: getCustomText(
                                                "${myDashboardController.dashboard[index]["text"]}",
                                                16.sp,
                                                black131313,
                                              ),
                                            ),
                                            const Spacer(),
                                            getIvyPrestoCustomText(
                                              "${countList[index]}",
                                              50.sp,
                                              black131313,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      verSpace(79.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                        child: Row(
                          children: [
                            getIvyPrestoCustomText(
                              StringFile.myAuctions,
                              28.sp,
                              black131313,
                              weight: FontWeight.w600,
                              letterSpacing: 1.5,
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                Get.toNamed(Pages.routeAuctionViewAllListScreen);
                              },
                              child: getIvyPrestoCustomText(
                                "View All",
                                25.sp,
                                black131313,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      verSpace(30.h),
                      // Obx(
                      //   () {
                      //     return myDashboardController.isActive.value
                      //         ? const Center(child: CircularProgressIndicator())
                      //         : (MyDashboardController
                      //                     .to
                      //                     .getAuctionHighlightListModel
                      //                     .value
                      //                     .data
                      //                     ?.auctions
                      //                     ?.isEmpty ??
                      //                 true)
                      //             ? verSpace(50.h)
                      //             : Container(
                      //                 padding: EdgeInsets.only(left: 16.w),
                      //                 height: 524.h,
                      //                 child: ListView.builder(
                      //                   itemCount: MyDashboardController
                      //                               .to
                      //                               .getAuctionHighlightListModel
                      //                               .value
                      //                               .data
                      //                               ?.auctions
                      //                               ?.length !=
                      //                           null
                      //                       ? (MyDashboardController
                      //                                       .to
                      //                                       .getAuctionHighlightListModel
                      //                                       .value
                      //                                       .data
                      //                                       ?.auctions
                      //                                       ?.length ??
                      //                                   0) >=
                      //                               4
                      //                           ? 4
                      //                           : MyDashboardController
                      //                                   .to
                      //                                   .getAuctionHighlightListModel
                      //                                   .value
                      //                                   .data
                      //                                   ?.auctions
                      //                                   ?.length ??
                      //                               0
                      //                       : 0,
                      //                   scrollDirection: Axis.horizontal,
                      //                   itemBuilder: (context, index) {
                      //                     var auction = MyDashboardController
                      //                         .to
                      //                         .getAuctionHighlightListModel
                      //                         .value
                      //                         .data
                      //                         ?.auctions?[index];
                      //                     String? apiDate =
                      //                         auction?.endTime?.toString();
                      //                     String formattedDate = '';
                      //
                      //                     if (apiDate != null &&
                      //                         apiDate.isNotEmpty) {
                      //                       try {
                      //                         DateTime parsedDate =
                      //                             DateTime.parse(apiDate);
                      //                         DateFormat newFormat =
                      //                             DateFormat('dd/MM/yyyy');
                      //                         formattedDate =
                      //                             newFormat.format(parsedDate);
                      //                       } catch (e) {
                      //                         printMyLog(
                      //                             'Error parsing date: $apiDate');
                      //                         printMyLog('Exception: $e');
                      //                       }
                      //                     }
                      //
                      //                     var thumbnailUrl =
                      //                         "${MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?[index].assetEdition?.assetsData?.mainAssetUrl}";
                      //                     var imageUrl =
                      //                         getImagePath(thumbnailUrl);
                      //                     return Column(
                      //                       crossAxisAlignment:
                      //                           CrossAxisAlignment.start,
                      //                       children: [
                      //                         InkWell(
                      //                           onTap: () {
                      //                             printMyLog(
                      //                                 "id========${auction?.id}");
                      //                             Get.to(
                      //                               ProductPageMobileRegister(
                      //                                 id: auction?.id,
                      //                                 assetId:
                      //                                     '${auction?.assetEdition?.assetsData?.id}',
                      //                                 endTime:
                      //                                     '${auction?.endTime}',
                      //                                 auctionId:
                      //                                     auction?.auctionId,
                      //                                 currentLotNumber:
                      //                                     auction?.lotNumber ??
                      //                                         '',
                      //                               ),
                      //                             );
                      //                             printMyLog(
                      //                                 'id===>${auction?.id}');
                      //                           },
                      //                           child: Container(
                      //                             height: 524.h,
                      //                             width: 340.w,
                      //                             margin: EdgeInsets.only(
                      //                                 right: 15.w),
                      //                             decoration: BoxDecoration(
                      //                               borderRadius:
                      //                                   BorderRadius.circular(
                      //                                       2),
                      //                               color: whiteColor,
                      //                             ),
                      //                             child: Padding(
                      //                               padding:
                      //                                   EdgeInsets.symmetric(
                      //                                       horizontal: 15.0.w,
                      //                                       vertical: 10.h),
                      //                               child: Column(
                      //                                 crossAxisAlignment:
                      //                                     CrossAxisAlignment
                      //                                         .start,
                      //                                 children: [
                      //                                   Row(
                      //                                     children: [
                      //                                       getCustomText(
                      //                                         "${StringFile.lotNo} ${MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?[index].lotNumber ?? ''}",
                      //                                         13.sp,
                      //                                         black131313,
                      //                                         weight: FontWeight
                      //                                             .w300,
                      //                                       ),
                      //                                       const Spacer(),
                      //                                       Icon(
                      //                                         Icons
                      //                                             .bookmark_border,
                      //                                         color:
                      //                                             black131313,
                      //                                       ),
                      //                                     ],
                      //                                   ),
                      //                                   verSpace(30.h),
                      //                                   Center(
                      //                                     child: Image.network(
                      //                                       // "$imageUri/${MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?[index].assetEdition?.assetsData?.thumbnailUrl}",
                      //                                       imageUrl,
                      //                                       fit: BoxFit.cover,
                      //                                       height: 297.h,
                      //                                       width: 297.w,
                      //                                       errorBuilder:
                      //                                           (BuildContext
                      //                                                   context,
                      //                                               Object
                      //                                                   exception,
                      //                                               StackTrace?
                      //                                                   stackTrace) {
                      //                                         return SizedBox(
                      //                                           height: 297.h,
                      //                                           width: 297.w,
                      //                                           child: Column(
                      //                                             mainAxisAlignment:
                      //                                                 MainAxisAlignment
                      //                                                     .center,
                      //                                             children: [
                      //                                               Row(
                      //                                                 mainAxisAlignment:
                      //                                                     MainAxisAlignment
                      //                                                         .center,
                      //                                                 children: [
                      //                                                   Image
                      //                                                       .asset(
                      //                                                     AppImages
                      //                                                         .brokenImage,
                      //                                                     height:
                      //                                                         40.h,
                      //                                                     width:
                      //                                                         40.w,
                      //                                                   ),
                      //                                                   horSpace(
                      //                                                       6.w),
                      //                                                   const Text(
                      //                                                     'Watch',
                      //                                                     style:
                      //                                                         TextStyle(fontSize: 20),
                      //                                                   ),
                      //                                                 ],
                      //                                               ),
                      //                                             ],
                      //                                           ),
                      //                                         );
                      //                                       },
                      //                                     ),
                      //                                   ),
                      //                                   verSpace(25.h),
                      //                                   getCustomText(
                      //                                       (auction
                      //                                                   ?.assetEdition
                      //                                                   ?.assetsData
                      //                                                   ?.name ??
                      //                                               '')
                      //                                           .replaceAll(
                      //                                               RegExp(
                      //                                                   r'\s+'),
                      //                                               ' ')
                      //                                           .trim(),
                      //                                       24.sp,
                      //                                       black131313,
                      //                                       weight: FontWeight
                      //                                           .w500),
                      //                                   verSpace(5.h),
                      //                                   Row(
                      //                                     crossAxisAlignment:
                      //                                         CrossAxisAlignment
                      //                                             .start,
                      //                                     children: [
                      //                                       Expanded(
                      //                                         child: Column(
                      //                                           crossAxisAlignment:
                      //                                               CrossAxisAlignment
                      //                                                   .start,
                      //                                           children: [
                      //                                             getCustomText(
                      //                                               "${StringFile.c2010} ${auction?.assetEdition?.assetsData?.year}",
                      //                                               14.sp,
                      //                                               black131313,
                      //                                             ),
                      //                                             verSpace(5.h),
                      //                                             getCustomText(
                      //                                               "${StringFile.ref2650Santos} ${auction?.assetEdition?.assetsData?.refNo} ${auction?.assetEdition?.assetsData?.refName}",
                      //                                               overflow:
                      //                                                   TextOverflow
                      //                                                       .ellipsis,
                      //                                               maxLines: 3,
                      //                                               textAlign:
                      //                                                   TextAlign
                      //                                                       .start,
                      //                                               14.sp,
                      //                                               black131313,
                      //                                             ),
                      //                                           ],
                      //                                         ),
                      //                                       ),
                      //                                       horSpace(20.w),
                      //                                       Column(
                      //                                         crossAxisAlignment:
                      //                                             CrossAxisAlignment
                      //                                                 .end,
                      //                                         children: [
                      //                                           getCustomText(
                      //                                             StringFile
                      //                                                 .estimatePrice,
                      //                                             14.sp,
                      //                                             black131313,
                      //                                           ),
                      //                                           Row(
                      //                                             mainAxisAlignment:
                      //                                                 MainAxisAlignment
                      //                                                     .spaceBetween,
                      //                                             children: [
                      //                                               getCustomText(
                      //                                                 myDashboardController.formatBidAmount(
                      //                                                     auction?.minPrice ??
                      //                                                         '0'),
                      //                                                 14.sp,
                      //                                                 black131313,
                      //                                                 weight: FontWeight
                      //                                                     .w500,
                      //                                               ),
                      //                                               getCustomText(
                      //                                                 " - ",
                      //                                                 14.sp,
                      //                                                 black131313,
                      //                                                 weight: FontWeight
                      //                                                     .w500,
                      //                                               ),
                      //                                               getCustomText(
                      //                                                 myDashboardController.formatBidAmount(
                      //                                                     auction?.maxPrice ??
                      //                                                         '0'),
                      //                                                 14.sp,
                      //                                                 black131313,
                      //                                                 weight: FontWeight
                      //                                                     .w500,
                      //                                               ),
                      //                                             ],
                      //                                           ),
                      //                                           Row(
                      //                                             children: [
                      //                                               getCustomText(
                      //                                                 "${StringFile.startingBid} : ",
                      //                                                 14.sp,
                      //                                                 black131313,
                      //                                               ),
                      //                                               getCustomText(
                      //                                                 myDashboardController.formatBidAmount(
                      //                                                     auction?.bidAmount ??
                      //                                                         '0'),
                      //                                                 14.sp,
                      //                                                 black131313,
                      //                                                 weight: FontWeight
                      //                                                     .w500,
                      //                                               ),
                      //                                             ],
                      //                                           ),
                      //                                           getCustomText(
                      //                                             "${StringFile.ending} : $formattedDate",
                      //                                             14.sp,
                      //                                             black131313,
                      //                                           ),
                      //                                         ],
                      //                                       ),
                      //                                     ],
                      //                                   )
                      //                                 ],
                      //                               ),
                      //                             ),
                      //                           ),
                      //                         ),
                      //                       ],
                      //                     );
                      //                   },
                      //                 ),
                      //               );
                      //   },
                      // ),
                      /// todo : vertical code
                      Obx(
                        () {
                          return myDashboardController.isActive.value
                              ? const Center(child: CircularProgressIndicator())
                              : (MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?.isEmpty ?? true)
                                  ? verSpace(50.h)
                                  : Column(
                                      children: List.generate(
                                        MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?.length != null
                                            ? (MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?.length ?? 0) >= 4
                                                ? 4
                                                : MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?.length ?? 0
                                            : 0,
                                        (index) {
                                          var auction = MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?[index];
                                          String? apiDate = auction?.endTime?.toString();
                                          String formattedDate = '';

                                          if (apiDate != null && apiDate.isNotEmpty) {
                                            try {
                                              DateTime parsedDate = DateTime.parse(apiDate);
                                              DateFormat newFormat = DateFormat('dd/MM/yyyy');
                                              formattedDate = newFormat.format(parsedDate);
                                            } catch (e) {
                                              printMyLog('Error parsing date: $apiDate');
                                              printMyLog('Exception: $e');
                                            }
                                          }

                                          var thumbnailUrl = "${MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?[index].assetEdition?.assetsData?.mainAssetUrl}";
                                          var imageUrl = getImagePath(thumbnailUrl);
                                          return Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 10.h),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    printMyLog("id========${auction?.id}");
                                                    Get.to(
                                                      ProductPageMobileRegister(
                                                        id: auction?.id,
                                                        assetId: '${auction?.assetEdition?.assetsData?.id}',
                                                        endTime: '${auction?.endTime}',
                                                        auctionId: auction?.auctionId,
                                                        currentLotNumber: auction?.lotNumber ?? '',
                                                      ),
                                                    );
                                                    printMyLog('id===>${auction?.id}');
                                                  },
                                                  child: Container(
                                                    // height: 524.h,
                                                    width: double.infinity.w,
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(2),
                                                      color: whiteColor,
                                                    ),
                                                    child: Padding(
                                                      padding: EdgeInsets.symmetric(horizontal: 15.0.w, vertical: 10.h),
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              getCustomText(
                                                                "${StringFile.lotNo} ${MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?[index].lotNumber ?? ''}",
                                                                13.sp,
                                                                black131313,
                                                                weight: FontWeight.w300,
                                                              ),
                                                              const Spacer(),
                                                              MyDashBordAuctionFavorite(
                                                                index: index,
                                                                assetId: '${myDashboardController.getAuctionHighlightListModel.value.data?.auctions?[index].assetEdition?.assetId}',
                                                              ),
                                                            ],
                                                          ),
                                                          verSpace(30.h),
                                                          Center(
                                                            child: Image.network(
                                                              // "$imageUri/${MyDashboardController.to.getAuctionHighlightListModel.value.data?.auctions?[index].assetEdition?.assetsData?.thumbnailUrl}",
                                                              imageUrl,
                                                              fit: BoxFit.cover,
                                                              // height: 297.h,
                                                              width: double.infinity.w,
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
                                                          verSpace(25.h),
                                                          getCustomText((auction?.assetEdition?.assetsData?.name ?? '').replaceAll(RegExp(r'\s+'), ' ').trim(), 24.sp, black131313, weight: FontWeight.w500),
                                                          verSpace(5.h),
                                                          Row(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              Expanded(
                                                                child: Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: [
                                                                    getCustomText(
                                                                      "${StringFile.c2010} ${auction?.assetEdition?.assetsData?.year}",
                                                                      14.sp,
                                                                      black131313,
                                                                    ),
                                                                    verSpace(5.h),
                                                                    getCustomText(
                                                                      "${StringFile.ref2650Santos} ${auction?.assetEdition?.assetsData?.refNo} ${auction?.assetEdition?.assetsData?.refName}",
                                                                      overflow: TextOverflow.ellipsis,
                                                                      maxLines: 3,
                                                                      textAlign: TextAlign.start,
                                                                      14.sp,
                                                                      black131313,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              horSpace(20.w),
                                                              Column(
                                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                                children: [
                                                                  getCustomText(
                                                                    StringFile.estimatePrice,
                                                                    14.sp,
                                                                    black131313,
                                                                  ),
                                                                  Row(
                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                    children: [
                                                                      getCustomText(
                                                                        myDashboardController.formatBidAmount(auction?.minPrice ?? '0'),
                                                                        14.sp,
                                                                        black131313,
                                                                        weight: FontWeight.w500,
                                                                      ),
                                                                      getCustomText(
                                                                        " - ",
                                                                        14.sp,
                                                                        black131313,
                                                                        weight: FontWeight.w500,
                                                                      ),
                                                                      getCustomText(
                                                                        myDashboardController.formatBidAmount(auction?.maxPrice ?? '0'),
                                                                        14.sp,
                                                                        black131313,
                                                                        weight: FontWeight.w500,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  Row(
                                                                    children: [
                                                                      getCustomText(
                                                                        "${StringFile.startingBid} : ",
                                                                        14.sp,
                                                                        black131313,
                                                                      ),
                                                                      getCustomText(
                                                                        myDashboardController.formatBidAmount(auction?.bidAmount ?? '0'),
                                                                        14.sp,
                                                                        black131313,
                                                                        weight: FontWeight.w500,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  getCustomText(
                                                                    "${StringFile.ending} : $formattedDate",
                                                                    14.sp,
                                                                    black131313,
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          )
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    );
                        },
                      ),
                      verSpace(80.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            getIvyPrestoCustomText(
                              StringFile.myFavorites,
                              28.sp,
                              black131313,
                              weight: FontWeight.w600,
                              letterSpacing: 1.5,
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                Get.toNamed(Pages.routeFavoriteScreen);
                              },
                              child: getIvyPrestoCustomText(
                                "View All",
                                25.sp,
                                black131313,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      verSpace(30.h),
                      userID.isNotEmpty
                          ? Obx(
                              () {
                                return (MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?.isEmpty ?? true)
                                    ? Center(
                                        child: Padding(
                                          padding: EdgeInsets.only(bottom: 200.0.h, top: 200.h),
                                          child: getCustomText(
                                            StringFile.noDataAvailable,
                                            18.sp,
                                            black131313,
                                          ),
                                        ),
                                      )
                                    : Column(
                                        children: List.generate(
                                          MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?.length != null
                                              ? (MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?.length ?? 0) >= 4
                                                  ? 4
                                                  : MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?.length ?? 0
                                              : 0,
                                          (index) {
                                            var listData = MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index];

                                            double calculateAverage(String bidAmount, String upperLimit) {
                                              // Parse the strings to doubles
                                              double bid = double.tryParse(bidAmount) ?? 0.0;
                                              double upper = double.tryParse(upperLimit) ?? 0.0;

                                              // Calculate the average
                                              return bid + ((bid * 5) / 100);
                                            }

                                            String bidAmount = "${listData?.asset?.auction?.currentBidData?.bidAmount}";
                                            String upperLimit = "${listData?.asset?.auction?.currentBidData?.upperLimit}";

                                            double average = calculateAverage(bidAmount, upperLimit);
                                            var thumbnailUrl = "${MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index].asset?.mainAssetUrl}";
                                            var imageUrl = getImagePath(thumbnailUrl);

                                            String getPrice() {
                                              if (listData?.asset?.auction?.status == 'live') {
                                                if (listData?.asset?.auction?.currentBidData != null && listData?.asset?.auction?.currentBidData?.bidAmount != null) {
                                                  return formatBidAmount('${listData?.asset?.auction?.currentBidData!.bidAmount}');
                                                } else {
                                                  return formatBidAmount('${listData?.asset?.auction?.bidAmount}');
                                                }
                                              } else if (listData?.asset?.auction?.status == 'ended') {
                                                if (listData?.asset?.auction?.currentBidData != null && listData?.asset?.auction?.currentBidData?.bidAmount != null) {
                                                  // int bidAmount = int.parse('${listData?.asset?.auction?.currentBidData!.bidAmount}');
                                                  return formatBidAmount('$average');
                                                } else {
                                                  return formatBidAmount('${listData?.asset?.auction?.bidAmount}');
                                                }
                                              } else {
                                                // return formatBidAmount("${listData?.asset?.auction?.bidAmount}");
                                                return formatBidAmount("${listData?.asset?.primarySalePrice}");
                                              }
                                            }

                                            String? apiDate = '${listData?.asset?.auction?.endTime}';
                                            String formattedDate = '';

                                            if (apiDate != null && apiDate.isNotEmpty) {
                                              try {
                                                DateTime parsedDate = DateTime.parse(apiDate);
                                                DateFormat newFormat = DateFormat('dd/MM/yyyy');
                                                formattedDate = newFormat.format(parsedDate);
                                              } catch (e) {
                                                // Handle the case where the date format is invalid
                                                formattedDate = 'Invalid Date';
                                              }
                                            } else {
                                              // Handle the case where apiDate is null or empty
                                              formattedDate = 'No Date Provided';
                                            }

                                            return Container(
                                              // height: 524.h,
                                              width: double.infinity.w,
                                              margin: EdgeInsets.only(right: 16.w, left: 16.w, bottom: 16.h),
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(2),
                                                color: whiteColor,
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(horizontal: 15.0.w, vertical: 10.h),
                                                child: (MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index].asset?.type == "museum")
                                                    ? InkWell(
                                                        onTap: () {
                                                         /* Get.to(
                                                            MuseumDetailScreen(
                                                              id: "${listData?.asset?.id}",
                                                            ),
                                                          );*/
                                                          Get.toNamed(Pages.routeBuyNowDetailsScreenV1, arguments: {
                                                            "index":index,
                                                            "id": listData?.asset?.id,
                                                          });
                                                        },
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                getCustomText(
                                                                  StringFile.lotNo,
                                                                  13.sp,
                                                                  taupeGray,
                                                                  weight: FontWeight.w300,
                                                                ),
                                                                const Spacer(),
                                                                InkWell(
                                                                  onTap: () {
                                                                    printMyLog('id====>${listData?.asset?.id}');
                                                                    myDashboardController.favoriteApi(context, listData?.asset?.id);
                                                                  },
                                                                  child: const Icon(Icons.bookmark),
                                                                ),
                                                              ],
                                                            ),
                                                            verSpace(20.h),
                                                            ClipRRect(
                                                              borderRadius: BorderRadius.circular(0.0),
                                                              child: Center(
                                                                child: Image.network(
                                                                  width: double.infinity,
                                                                  fit: BoxFit.cover,
                                                                  // height: 297.h,
                                                                  // alignment: Alignment.topCenter,
                                                                  imageUrl,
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
                                                            verSpace(15.h),
                                                            getCustomText(
                                                              MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index].asset?.name ?? '',
                                                              24.sp,
                                                              black131313,
                                                              weight: FontWeight.w500,
                                                            ),
                                                            verSpace(5.h),
                                                            getCustomText(
                                                              "${StringFile.c2010} ${MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index].asset?.year}",
                                                              14.sp,
                                                              black131313,
                                                            ),
                                                            verSpace(5.h),
                                                            getCustomText(
                                                              "${MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index].asset?.refNo ?? ''} ${MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index].asset?.refName ?? ''}",
                                                              overflow: TextOverflow.ellipsis,
                                                              maxLines: 3,
                                                              textAlign: TextAlign.start,
                                                              14.sp,
                                                              black131313,
                                                            ),
                                                            verSpace(5.h),
                                                          ],
                                                        ),
                                                      )
                                                    : (MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index].asset?.saleType == "auction")
                                                        ? Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              InkWell(
                                                                onTap: () {
                                                                  printMyLog("id========${listData?.asset?.auction?.id}");
                                                                  printMyLog("assetId========${listData?.assetId}");
                                                                  Get.to(
                                                                    () => ProductPageMobileRegister(
                                                                      id: listData?.asset?.auction?.id,
                                                                      assetId: '${listData?.assetId}',
                                                                      endTime: "${listData?.asset?.auction?.endTime}",
                                                                      auctionId: "${listData?.asset?.auction?.auctionId}",
                                                                      currentLotNumber: listData?.asset?.auction?.lotNumber ?? '',
                                                                    ),
                                                                  );
                                                                },
                                                                child: Container(
                                                                  // height: auction.status == "ended"?543.h:525.h,
                                                                  width: double.infinity.w,
                                                                  decoration: BoxDecoration(
                                                                    borderRadius: BorderRadius.circular(2),
                                                                    color: whiteColor,
                                                                  ),
                                                                  child: Column(
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                      Row(
                                                                        children: [
                                                                          Expanded(
                                                                            flex: 19,
                                                                            child: getCustomText(
                                                                              '${StringFile.lotNo} ${listData?.asset?.lotNumber ?? ''}',
                                                                              13.sp,
                                                                              taupeGray,
                                                                              weight: FontWeight.w300,
                                                                              overflow: TextOverflow.ellipsis,
                                                                              maxLines: 3,
                                                                            ),
                                                                          ),
                                                                          const Spacer(),
                                                                          InkWell(
                                                                            onTap: () {
                                                                              printMyLog('id====>${listData?.asset?.id}');
                                                                              myDashboardController.favoriteApi(context, listData?.asset?.id);
                                                                            },
                                                                            child: const Icon(Icons.bookmark),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      verSpace(30.h),
                                                                      Center(
                                                                        child: Image.network(
                                                                          // height: 297.h,
                                                                          // width: 297.w,
                                                                          // fit: BoxFit.cover,
                                                                          imageUrl,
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
                                                                      verSpace(25.h),
                                                                      getCustomText((listData?.asset?.name ?? '').replaceAll(RegExp(r'\s+'), ' ').trim(), 24.sp, black131313, weight: FontWeight.w500),
                                                                      verSpace(5.h),
                                                                      Row(
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        children: [
                                                                          Expanded(
                                                                            child: Column(
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                getCustomText(
                                                                                  "${StringFile.c2010} ${listData?.asset?.year}",
                                                                                  14.sp,
                                                                                  black131313,
                                                                                ),
                                                                                verSpace(5.h),
                                                                                getCustomText(
                                                                                  "${listData?.asset?.refNo} ${listData?.asset?.refName}",
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                  maxLines: 3,
                                                                                  textAlign: TextAlign.start,
                                                                                  14.sp,
                                                                                  black131313,
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          horSpace(20.w),
                                                                          Column(
                                                                            crossAxisAlignment: CrossAxisAlignment.end,
                                                                            children: [
                                                                              getCustomText(
                                                                                StringFile.estimatePrice,
                                                                                14.sp,
                                                                                black131313,
                                                                              ),
                                                                              Row(
                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                children: [
                                                                                  getCustomText(
                                                                                    formatBidAmount(listData?.asset?.auction?.minPrice ?? '0'),
                                                                                    15.sp,
                                                                                    black131313,
                                                                                    weight: FontWeight.w600,
                                                                                  ),
                                                                                  getCustomText(
                                                                                    " - ",
                                                                                    14.sp,
                                                                                    black131313,
                                                                                    weight: FontWeight.w500,
                                                                                  ),
                                                                                  getCustomText(
                                                                                    formatBidAmount(listData?.asset?.auction?.maxPrice ?? '0'),
                                                                                    15.sp,
                                                                                    black131313,
                                                                                    weight: FontWeight.w600,
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                              Row(
                                                                                children: [
                                                                                  // listData?.asset?.auction == null
                                                                                  //     ? Text('data')
                                                                                  //     : getCustomText(
                                                                                  //         (listData?.asset?.auction?.status == 'ended' || listData?.asset?.auction?.status == 'expired') ? "Realised : " : "${listData?.asset?.auction?.currentBidData == null ? StringFile.startingBid : StringFile.currentBid} : ",
                                                                                  //         14.sp,
                                                                                  //         black131313,
                                                                                  //       ),
                                                                                  getCustomText(
                                                                                    listData?.asset?.auction?.status == 'confirmed' || listData?.asset?.auction?.status == 'live'
                                                                                        ? listData?.asset?.auction?.currentBidData != null && listData?.asset?.auction?.currentBidData?.bidAmount != null
                                                                                            ? 'Current Bid : '
                                                                                            : 'Starting Bid : '
                                                                                        : 'Realised : ',
                                                                                    14.sp,
                                                                                    black131313,
                                                                                  ),
                                                                                  getCustomText(
                                                                                    // (listData?.asset?.auction?.status == 'ended' || listData?.asset?.auction?.status == 'expired')
                                                                                    //     ? formatBidAmount('$average')
                                                                                    //     : formatBidAmount(
                                                                                    //         listData?.asset?.auction?.currentBidData == null ? (listData?.asset?.auction?.bidAmount ?? '') : (listData?.asset?.auction?.currentBidData?.bidAmount ?? ''),
                                                                                    //       ),
                                                                                    getPrice(),
                                                                                    15.sp,
                                                                                    black131313,
                                                                                    weight: FontWeight.w600,
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                              verSpace(2.h),
                                                                              getCustomText(
                                                                                "${StringFile.ending} : $formattedDate",
                                                                                14.sp,
                                                                                black131313,
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ],
                                                                      )
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          )
                                                        : InkWell(
                                                            onTap: () {
                                                              /*Get.to(BuyNowDetailScreen(
                                                                id: listData?.asset?.id,
                                                              ));*/
                                                              Get.toNamed(Pages.routeBuyNowDetailsScreenV1, arguments: {
                                                                "index":index,
                                                                "id": listData?.asset?.id,
                                                              });
                                                              printMyLog("id=====>${listData?.asset?.id}");
                                                            },
                                                            child: Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Row(
                                                                  children: [
                                                                    getCustomText(
                                                                      StringFile.lotNo,
                                                                      13.sp,
                                                                      taupeGray,
                                                                      weight: FontWeight.w300,
                                                                    ),
                                                                    const Spacer(),
                                                                    InkWell(
                                                                      onTap: () {
                                                                        printMyLog('id====>${listData?.asset?.id}');
                                                                        myDashboardController.favoriteApi(context, listData?.asset?.id);
                                                                      },
                                                                      child: const Icon(Icons.bookmark),
                                                                    ),
                                                                  ],
                                                                ),
                                                                verSpace(30.h),
                                                                ClipRRect(
                                                                  borderRadius: BorderRadius.circular(0.0),
                                                                  child: Center(
                                                                    child: Image.network(
                                                                      width: double.infinity,
                                                                      fit: BoxFit.cover,
                                                                      // height: 297.h,
                                                                      // alignment: Alignment.topCenter,
                                                                      imageUrl,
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
                                                                verSpace(25.h),
                                                                Row(
                                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                                  children: [
                                                                    Expanded(
                                                                      flex: 3,
                                                                      child: Column(
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        children: [
                                                                          getCustomText(
                                                                            "${listData?.asset?.name}",
                                                                            20.sp,
                                                                            black131313,
                                                                            weight: FontWeight.w500,
                                                                            overflow: TextOverflow.ellipsis,
                                                                          ),
                                                                          verSpace(5.h),
                                                                          getCustomText(
                                                                            "${StringFile.c2010} ${listData?.asset?.year}",
                                                                            textAlign: TextAlign.start,
                                                                            14.sp,
                                                                            black131313,
                                                                          ),
                                                                          verSpace(5.h),
                                                                          getCustomText(
                                                                            "${StringFile.ref2650Santos} ${listData?.asset?.refNo} ${listData?.asset?.refName}",
                                                                            14.sp,
                                                                            black131313,
                                                                            overflow: TextOverflow.ellipsis,
                                                                            maxLines: 3,
                                                                            textAlign: TextAlign.start,
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                    const Spacer(),
                                                                    Column(
                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        getCustomText(
                                                                          "Price : ",
                                                                          15.sp,
                                                                          black131313,
                                                                        ),
                                                                        getCustomText(myDashboardController.formatBidAmount('${listData?.asset?.primarySalePrice}'), 16.sp, black131313, weight: FontWeight.w500),
                                                                        verSpace(6.h),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                              ),
                                            );
                                          },
                                        ),
                                      );
                              },
                            )
                          : Center(
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 200.0.h, top: 200.h),
                                child: getCustomText(
                                  StringFile.noDataAvailable,
                                  18.sp,
                                  black131313,
                                ),
                              ),
                            ),
                      verSpace(150.h),
                      const FooterBarMobile(),
                    ],
                  ),
                );
        },
      ),
    );
  }
}

class MyDashBordAuctionFavorite extends StatefulWidget {
  final String assetId;
  final int index;

  const MyDashBordAuctionFavorite({super.key, required this.assetId, required this.index});

  @override
  State<MyDashBordAuctionFavorite> createState() => _MyDashBordAuctionFavoriteState();
}

class _MyDashBordAuctionFavoriteState extends State<MyDashBordAuctionFavorite> {
  RxBool favoriteData = false.obs;

  @override
  void initState() {
    super.initState();
    _loadFavoriteState();
  }

  Future<void> _loadFavoriteState() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool isFavorite = preferences.getBool('favorite_${widget.assetId}') ?? false;
    favoriteData.value = isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => InkWell(
          onTap: () async {
            SharedPreferences preferences = await SharedPreferences.getInstance();
            String? token = preferences.getString("token");
            String userID = preferences.getString("UserID") ?? '';
            if (token == null || userID.isEmpty) {
              // Navigate to login page if token or userID is missing
              Get.toNamed(Pages.routeLoginPage);
            } else {
              // Call favoriteApi only if token and userID are present
              await favoriteApi(widget.assetId);
            }
          },
          child: (myDashboardController.getAuctionHighlightListModel.value.data?.auctions?[widget.index].assetEdition?.assetsData?.isFavorite) == true
              ? const Icon(Icons.bookmark)
              : Icon(
                  Icons.bookmark_border,
                  color: black131313,
                ),
        ));
  }

  Future<void> favoriteApi(String? assetId) async {
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
              child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ));
        });
    SharedPreferences preferences = await SharedPreferences.getInstance();
    var response = await http.post(Uri.parse("$baseUri/favorite"), headers: {
      "Accept": "application/json",
      'Authorization': 'Bearer ${preferences.getString("token")}',
    }, body: {
      "assetId": assetId
    });

    printMyLog("isFavoriteStatusCode=====${response.statusCode}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      printMyLog("response=====${response.body}");
      printMyLog('value====>${data['data']['isFavorite']}');

      Navigator.of(context).pop();
      printMyLog("AKJ===1");
      // Update favoriteData based on the API response
      favoriteData.value = data['data']['isFavorite'] == true;
      myDashboardController.getAuctionHighlightList();
      showCustomToast(
        title: 'Success',
        description: '${data["message"]}',
        type: ToastificationType.success,
        borderColor: greenColor,
        progressColor: greenColor,
        icon: Icons.check_circle,
      );
      // Save the favorite status to SharedPreferences
      preferences.setBool('favorite_${widget.assetId}', favoriteData.value);
    } else {
      Navigator.of(context).pop();
      final data = json.decode(response.body);
      String errorMessage = data['error']["message"] ?? "Unknown error";

      printMyLog("AKJ===2");
      printMyLog("AKJ===3 $errorMessage");

      getX.Get.snackbar(
        "Error",
        errorMessage,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: black131313,
        backgroundColor: whiteColor,
      );

      // Navigate to the login page if the token is invalid
      if (errorMessage == "Invalid token!") {
        Get.toNamed(Pages.routeLoginPage);
      }
    }
  }
}
