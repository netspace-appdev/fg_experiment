import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/controller/museum_controller/museum_controller_v1.dart';
import 'package:shaerylproject/utils/v1_helper_tools/CustomSkelton.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:youtube_player_iframe/youtube_player_iframe.dart'; // Commented out - using custom YouTube player instead
import '../auction_mobile_screen/you_tube_video/pages/youTube_video_screen_v1.dart'; // Using working YouTube player from auction screen

import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../controller/buy_controller/buy_now_details_controller_v1.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';

import '../../utils/custom_widget_v1/CustomImageWidget.dart';
import '../../utils/custom_widget_v1/CustomSearchBox.dart';
import '../../utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/widgets/common_app_bar.dart' as commonAppBar;

import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../view/buy_screen/modeal_data.dart'  as md;

class MuseumScreenV1 extends StatelessWidget {
  MuseumScreenV1({super.key});

  ///old code buy
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  BuyNowControllerV1 buyNowControllerV1 =Get.find();
  final formKey = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();
  ///old code buy end
  MuseumControllerV1 museumControllerV1 =Get.find();

  @override
  Widget build(BuildContext context) {


    return Obx(()=>SafeArea(
      child: Scaffold(

        key: _scaffoldKey,
        appBar:  museumControllerV1.isFullScreenMain.value?null: commonAppBar.CommonAppBar1(
          scaffoldKey: _scaffoldKey,
          scrollController: _scrollController,
        ),
        drawer: Drawer(
          width: double.infinity,
          backgroundColor: black131313,
          child: const commonAppBar.DrawerOpen(),
        ),
        body: SingleChildScrollView(
          controller: museumControllerV1.scrollController3,
          child: Column(
            children: [
             // verSpace(20.h),

              // ===== OLD YOUTUBE PLAYER (COMMENTED OUT) =====
              // Stack(
              //   children: [
              //     SizedBox(
              //       height: museumControllerV1.isFullScreenMain.value
              //           ? MediaQuery.of(context).size.height
              //           : 220, // normal height
              //       width: museumControllerV1.isFullScreenMain.value
              //           ? MediaQuery.of(context).size.width
              //           : double.infinity,
              //       child: YoutubePlayerScaffold(
              //         controller: museumControllerV1.youtubeController,
              //         aspectRatio: 16 / 9,
              //         builder: (context, player) {
              //           return player;
              //         },
              //       ),
              //     ),
              //     Positioned(
              //       bottom: 30,
              //       right: 00,
              //       child: IconButton(
              //         icon: Icon(
              //           museumControllerV1.isFullScreenMain.value
              //               ? Icons.fullscreen_exit
              //               : Icons.fullscreen,
              //           color: Colors.white70,
              //           size: 28,
              //         ),
              //         onPressed: () {
              //           if (museumControllerV1.isFullScreenMain.value) {
              //             museumControllerV1.youtubeController.exitFullScreen();
              //           } else {
              //             museumControllerV1.youtubeController.enterFullScreen();
              //           }
              //         },
              //       ),
              //     ),
              //   ],
              // ),
              // ===== END OLD YOUTUBE PLAYER =====
              
              // ===== NEW YOUTUBE PLAYER (from auction screen) =====
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 200.h, // Same height as auction screen
                  child: YouTubeVideoScreenV1(
                    videoId: 'bEBo8Ve14MU', // Original museum video ID
                    onFullScreen: (isFullScreen) {
                      // Optional: handle fullscreen state if needed
                    },
                    onController: (controller) {
                      // Optional: store controller if needed
                    },
                  ),
                ),
              ),
              // ===== END NEW YOUTUBE PLAYER =====

              verSpace(50.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.h),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    getCustomText(
                      StringFile.welcomeToOurMuseum,
                      //
                      20.sp,
                      black131313,
                    ),
                    verSpace(40.h),
                    getCustomText(
                      StringFile.locatedAt,
                      16.sp,
                      black131313,
                      weight: FontWeight.w300,
                    ),
                    verSpace(5.h),
                    getCustomText(
                      StringFile.addressName,
                      // 18.sp,
                      20.sp,
                      black131313,
                    ),
                    verSpace(5.h),
                    getCustomText(
                      StringFile.freeParking,
                      // 15.sp,
                      18.sp,
                      taupeGray,
                    ),
                    verSpace(40.h),
                    getCustomText(
                      StringFile.openingHours,
                      16.sp,
                      black131313,
                      weight: FontWeight.w300,
                    ),
                    verSpace(20.h),
                    getCustomText(
                      StringFile.dateAndTime,
                      18.sp,
                      black131313,
                    ),
                    verSpace(5.h),
                    getCustomText(
                      'live Auction Hours',
                      14.sp,
                      black131313,
                    ),
                    verSpace(5.h),
                    getCustomText(
                      StringFile.closed,
                      // 16.sp,
                      18.sp,
                      taupeGray,
                    ),
                    verSpace(50.h),
                    CustomAppButton(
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
              ),
              verSpace(80.h),
              InkWell(
                onTap: () {},
                child: Center(
                  child: getIvyPrestoCustomText(
                    StringFile.ourCollections,
                    45.sp,
                    black131313,
                    weight: FontWeight.w600,
                    letterSpacing: 2.3,
                  ),
                ),
              ),
              verSpace(5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  getCustomText(StringFile.followIsOn, 16.sp, black131313, height: 1),
                  horSpace(5.w),
                  InkWell(
                    onTap: () async {
                      final url = StringFile.instagramLink;
                      if (await canLaunch(url)) {
                        await launch(url, forceWebView: true, enableJavaScript: true);
                      } else {
                        throw 'Could not launch $url';
                      }
                    },
                    child: SvgPicture.asset(
                      AppImages.darkInstagram,
                      height: 16.h,
                      width: 16.w,
                    ),
                  ),
                  horSpace(5.w),
                  getCustomText(StringFile.forTheLatestUpdates, 16.sp, black131313, height: 1),
                ],
              ),
              verSpace(100.h),

              ///buy code
              verSpace(10.h),
              Container(
                height: 55.h,
                width: double.infinity.w,
                decoration: BoxDecoration(color: backgroundColor, border: Border.all(color: greyShade500)),
                child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                    child: Row(
                      children: [
                        Obx(
                              () {
                            return buyNowControllerV1.isSearching.value
                                ? Padding(
                              padding: EdgeInsets.symmetric(vertical: 5.0.h),

                              child: CustomSearchBox(
                                controller: buyNowControllerV1.isSearchingController,
                                hintText: "   Search",
                                debounceDuration: const Duration(milliseconds: 500),
                                onSearch: (value) async {
                                  buyNowControllerV1.isActive.value = true;
                                  await buyNowControllerV1.getMuseumApi(
                                    museumControllerV1.selectedCategoryId.value==0?[]: [museumControllerV1.selectedCategoryId.value],
                                    buyNowControllerV1.sortByString.value,
                                    buyNowControllerV1.orderByString.value,
                                    "museum",
                                    buyNowControllerV1.minPriceController.text,
                                    buyNowControllerV1.maxPriceController.text,
                                    buyNowControllerV1.formattedStartDate.value,
                                    buyNowControllerV1.formattedEndDate.value,
                                    buyNowControllerV1.isSearchingController.text,
                                    buyNowControllerV1.isSelectedBrands.text,
                                    buyNowControllerV1.currentTabIndex.value,
                                      false,
                                      false
                                  );;
                                  buyNowControllerV1.isActive.value = false;
                                },
                                onSubmit: () async {
                                  buyNowControllerV1.isActive.value = true;
                                  await buyNowControllerV1.getMuseumApi(
                                    museumControllerV1.selectedCategoryId.value==0?[]: [museumControllerV1.selectedCategoryId.value],
                                    buyNowControllerV1.sortByString.value,
                                    buyNowControllerV1.orderByString.value,
                                    "museum",
                                    buyNowControllerV1.minPriceController.text,
                                    buyNowControllerV1.maxPriceController.text,
                                    buyNowControllerV1.formattedStartDate.value,
                                    buyNowControllerV1.formattedEndDate.value,
                                    buyNowControllerV1.isSearchingController.text,
                                    buyNowControllerV1.isSelectedBrands.text,
                                    buyNowControllerV1.currentTabIndex.value,
                                      false,
                                      false
                                  );
                                  buyNowControllerV1.isActive.value = false;
                                },
                              )
                              ,
                            )
                                : const SizedBox();
                          },
                        ),

                        Obx(
                              () {
                            return (!buyNowControllerV1.isSearching.value)
                                ? GestureDetector(
                              onTap: () {
                                buyNowControllerV1.isSearching.value = true;
                              },
                              child: SvgPicture.asset(
                                AppImages.searchImage,
                                height: 18.h,
                                width: 18.w,
                              ),
                            )
                                : const SizedBox();
                          },
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            buyNowControllerV1.isSearching.value = false;
                            buyNowControllerV1.fromWhere.value = "museum";

                            Get.toNamed(Pages.routeBuyFilterScreenV1);
                          },
                          child: SvgPicture.asset(
                            AppImages.filterImage,
                            height: 18.h,
                            width: 18.w,
                          ),
                        ),
                      ],
                    )),
              ),


              verSpace(40.h),
              Center(
                child: getIvyPrestoCustomText(
                  StringFile.museum,
                  45.sp,
                  black131313,
                  letterSpacing: 2.3,
                  weight: FontWeight.w500,
                ),
              ),
              verSpace(60.h),

              ///experiemnt
              Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: Obx(() {
                  final categories = museumControllerV1.museumCountModel.value.data ?? [];

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(categories.length, (index) {
                        final category = categories[index];
                        final isSelected = museumControllerV1.selectedCategoryId.value == category.categoryId;

                        // Combine category name + count
                        final List<String> texts = [
                          category.categoryName ?? "",
                          "${category.assetCount ?? 0}",
                        ];

                        final textStyle = TextStyle(
                          fontSize: 18.sp,
                          color: isSelected ? black131313 : taupeGray,
                        );

                        final double textWidth = getTextListWidth(texts, textStyle);

                        return InkWell(
                          onTap: () => museumControllerV1.selectCategory(category.categoryId ?? 0),
                          child: Padding(
                            padding: EdgeInsets.only(right: index == categories.length - 1 ? 16.w : 40.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    getCustomText(category.categoryName ?? "", 18.sp,
                                        isSelected ? black131313 : taupeGray),
                                    getCustomText(" (${category.assetCount ?? 0})", 15.sp,
                                        isSelected ? black131313 : taupeGray),
                                  ],
                                ),
                                Container(
                                  color: isSelected ? Colors.black : Colors.transparent,
                                  width: textWidth,
                                  height: 2.h,
                                )
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ),


              ///buy code

              Container(
                color: colorBlack26,
                width: double.infinity.w,
                height: 1.h,
              ),
              verSpace(40.h),

              Obx(() {
                return buyNowControllerV1.isActive.value
                    ? SizedBox(
                  height: 400.h,
                  child:  Center(child: CustomSkeleton.buyNowGridShimmer(context)),
                )
                    : ( buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?.isEmpty ?? true)//buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?.isEmpty ?? true
                    ? SizedBox(
                  height: 250.h,
                  child: Container(
                    height: 400.h,
                    child:  Center(child: Image.asset(AppImages.ndaImage,)
                    ),
                  ),
                )

                    :  GridView.builder(
                  ///later
                  cacheExtent: 300, // Load only a few items ahead
                  addAutomaticKeepAlives: false,
                  ///later end
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10.w,
                    mainAxisSpacing: 10.h,
                    childAspectRatio: 0.4,
                  ),
                  itemCount: buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?.length ?? 0,
                  itemBuilder: (context, index) {
                    md.ModelData status = buyNowControllerV1.getStatusFromDataSync(buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].enquiryDetail ?? []);


                    return InkWell(
                      onTap: () {
                        /* BuyNowDetailsControllerV1  buyNowDetailsControllerV1 =Get.find();
                        buyNowDetailsControllerV1.getBuyNowDetailApi(id: buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].id ?? '');
                        buyNowDetailsControllerV1.fromWhere.value = "museum";
                        Get.toNamed(Pages.routeBuyNowDetailsScreenV1, arguments: {"index":index});*/

                        BuyNowDetailsControllerV1  buyNowDetailsControllerV1 =Get.find();
                        buyNowDetailsControllerV1.getBuyNowDetailApi(id: buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].id ?? '');
                        buyNowControllerV1.sortByString.value="";
                        buyNowControllerV1.sortByString.value="";
                        buyNowDetailsControllerV1.getUserMuseumAssetsIds(
                          category:buyNowControllerV1.selectedCategoryId,
                          sortBy:buyNowControllerV1.sortByString.value,
                          orderBy:buyNowControllerV1.sortByString.value,
                          minPrice:buyNowControllerV1.minPriceController.text,
                          maxPrice: buyNowControllerV1.maxPriceController.text,
                          from: buyNowControllerV1.maxPriceController.text,
                          to:buyNowControllerV1.formattedEndDate.value,
                          brand:buyNowControllerV1.isSelectedBrands.text,
                          buyType:buyNowControllerV1.selectedBuyNow1.value,
                        );
                        buyNowDetailsControllerV1.fromWhere.value = "museum";
                        Get.toNamed(Pages.routeBuyNowDetailsScreenV1, arguments: {
                          "index":index,
                          "id": buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].id,
                        });
                      },
                      child: Container(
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
                                  Expanded(
                                    flex: 7,
                                    child: getCustomText(
                                      '${StringFile.lotNo} ${buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].lotNumber ?? ''}',
                                      13.sp,
                                      black131313,
                                      weight: FontWeight.w300,
                                    ),
                                  ),
                                  const Spacer(),

                                  Obx(() {
                                    final asset = buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index];

                                    if (asset == null) return const SizedBox();

                                    return InkWell(
                                      onTap: () {
                                        // Call API when tapped
                                        buyNowControllerV1.toggleFavorite(asset.id.toString());
                                      },
                                      child: Icon(
                                        asset.isFavorite == true ? Icons.bookmark : Icons.bookmark_border,
                                        size: 25,
                                        color: asset.isFavorite == true ?  black131313 : Colors.black,
                                      ),
                                    );
                                  }),

                                ],
                              ),
                              verSpace(30.h),
                              Container(
                                height: 150.h, // Adjust height as needed
                                width: double.infinity,
                                color: Colors.white,
                                child: Center(

                                  child: CustomImageWidget(
                                    imageUrl: getImagePath("${buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].mainAssetUrl}"),
                                    height: 150.h, // Adjust height as needed
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    cacheManger: buyNowControllerV1.customCacheManager,
                                  ),


                                ),
                              ),
                              verSpace(30.h),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    getCustomText(
                                        (buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].name ?? ''),
                                        20.sp,
                                        black131313,
                                        weight: FontWeight.bold,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis
                                    ),
                                    verSpace(5.h),
                                    getCustomText(
                                      "${StringFile.c2010} ${buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].year}",
                                      textAlign: TextAlign.start,
                                      14.sp,
                                      black131313,
                                    ),
                                    verSpace(5.h),
                                    getCustomText(
                                      "${buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].refNo}",
                                      14.sp,
                                      black131313,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      textAlign: TextAlign.start,
                                    ),
                                  ],
                                ),
                              ),
                              verSpace(15.h),
                              CustomAppButton(
                                width: double.infinity,
                                height: 40.h,
                                checkVertical: true,
                                text: StringFile.enquire,
                                textColor: whiteColor,
                                border: Border.all(color: backgroundColor, width: 1),
                                buttonTapped: () async {
                                  if (buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].buyType == 'sold') {
                                    return;
                                  }
                                  SharedPreferences preferences = await SharedPreferences.getInstance();

                                  if (buyNowControllerV1.token == null || buyNowControllerV1.userId!.isEmpty || await buyNowControllerV1.isTokenExpired()) {

                                    Get.toNamed(Pages.routeLoginPage);

                                    return;
                                  }
                                  if (status != null && !status.onTap) {
                                    return;
                                  } else {
                                    buyNowControllerV1.assetNameController.text = buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].name ?? '';
                                    buyNowControllerV1.priceController.text = buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].primarySalePrice ?? '0';
                                    buyNowControllerV1.enquiryDescriptionController.text = buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].description ?? '';
                                    buyNowControllerV1.skuNumberController.text = buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].sku ?? '';
                                    buyNowControllerV1.userNameController.text = "${preferences.getString("userName")}";
                                    buyNowControllerV1.nameController1.text = "${preferences.getString("firstName")}";
                                    showDialog(
                                      barrierDismissible: false,
                                      context: context,
                                      builder: (context) {
                                        return showDialogBox(context, index);
                                      },
                                    );

                                    ///new code pancode





                                  }
                                },
                                color: (buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].buyType == 'sold')
                                    ? customColor
                                    : (status != null && !status.onTap)
                                    ? customColor
                                    : customColor1,
                              ),
                              verSpace(6.h),
                              status == null
                                  ? const SizedBox()
                                  : Row(
                                children: [
                                  getCustomText(
                                    "Status :",
                                    14.sp,
                                    black131313,
                                  ),
                                  horSpace(2.h),
                                  (buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].buyType == 'sold') ? getCustomText(StringFile.sold, 14.sp, black131313, weight: FontWeight.w600) : getCustomText((status.value == "fromSelf") ? "Available" : status.value, 14.sp, black131313, weight: FontWeight.w600)
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );

              },
              ),
              verSpace(30.h),
             /* Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Obx(
                      () {
                    return Column(
                      children: [
                        if (!buyNowControllerV1.isShowAll.value && buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList != null && buyNowControllerV1.getBuyNowListDataModel.value.data!.assetList!.length < (buyNowControllerV1.getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 0))
                          buyNowControllerV1.isItemLoading.value?
                          const SizedBox(
                            width: 25,
                            height: 25,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                          ) :

                          CustomAppButton(
                            text: StringFile.loadMore,
                            color: black131313,
                            textColor: backgroundColor,
                            buttonTapped: () {
                              buyNowControllerV1.currentPage.value += 1;

                              buyNowControllerV1.getMuseumApi(
                                museumControllerV1.selectedCategoryId.value==0?[]: [museumControllerV1.selectedCategoryId.value],
                                buyNowControllerV1.sortByString.value,
                                buyNowControllerV1.orderByString.value,
                                "museum",
                                buyNowControllerV1.minPriceController.text,
                                buyNowControllerV1.maxPriceController.text,
                                buyNowControllerV1.formattedStartDate.value,
                                buyNowControllerV1.formattedEndDate.value,
                                buyNowControllerV1.isSearchingController.text,
                                buyNowControllerV1.isSelectedBrands.text,
                                buyNowControllerV1.currentTabIndex.value,

                              );

                            },
                          ),
                        verSpace(10.h),
                        if (!buyNowControllerV1.isShowAll.value && buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList != null && buyNowControllerV1.getBuyNowListDataModel.value.data!.assetList!.length < (buyNowControllerV1.getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 0))

                          CustomAppButton(
                            text: StringFile.showAll,
                            color: backgroundColor,
                            textColor: black131313,
                            border: Border.all(color: black131313),
                            buttonTapped: () {
                              buyNowControllerV1.isShowAll.value = true;
                              buyNowControllerV1.isActive.value = true;
                              buyNowControllerV1.getMuseumApi(
                                museumControllerV1.selectedCategoryId.value==0?[]: [museumControllerV1.selectedCategoryId.value],
                                buyNowControllerV1.sortByString.value,
                                buyNowControllerV1.orderByString.value,
                                "museum",
                                buyNowControllerV1.minPriceController.text,
                                buyNowControllerV1.maxPriceController.text,
                                buyNowControllerV1.formattedStartDate.value,
                                buyNowControllerV1.formattedEndDate.value,
                                buyNowControllerV1.isSearchingController.text,
                                buyNowControllerV1.isSelectedBrands.text,
                                buyNowControllerV1.currentTabIndex.value,
                              );
                            },
                          ),

                      ],
                    );
                  },
                ),
              ),*/

              // FIXED UI CODE
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Obx(() {
                  final hasMoreItems = (buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?.length ?? 0) <
                      (buyNowControllerV1.getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 0);

                  final shouldShowButtons = !buyNowControllerV1.isShowAll.value &&
                      buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList != null &&
                      hasMoreItems;

                  return Column(
                    children: [
                      // Load More Button
                      if (shouldShowButtons)
                        buyNowControllerV1.isItemLoading.value
                            ? const SizedBox(
                          width: 25,
                          height: 25,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                            : CustomAppButton(
                          text: StringFile.loadMore,
                          color: black131313,
                          textColor: backgroundColor,
                          buttonTapped: () {
                            buyNowControllerV1.currentPage.value += 1;

                            buyNowControllerV1.getMuseumApi(
                              museumControllerV1.selectedCategoryId.value==0?[]: [museumControllerV1.selectedCategoryId.value],
                              buyNowControllerV1.sortByString.value,
                              buyNowControllerV1.orderByString.value,
                              "museum",
                              buyNowControllerV1.minPriceController.text,
                              buyNowControllerV1.maxPriceController.text,
                              buyNowControllerV1.formattedStartDate.value,
                              buyNowControllerV1.formattedEndDate.value,
                              buyNowControllerV1.isSearchingController.text,
                              buyNowControllerV1.isSelectedBrands.text,
                              buyNowControllerV1.currentTabIndex.value,
                              true,
                              false

                            );

                          },
                        ),

                      verSpace(10.h),

                      // Show All Button
                      if (shouldShowButtons)
                        buyNowControllerV1.isShowAllLoading.value
                            ? const SizedBox(
                          width: 25,
                          height: 25,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                            : CustomAppButton(
                          text: StringFile.showAll,
                          color: backgroundColor,
                          textColor: black131313,
                          border: Border.all(color: black131313),
                          buttonTapped: () {
                            buyNowControllerV1.isShowAll.value = true;
                            buyNowControllerV1.isActive.value = true;
                            buyNowControllerV1.getMuseumApi(
                              museumControllerV1.selectedCategoryId.value==0?[]: [museumControllerV1.selectedCategoryId.value],
                              buyNowControllerV1.sortByString.value,
                              buyNowControllerV1.orderByString.value,
                              "museum",
                              buyNowControllerV1.minPriceController.text,
                              buyNowControllerV1.maxPriceController.text,
                              buyNowControllerV1.formattedStartDate.value,
                              buyNowControllerV1.formattedEndDate.value,
                              buyNowControllerV1.isSearchingController.text,
                              buyNowControllerV1.isSelectedBrands.text,
                              buyNowControllerV1.currentTabIndex.value,
                              false,
                              true
                            );
                          },
                        ),
                    ],
                  );
                }),
              ),
              verSpace(50.h),
              Container(
                width: double.infinity,
                color: black131313,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verSpace(60.h),
                      getIvyPrestoCustomText(
                        StringFile.canNotFindWhat,
                        30.sp,
                        backgroundColor,
                        weight: FontWeight.w600,
                        letterSpacing: 1.3,
                      ),
                      verSpace(30.h),
                      getCustomText(
                        StringFile.atFutureGrailWeHave,
                        15.sp,
                        backgroundColor,
                      ),
                      verSpace(30.h),
                      getCustomText(
                        StringFile.getInTouchOut,
                        15.sp,
                        backgroundColor,
                      ),
                      verSpace(70.h),
                    ],
                  ),
                ),
              ),
              const FooterBarMobile(),
            ],
          ),
        ),
       /* floatingActionButton:  Visibility(
          visible: !museumControllerV1.isFullScreenMain.value,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3), // 👈 white border
            ),
            child: FloatingActionButton(
              onPressed: () {
                if (museumControllerV1.isAtTop.value) {
                  museumControllerV1.scrollToBottom();
                } else {
                  museumControllerV1.scrollToTop();
                }
              },
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30), // Gives it a rounded pill shape

              ),

              elevation: 8,
              splashColor: Colors.white,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  museumControllerV1.isAtTop.value
                      ? Icons.arrow_downward
                      : Icons.arrow_upward,
                  color: Colors.white,
                  size: 28, // Slightly larger icon
                ),
              ),
            ),
          ),
        ),*/
        floatingActionButton:  Visibility(
          visible: !museumControllerV1.isFullScreenMain.value,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3), // 👈 white border
            ),
            child: FloatingActionButton(
              onPressed: () async {
                if (museumControllerV1.isAtTop.value) {
                  await museumControllerV1.scrollController3.animateTo(
                    museumControllerV1.scrollController3.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                  museumControllerV1.isAtTop.value = false;
                } else {
                  await  museumControllerV1.scrollController3.animateTo(
                    0,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                  museumControllerV1.isAtTop.value = true;
                }
              },
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30), // Gives it a rounded pill shape

              ),

              elevation: 8,
              splashColor: Colors.white,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Obx(()=>Icon(
                  museumControllerV1.isAtTop.value
                      ? Icons.arrow_downward
                      : Icons.arrow_upward,
                  color: Colors.white,
                  size: 28, // Slightly larger icon
                )),
              ),
            ),
          ),
        ),
      ),

    ));
  }

  Widget showDialogBox(BuildContext context, int index){
    return Dialog(
      backgroundColor: Colors.white,
      alignment: Alignment.center,
      insetPadding: EdgeInsets.symmetric(horizontal: 15.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  verSpace(40.h),
                  Row(
                    children: [
                      Text(
                        StringFile.enquiryForAsset,
                        style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w500),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          Get.back();
                        },
                        child: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  verSpace(25.h),
                  PersonalInfoTextField(
                    height: 3.h,
                    hintText: StringFile.assetName,
                    controller: buyNowControllerV1.assetNameController,
                    focusedBorderColor: false,
                    enabledBorder: true,
                    fontWeight: FontWeight.w400,
                    title: 'Asset Name',
                    titleTextShow: true,
                    readOnly: true,
                  ),
                  verSpace(15.h),
                  PersonalInfoTextField(
                    hintText: StringFile.price,
                    controller: buyNowControllerV1.priceController,
                    enabledBorder: true,
                    fontWeight: FontWeight.w400,
                    height: 3.h,
                    title: 'Price',
                    titleTextShow: true,
                    readOnly: true,
                  ),
                  verSpace(15.h),
                  PersonalInfoTextField(
                    hintText: StringFile.skuNumber,
                    controller: buyNowControllerV1.skuNumberController,
                    enabledBorder: true,
                    fontWeight: FontWeight.w400,
                    height: 3.h,
                    title: 'SKU Number',
                    titleTextShow: false,
                    readOnly: true,
                  ),
                  verSpace(15.h),
                  PersonalInfoTextField(
                    hintText: StringFile.username,
                    controller: buyNowControllerV1.userNameController,
                    enabledBorder: true,
                    fontWeight: FontWeight.w400,
                    height: 3.h,
                    title: 'User Name',
                    titleTextShow: true,
                    readOnly: true,
                  ),
                  verSpace(15.h),
                  PersonalInfoTextField(
                    hintText: StringFile.name,
                    controller: buyNowControllerV1.nameController1,
                    enabledBorder: true,
                    fontWeight: FontWeight.w400,
                    height: 3.h,
                    title: 'Name',
                    titleTextShow: true,
                    readOnly: true,
                  ),
                  verSpace(15.h),
                  PersonalInfoTextField(
                    hintText: StringFile.enterDescription,
                    controller: buyNowControllerV1.enquiryDescriptionController,
                    fontWeight: FontWeight.w400,
                    focusedBorderColor: false,
                    enabledBorder: true,
                    height: 3.h,
                    title: 'Description',
                    titleTextShow: true,
                    maxLines: 3,
                  ),
                  verSpace(50.h),

buyNowControllerV1.isEnquiryLoading.value?
                  const SizedBox(
                    width: 25,
                    height: 25,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                  ) :

                  Obx((){
                    return
                      buyNowControllerV1.isEnquiryLoading.value?
                      const SizedBox(
                        width: 25,
                        height: 25,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      ) :

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: CustomAppButton(
                              text: StringFile.cancel,
                              color: Colors.white,
                              textColor: Colors.black,
                              border: Border.all(color: Colors.black),
                              buttonTapped: () {
                                Get.back();
                              },
                            ),
                          ),
                          horSpace(20.w),
                          Expanded(
                            child: CustomAppButton(
                              text: StringFile.submitNow,
                              color: Colors.black,
                              textColor: Colors.white,
                              border: Border.all(color: Colors.black),
                              buttonTapped: () {

                                if (formKey.currentState?.validate() ?? false) {
                                  buyNowControllerV1.postEnquiryApi(
                                    assetId:  buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].id??"0",
                                    assetName:buyNowControllerV1.assetNameController.text.toString(),
                                    price: buyNowControllerV1.priceController.text.toString(),
                                    userName:  buyNowControllerV1.userNameController.text.toString(),
                                    name: buyNowControllerV1.nameController1.text.toString(),
                                    description: buyNowControllerV1.enquiryDescriptionController.text.toString(),
                                    sku: buyNowControllerV1.skuNumberController.text.toString(),
                                  );
                                }

                                // postEnquiryCall(context, buyNowPageController.getBuyNowListDataModel.value.data?.assetList?[index].id);
                              },
                            ),
                          ),
                        ],
                      );
                  }),

                  verSpace(250.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget showTouchDialogBox(BuildContext context){
    return Dialog(
      backgroundColor: whiteColor,
      alignment: Alignment.center,
      insetPadding: EdgeInsets.symmetric(horizontal: 15.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
        child: SingleChildScrollView(
          child: Form(
            key: formKey2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                verSpace(15.h),
                Row(
                  children: [
                    getCustomText(
                      StringFile.connectWithUs,
                      17.sp,
                      black131313,
                      weight: FontWeight.w600,
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        Get.back();
                      },
                      child: const Icon(Icons.close),
                    ),
                  ],
                ),
                verSpace(25.h),
                PersonalInfoTextField(
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter name';
                    }
                    return null;
                  },
                  height: 3.h,
                  hintText: StringFile.enterYourName,
                  controller: buyNowControllerV1.nameController,
                  focusedBorderColor: false,
                  enabledBorder: true,
                  fontWeight: FontWeight.w400,
                  title: 'Name ',
                  titleTextShow: true,
                ),
                verSpace(15.h),
                PersonalInfoTextField(
                  validator: (value) {
 if (value?.isEmpty ?? true) {
                                                                   return 'Please enter email address.';
                                                                 }
                                                                 return null;

                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter email address.';
                    }

                    // Email regex pattern
                    const pattern =
                        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+";
                    final regex = RegExp(pattern);

                    if (!regex.hasMatch(value.trim())) {
                      return 'Please enter a valid email address.';
                    }

                    return null;
                  },
                  hintText: StringFile.enterYourEmail,
                  controller: buyNowControllerV1.emailController,
                  focusedBorderColor: false,
                  enabledBorder: true,
                  fontWeight: FontWeight.w400,
                  height: 3.h,
                  title: 'Email ',
                  titleTextShow: true,
                ),
                verSpace(15.h),
                PersonalInfoTextField(
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Please enter Description.';
                    }
                    return null;
                  },
                  hintText: StringFile.enterDescription,
                  controller: buyNowControllerV1.descriptionController,
                  focusedBorderColor: false,
                  enabledBorder: true,
                  fontWeight: FontWeight.w400,
                  height: 3.h,
                  title: 'Description ',
                  titleTextShow: true,
                  maxLines: 3,
                ),
                verSpace(30.h),


                Obx((){
                  return
                    buyNowControllerV1.isGetInTouchLoading.value?
                    const SizedBox(
                      width: 25,
                      height: 25,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                    ) :

                    CustomAppButton(
                      text: StringFile.submit,
                      color: black131313,
                      textColor: backgroundColor,
                      buttonTapped: () {
                        if (formKey2.currentState?.validate() ?? false) {
                          buyNowControllerV1.getInTouchApi(
                            name: buyNowControllerV1.nameController.text,
                            email: buyNowControllerV1.emailController.text,
                            description: buyNowControllerV1.descriptionController.text,
                          );
                        }
                      },
                    );
                }),
                verSpace(20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
