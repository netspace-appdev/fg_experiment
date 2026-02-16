import 'dart:convert';

import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import '../../controller/dashboard_controller/my_dashboard_controller.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'dart:ui' as ui;
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;
import '../product_page_mobile_register_screen/product_page_mobile_register_screen.dart';
import 'my_dashboard_mobile_screen.dart';

class AuctionViewAllListScreen extends StatefulWidget {
  const AuctionViewAllListScreen({super.key});

  @override
  State<AuctionViewAllListScreen> createState() => _AuctionHighlightViewAllListScreenState();
}

class _AuctionHighlightViewAllListScreenState extends State<AuctionViewAllListScreen> {
  final ScrollController _scrollController = ScrollController();
  final MyDashboardController myDashboardController = Get.put(MyDashboardController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  double getTextWidth(List<String> texts, TextStyle style) {
    double totalWidth = 0.0;
    for (String text in texts) {
      final TextPainter textPainter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: 1,
        textDirection: ui.TextDirection.ltr,
      )..layout(minWidth: 0, maxWidth: double.infinity);

      totalWidth += textPainter.size.width;
    }
    return totalWidth;
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      myDashboardController.getMyAuctionViewAllList(myDashboardController.selectedText.value);
      myDashboardController.myAuctionDashboardCount();
      myDashboardController.isActive.value = true;
      myDashboardController.isMyAuctionDashboardCount.value = true;
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
    });

    super.initState();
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
            verSpace(50.h),
            Center(
              child: getIvyPrestoCustomText(
                StringFile.myAuctions,
                45.sp,
                black131313,
                weight: FontWeight.w600,
              ),
            ),
            verSpace(60.h),
            Padding(
              padding: EdgeInsets.only(left: 16.0.w, right: 0.w),
              child: Obx(
                () => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(myDashboardController.auctionList.length, (index) {
                      final TextStyle textStyle = TextStyle(
                        fontSize: 18.sp,
                        color: myDashboardController.selected.value == index ? black131313 : taupeGray,
                      );
                      var count = myDashboardController.getAuctionDashboardCountModel.value.data;
                      String text = index == 0
                          ? "(${count?.allAuctions ?? ''})"
                          : index == 1
                              ? "(${count?.liveAuctions ?? ''})"
                              : index == 2
                                  ? "(${count?.wonAuctions ?? ''})"
                                  : "(${count?.pastAuctions ?? ''})";
                      List<String> texts = [
                        myDashboardController.auctionList[index],
                        text,
                      ];
                      double textWidth = getTextWidth(texts, textStyle);
                      return InkWell(
                        onTap: () {
                          myDashboardController.selected.value = index;

                          myDashboardController.selectedText.value = myDashboardController.auctionSelectList[index];

                          myDashboardController.isActive.value = true;

                          printMyLog("ddf====${myDashboardController.selected.value}");
                          printMyLog("selectedText====${myDashboardController.selectedText.value}");
                          myDashboardController.getMyAuctionViewAllList(myDashboardController.selectedText.value);
                        },
                        child: Padding(
                          padding: EdgeInsets.only(right: (index == myDashboardController.auctionList.length - 1) ? 16.0.w : 35.w),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  getCustomText(
                                    myDashboardController.auctionList[index],
                                    18.sp,
                                    myDashboardController.selected.value == index ? black131313 : taupeGray,
                                  ),
                                  horSpace(3.w),
                                  getCustomText(
                                    text,
                                    13.sp,
                                    myDashboardController.selected.value == index ? black131313 : taupeGray,
                                  ),
                                ],
                              ),
                              Container(
                                color: myDashboardController.selected.value == index ? Colors.black : Colors.transparent,
                                width: textWidth,
                                height: 2.h,
                              )
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
            Container(
              color: colorBlack26,
              width: double.infinity.w,
              height: 1.h,
            ),
            verSpace(30.h),
            // Container(
            //   padding: EdgeInsets.only(left: 16.w),
            //   height: 510.h,
            //   child: Obx(
            //     () {
            //       return myDashboardController.isActive.value
            //           ? const Center(child: CircularProgressIndicator())
            //           : (MyDashboardController.to.myAuctionModel.value.data
            //                       ?.auctions?.isNotEmpty ??
            //                   false)
            //               ? Obx(
            //                   () {
            //                     return ListView.builder(
            //                       itemCount: MyDashboardController
            //                               .to
            //                               .myAuctionModel
            //                               .value
            //                               .data
            //                               ?.auctions
            //                               ?.length ??
            //                           0,
            //                       scrollDirection: Axis.horizontal,
            //                       itemBuilder: (context, index) {
            //                         var auction = MyDashboardController
            //                             .to
            //                             .myAuctionModel
            //                             .value
            //                             .data
            //                             ?.auctions?[index];
            //                         String? apiDate =
            //                             auction?.endTime?.toString();
            //                         String formattedDate = '';
            //
            //                         if (apiDate != null && apiDate.isNotEmpty) {
            //                           try {
            //                             DateTime parsedDate =
            //                                 DateTime.parse(apiDate);
            //                             DateFormat newFormat =
            //                                 DateFormat('dd/MM/yyyy');
            //                             formattedDate =
            //                                 newFormat.format(parsedDate);
            //                           } catch (e) {
            //                             printMyLog(
            //                                 'Error parsing date: $apiDate');
            //                             printMyLog('Exception: $e');
            //                           }
            //                         }
            //                         var thumbnailUrl =
            //                             "${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].assetEdition?.assetsData?.mainAssetUrl}";
            //                         var imageUrl = getImagePath(thumbnailUrl);
            //                         return Column(
            //                           crossAxisAlignment:
            //                               CrossAxisAlignment.start,
            //                           children: [
            //                             InkWell(
            //                               onTap: () {
            //                                 printMyLog(
            //                                     "id========${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].id}");
            //
            //                                 Get.to(
            //                                   () => ProductPageMobileRegister(
            //                                     id: MyDashboardController
            //                                         .to
            //                                         .myAuctionModel
            //                                         .value
            //                                         .data
            //                                         ?.auctions?[index]
            //                                         .id,
            //                                     assetId:
            //                                         '${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].assetEdition?.assetsData?.id}',
            //                                     endTime:
            //                                         '${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].endTime}',
            //                                     auctionId:
            //                                         '${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].auctionId}',
            //                                     currentLotNumber:
            //                                         '${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].lotNumber}',
            //                                   ),
            //                                 );
            //                                 printMyLog(
            //                                     'id===>${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].id}');
            //                                 printMyLog(
            //                                     'id===>${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].auctionId}');
            //                                 printMyLog(
            //                                     'id===>${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].lotNumber}');
            //                               },
            //                               child: Container(
            //                                 height: 510.h,
            //                                 width: 330.w,
            //                                 margin:
            //                                     EdgeInsets.only(right: 15.w),
            //                                 decoration: BoxDecoration(
            //                                   borderRadius:
            //                                       BorderRadius.circular(2),
            //                                   color: whiteColor,
            //                                 ),
            //                                 child: Padding(
            //                                   padding: EdgeInsets.symmetric(
            //                                       horizontal: 15.0.w,
            //                                       vertical: 10.h),
            //                                   child: Column(
            //                                     crossAxisAlignment:
            //                                         CrossAxisAlignment.start,
            //                                     children: [
            //                                       Row(
            //                                         children: [
            //                                           getCustomText(
            //                                             "${StringFile.lotNo} ${auction?.lotNumber ?? ''}",
            //                                             13.sp,
            //                                             black131313,
            //                                             weight: FontWeight.w300,
            //                                           ),
            //                                           const Spacer(),
            //                                           // Icon(
            //                                           //   Icons.bookmark_border,
            //                                           //   color: black131313,
            //                                           // ),
            //                                           MyDashBordAuctionFavorite(index: index,assetId: '${myDashboardController.getAuctionHighlightListModel.value.data?.auctions?[index].assetEdition?.assetId}',),
            //                                         ],
            //                                       ),
            //                                       verSpace(30.h),
            //                                       Center(
            //                                         child: Image.network(
            //                                           imageUrl,
            //                                           fit: BoxFit.cover,
            //                                           height: 297.h,
            //                                           width: 297.w,
            //                                           loadingBuilder: (BuildContext
            //                                                   context,
            //                                               Widget child,
            //                                               ImageChunkEvent?
            //                                                   loadingProgress) {
            //                                             if (loadingProgress ==
            //                                                 null) {
            //                                               return child;
            //                                             }
            //                                             return SizedBox(
            //                                               height: 297.h,
            //                                               width: 297.w,
            //                                               child: Center(
            //                                                 child:
            //                                                     CircularProgressIndicator(
            //                                                   value: loadingProgress
            //                                                               .expectedTotalBytes !=
            //                                                           null
            //                                                       ? loadingProgress
            //                                                               .cumulativeBytesLoaded /
            //                                                           loadingProgress
            //                                                               .expectedTotalBytes!
            //                                                       : null,
            //                                                 ),
            //                                               ),
            //                                             );
            //                                           },
            //                                           errorBuilder:
            //                                               (BuildContext context,
            //                                                   Object exception,
            //                                                   StackTrace?
            //                                                       stackTrace) {
            //                                             return SizedBox(
            //                                               height: 297.h,
            //                                               width: 297.w,
            //                                               child: Column(
            //                                                 mainAxisAlignment:
            //                                                     MainAxisAlignment
            //                                                         .center,
            //                                                 children: [
            //                                                   Row(
            //                                                     mainAxisAlignment:
            //                                                         MainAxisAlignment
            //                                                             .center,
            //                                                     children: [
            //                                                       Image.asset(
            //                                                         AppImages
            //                                                             .brokenImage,
            //                                                         height:
            //                                                             40.h,
            //                                                         width: 40.w,
            //                                                       ),
            //                                                       horSpace(6.w),
            //                                                       const Text(
            //                                                         'Watch',
            //                                                         style: TextStyle(
            //                                                             fontSize:
            //                                                                 20),
            //                                                       ),
            //                                                     ],
            //                                                   ),
            //                                                 ],
            //                                               ),
            //                                             );
            //                                           },
            //                                         ),
            //                                       ),
            //                                       verSpace(25.h),
            //                                       getCustomText(
            //                                         "${auction?.assetEdition?.assetsData?.name}",
            //                                         24.sp,
            //                                         black131313,
            //                                         weight: FontWeight.w500,
            //                                       ),
            //                                       verSpace(5.h),
            //                                       getCustomText(
            //                                         "${StringFile.c2010} ${auction?.assetEdition?.assetsData?.year}",
            //                                         14.sp,
            //                                         black131313,
            //                                       ),
            //                                       verSpace(5.h),
            //                                       getCustomText(
            //                                         "${auction?.assetEdition?.assetsData?.refNo ?? ''} ${auction?.assetEdition?.assetsData?.refName ?? ''}",
            //                                         overflow:
            //                                             TextOverflow.ellipsis,
            //                                         maxLines: 2,
            //                                         textAlign: TextAlign.start,
            //                                         14.sp,
            //                                         black131313,
            //                                       ),
            //                                     ],
            //                                   ),
            //                                 ),
            //                               ),
            //                             ),
            //                           ],
            //                         );
            //                       },
            //                     );
            //                   },
            //                 )
            //               : SizedBox(
            //                   height: 250.h,
            //                   child: Center(
            //                     child: getCustomText(
            //                       StringFile.noDataAvailable,
            //                       18.sp,
            //                       black131313,
            //                     ),
            //                   ),
            //                 );
            //     },
            //   ),
            // ),
            /// todo : vertical code
            Obx(
              () {
                return myDashboardController.isActive.value
                    ? const Center(child: CircularProgressIndicator())
                    : (MyDashboardController.to.myAuctionModel.value.data?.auctions?.isNotEmpty ?? false)
                        ? Column(
                            children: List.generate(
                              myDashboardController.myAuctionModel.value.data?.auctions?.length ?? 0,
                              (index) {
                                var auction = MyDashboardController.to.myAuctionModel.value.data?.auctions?[index];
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
                                var thumbnailUrl = "${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].assetEdition?.assetsData?.mainAssetUrl}";
                                var imageUrl = getImagePath(thumbnailUrl);
                                return Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 10.h),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          printMyLog("id========${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].id}");

                                          Get.to(
                                            () => ProductPageMobileRegister(
                                              id: MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].id,
                                              assetId: '${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].assetEdition?.assetsData?.id}',
                                              endTime: '${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].endTime}',
                                              auctionId: '${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].auctionId}',
                                              currentLotNumber: '${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].lotNumber}',
                                            ),
                                          );
                                          printMyLog('id===>${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].id}');
                                          printMyLog('id===>${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].auctionId}');
                                          printMyLog('id===>${MyDashboardController.to.myAuctionModel.value.data?.auctions?[index].lotNumber}');
                                        },
                                        child: Container(
                                          // height: 510.h,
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
                                                      "${StringFile.lotNo} ${auction?.lotNumber ?? ''}",
                                                      13.sp,
                                                      black131313,
                                                      weight: FontWeight.w300,
                                                    ),
                                                    const Spacer(),
                                                    // Icon(
                                                    //   Icons.bookmark_border,
                                                    //   color: black131313,
                                                    // ),
                                                    MyDashBordViewAuctionFavorite(
                                                      index: index,
                                                      assetId: '${myDashboardController.myAuctionModel.value.data?.auctions?[index].assetEdition?.assetId}',
                                                    ),
                                                  ],
                                                ),
                                                verSpace(30.h),
                                                Center(
                                                  child: Image.network(
                                                    imageUrl,
                                                    fit: BoxFit.cover,
                                                    // height: 297.h,
                                                    width: double.infinity.w,
                                                    loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                                      if (loadingProgress == null) {
                                                        return child;
                                                      }
                                                      return SizedBox(
                                                        height: 297.h,
                                                        width: 297.w,
                                                        child: Center(
                                                          child: CircularProgressIndicator(
                                                            value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                                          ),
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
                                                verSpace(25.h),
                                                getCustomText(
                                                  "${auction?.assetEdition?.assetsData?.name}",
                                                  24.sp,
                                                  black131313,
                                                  weight: FontWeight.w500,
                                                ),
                                                verSpace(5.h),
                                                getCustomText(
                                                  "${StringFile.c2010} ${auction?.assetEdition?.assetsData?.year}",
                                                  14.sp,
                                                  black131313,
                                                ),
                                                verSpace(5.h),
                                                getCustomText(
                                                  "${auction?.assetEdition?.assetsData?.refNo ?? ''} ${auction?.assetEdition?.assetsData?.refName ?? ''}",
                                                  overflow: TextOverflow.ellipsis,
                                                  maxLines: 2,
                                                  textAlign: TextAlign.start,
                                                  14.sp,
                                                  black131313,
                                                ),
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
                          )
                        : SizedBox(
                            height: 250.h,
                            child: Center(
                              child: getCustomText(
                                StringFile.noDataAvailable,
                                18.sp,
                                black131313,
                              ),
                            ),
                          );
              },
            ),
            verSpace(100.h),
            const FooterBarMobile(),
          ],
        ),
      ),
    );
  }
}

class MyDashBordViewAuctionFavorite extends StatefulWidget {
  final String assetId;
  final int index;

  const MyDashBordViewAuctionFavorite({super.key, required this.assetId, required this.index});

  @override
  State<MyDashBordViewAuctionFavorite> createState() => _MyDashBordViewAuctionFavoriteState();
}

class _MyDashBordViewAuctionFavoriteState extends State<MyDashBordViewAuctionFavorite> {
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
          child: (myDashboardController.myAuctionModel.value.data?.auctions?[widget.index].assetEdition?.assetsData?.isFavorite) == true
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
      myDashboardController.getMyAuctionViewAllList(myDashboardController.selectedText.value);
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
