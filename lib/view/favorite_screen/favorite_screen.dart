import 'package:get/get.dart';
import 'package:get/get.dart' as getX;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../controller/buy_controller/buy_now_details_controller_v1.dart';
import '../../controller/dashboard_controller/my_dashboard_controller.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../product_page_mobile_register_screen/product_page_mobile_register_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final MyDashboardController myDashboardController = Get.put(MyDashboardController());
  // bool isActive = true;
  String userID = '';
  String? token;

  BuyNowDetailsControllerV1  buyNowDetailsControllerV1 =Get.find();
  BuyNowControllerV1  buyNowControllerV1 =Get.find();


  @override
  void initState() {
    super.initState();
    // Call the asynchronous method

    WidgetsBinding.instance.addPostFrameCallback((_) {
      myDashboardController.isActive.value = true;
      initializeState();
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

  Future<void> initializeState() async {

    SharedPreferences preferences = await SharedPreferences.getInstance();
    // Perform asynchronous operations here
    myDashboardController.getAllFavoriteCall();
    token = preferences.getString("token");
    // if (token == null) {
    //     myDashboardController.isActive.value = false;
    //   return;
    // }
    userID = preferences.getString("UserID") ?? '';
    // Any other async operations can be added here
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
        backgroundColor: black131313,
        child: const DrawerOpen(),
      ),
      body: Obx(
        () {
          print("yDashboardController.isActive.value===>${myDashboardController.isActive.value}");
          return myDashboardController.isActive.value
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  controller: _scrollController,
                  child: Column(
                    children: [
                      verSpace(30.h),
                      Center(
                        child: getCustomText(
                          StringFile.myFavorites,
                          30.sp,
                          black131313,
                          weight: FontWeight.w500,
                        ),
                      ),
                      verSpace(40.h),
                      token == null || userID.isEmpty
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
                          : SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Column(
                          children: List.generate(
                            MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?.length ?? 0,
                                (index) {
                              var listData = MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index];

                              double calculateAverage(String bidAmount, String upperLimit) {
                                // Parse the strings to doubles
                                double bid = double.tryParse(bidAmount) ?? 0.0;

                                // Calculate the average
                                return bid + ((bid * 5) / 100);
                              }

                              String bidAmount = "${listData?.asset?.auction?.currentBidData?.bidAmount}";
                              String upperLimit = "${listData?.asset?.auction?.currentBidData?.upperLimit}";

                              double average = calculateAverage(bidAmount, upperLimit);
                              var thumbnailUrl = "${MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList?[index].asset?.mainAssetUrl}";
                              var imageUrl = getImagePath(thumbnailUrl);

                              // String formatToUSD(int amount) {
                              //   // Assuming you want to format the amount into USD format, like $100.00
                              //   return '\$${amount.toStringAsFixed(2)}';
                              // }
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

                              return Padding(
                                padding: EdgeInsets.only(bottom: 25.0.h, left: 16.w, right: 16.w),
                                child: Container(
                                  // height: 522.h,
                                  width: double.infinity,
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

                                        buyNowDetailsControllerV1.fromWhere.value = "museum";
                                        Get.toNamed(Pages.routeBuyNowDetailsScreenV1, arguments: {
                                          "index":index,
                                          "id": buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].id,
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
                                                  printMyLog('id====>${listData?.id}');
                                                  myDashboardController.favoriteApi(context, listData?.asset?.id).then(
                                                        (value) {
                                                      myDashboardController.getAllFavoriteCall();
                                                      myDashboardController.isActive.value = true;
                                                    },
                                                  );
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
                                            printMyLog("id========${listData?.id}");
                                            Get.to(
                                                  () => ProductPageMobileRegister(
                                                id: listData?.id,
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
                                                        '${StringFile.lotNo} ${listData?.asset?.auction?.lotNumber ?? ''}',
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
                                                        printMyLog('favoriteApi id====>${listData?.assetId}');
                                                        myDashboardController.favoriteApi(context, listData?.asset?.id).then(
                                                              (value) {
                                                            myDashboardController.getAllFavoriteCall();
                                                            myDashboardController.isActive.value = true;
                                                          },
                                                        );
                                                      },
                                                      child: const Icon(Icons.bookmark),
                                                    ),
                                                  ],
                                                ),
                                                verSpace(30.h),
                                                Center(
                                                  child: Image.network(
                                                    imageUrl,
                                                    filterQuality: FilterQuality.high,
                                                    fit: BoxFit.cover,
                                                    width: double.infinity,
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
                                                            "${StringFile.ref2650Santos} ${listData?.asset?.refNo} ${listData?.asset?.refName}",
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
                                       /* Get.to(BuyNowDetailScreen(
                                          id: listData?.asset?.id,
                                        ));*/
                                        buyNowDetailsControllerV1.fromWhere.value = "buy";
                                        Get.toNamed(Pages.routeBuyNowDetailsScreenV1, arguments: {
                                          "index":index,
                                          "id": buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].id,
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
                                                  printMyLog('id====>${listData?.id}');
                                                  myDashboardController.favoriteApi(context, listData?.asset?.id).then(
                                                        (value) {
                                                      myDashboardController.getAllFavoriteCall();
                                                      myDashboardController.isActive.value = true;
                                                    },
                                                  );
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
                                                      "${listData?.asset?.refNo} ${listData?.asset?.refName}",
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
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      ///pancode
                      // Load More Button
                      if (myDashboardController.hasMoreData.value)

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0.w),

                          child:
                          myDashboardController.isLoadingMore.value
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                          )
                              :
                          CustomAppButton(
                            text: StringFile.loadMore,
                            color: black131313,
                            textColor: backgroundColor,
                            buttonTapped: () {
                              if (!myDashboardController.isLoadingMore.value) {
                                myDashboardController.getAllFavoriteCall(isLoadMore: true);
                              }
                            },
                          ),
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.all(10),
                          child: Text("No more data"),
                        ),
                      verSpace(100.h),


                      const FooterBarMobile(),
                    ],
                  ),
                );
        },
      ),
    );
  }

  // Future<void> getAllFavoriteCall() async {
  //   SharedPreferences preferences = await SharedPreferences.getInstance();
  //   String? token = preferences.getString("token");
  //   if (token == null) {
  //     printMyLog('Token is null. Cannot proceed with the API call.');
  //     return; // or handle accordingly
  //   }
  //   try {
  //     var response = await http.get(
  //       Uri.parse("$baseUri/favorite?page=1&items=1000"),
  //       headers: {
  //         'Authorization': 'Bearer ${preferences.getString("token")}',
  //       },
  //     );
  //     printMyLog("Response Status Code: ${response.statusCode}");
  //     printMyLog("Response Body: ${response.body}");
  //     printMyLog("url: $baseUri/favorite?page=1&items=1000");
  //
  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       if (data != null &&
  //           data['data'] != null &&
  //           data['data']['favoriteList'] != null) {
  //         if (mounted) {
  //           setState(() {
  //             MyDashboardController.to.getAllFavoriteModel.value =
  //                 GetAllFavoriteModel.fromJson(data);
  //           });
  //         }
  //       } else {
  //         printMyLog("Response data structure is unexpected.");
  //       }
  //     } else {
  //       // Handle error responses
  //       final errorData = json.decode(response.body);
  //       if (errorData['error']['message'] == "Invalid token!") {
  //         printMyLog('Invalid token: ${response.statusCode}');
  //         preferences.remove("token"); // Clear the token
  //         Get.offAll(() => const LoginScreen()); // Navigate to login screen
  //       } else {
  //         printMyLog('Failed to load data: ${response.statusCode}');
  //         Get.snackbar(
  //           "Error",
  //           '${response.statusCode}',
  //           margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
  //           colorText: whiteColor,
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     printMyLog('Error occurred: $e');
  //     getX.Get.snackbar(
  //       "Error",
  //       '$e',
  //       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
  //       colorText: black131313,
  //       backgroundColor: whiteColor,
  //     );
  //   }
  //
  //   if (MyDashboardController.to.getAllFavoriteModel.value.data?.favoriteList !=
  //           null &&
  //       MyDashboardController
  //           .to.getAllFavoriteModel.value.data!.favoriteList!.isNotEmpty) {
  //     printMyLog(
  //         "First Data ID: ${MyDashboardController.to.getAllFavoriteModel.value.data!.favoriteList?.first.id}");
  //   } else {
  //     printMyLog("Detail model or data is null or empty");
  //     getX.Get.snackbar(
  //       "Error",
  //       'Favorite data is null or empty',
  //       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
  //       colorText: black131313,
  //       backgroundColor: whiteColor,
  //     );
  //   }
  // }
}
