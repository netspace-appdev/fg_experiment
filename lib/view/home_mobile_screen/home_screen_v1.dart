import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/utils/app_fonts/app_fonts.dart';
import 'package:shaerylproject/utils/v1_helper_tools/CustomSkelton.dart';
import 'package:shaerylproject/utils/widgets/common_app_bar.dart' as commonAppBar;
import 'package:shimmer/shimmer.dart';
import '../../../routes/navigation_routes.dart';
import '../../../utils/app_images/app_images.dart';
import '../../../utils/theme_data/color_util.dart';
import '../../../utils/theme_data/string_file.dart';
import '../../../utils/widgets/common_footer_side.dart';
import '../../../utils/widgets/custom_widgets.dart';
import '../../api_service/api_call.dart';
import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../controller/buy_controller/buy_now_details_controller_v1.dart';
import '../../controller/home_controller/home_controller.dart';
import '../../controller/home_controller/home_page_controller_v1.dart';
import '../../utils/custom_widget_v1/CustomImageWidget.dart';
import '../../utils/custom_widget_v1/CustomNoCacheImage.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../auction_mobile_screen/auction_mobile_screen.dart';
import '../product_page_mobile_register_screen/product_page_mobile_register_screen_v1.dart';
import '../product_page_mobile_register_screen/product_page_register_form_screen.dart';
import 'brad_view_collection_screen.dart';
import 'brand_vew_collection_v1.dart';

class HomeScreenv1 extends StatelessWidget {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  final HomePageControllerV1 homePageControllerV1 = Get.put(HomePageControllerV1());

  HomeScreenv1({super.key});

  @override
  Widget build(BuildContext context) {

    return SafeArea(
      child: Scaffold(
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
          child:
          Column(
            children: [
              Container(
                //key: homePageController.homePageKey,
                height: 820.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppImages.homePageBanner),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    // Semi-transparent overlay
                    Container(
                      height: 820.h,
                      width: double.infinity,
                      color: Colors.black.withValues(alpha: 0.5),// Adjust the opacity as needed
                    ),
                    Padding(
                      padding: EdgeInsets.only(right: 16.w, left: 16, top: 40.h, bottom: 15.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Spacer(),
                          getCustomText(
                            StringFile.weAreAnOnline1,
                            28.sp,
                            whiteColor,
                            font: AppFonts.ivyPrestoHeadline,
                            weight: FontWeight.w600,
                            letterSpacing: 2.3,
                          ),
                          Row(
                            children: [
                              getCustomText(
                                StringFile.houseFor,
                                28.sp,
                                whiteColor,
                                font: AppFonts.ivyPrestoHeadline,
                                weight: FontWeight.w600,
                                letterSpacing: 2.3,
                              ),
                              Column(
                                children: [
                                  Text(
                                    StringFile.treasured,
                                    style: TextStyle(
                                      fontSize: 28.sp,
                                      color: backgroundColor,
                                      fontStyle: FontStyle.italic,
                                      fontFamily: AppFonts.ivyPrestoHeadline,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 2.3,
                                    ),
                                  ),
                                  Container(
                                    height: 1.5.h,
                                    width: 105.w,
                                    color: whiteColor,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                StringFile.timepieces,
                                style: TextStyle(
                                  fontSize: 28.sp,
                                  color: backgroundColor,
                                  fontStyle: FontStyle.italic,
                                  fontFamily: AppFonts.ivyPrestoHeadline,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 2.3,
                                ),
                              ),
                              Container(
                                height: 1.5.h,
                                width: 120.w,
                                color: whiteColor,
                              ),
                            ],
                          ),
                          verSpace(30.h),
                          getCustomText(
                            StringFile.withAPremium,
                            18.sp,
                            backgroundColor,
                            font:  AppFonts.neueHaasDisplayRoman,
                            weight: FontWeight.w100,
                          ),
                          verSpace(30.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: CustomAppButton(
                                  text: StringFile.browseOurPrivateSales,
                                  color: backgroundColor,
                                  textColor: black131313,
                                  fontFamily:  AppFonts.neueHaasDisplayRoman,
                                  buttonTapped: () {


                                    Get.to(Get.toNamed(Pages.routeBuyPage), arguments: {'initialIndex': 2});

                                  },
                                ),
                              ),
                              horSpace(10.h),
                              Expanded(
                                child: CustomAppButton(
                                  text: StringFile.browseOur,
                                  color: black131313,
                                  textColor: backgroundColor,
                                  fontFamily:  AppFonts.neueHaasDisplayRoman,
                                  buttonTapped: () {

                                    Get.to(Get.toNamed(Pages.routeAuction), arguments: {'scrollTo': 'upcomming'});
                                  },
                                ),
                              ),
                            ],
                          ),
                          verSpace(10.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              verSpace(15.h),
              Obx((){

                if (homePageControllerV1.mobileAuctions.isEmpty ) { // || homePageControllerV1.currentIndex.value==0
                  return const SizedBox(
                    height: 220,
                    child: Center(child: Text("No Auctions Image Available")),
                  );
                }

                final idx = homePageControllerV1.currentIndex.value;
                final total = homePageControllerV1.mobileAuctions.length;
                print("idxe===>${idx}");
                print("total===>${total}");
                if (total == 0 || idx >= total) return const SizedBox();

                return Container(
                  color: backgroundColor,
                  child: Column(
                    children: [
                      CarouselSlider.builder(
                        carouselController: homePageControllerV1.carouselController,
                        itemCount:homePageControllerV1.mobileAuctions.length,
                        itemBuilder: (context, index, realIndex) {
                          final auction = homePageControllerV1.mobileAuctions[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              auction.imageUrl.isNotEmpty
                                  ? Container(
                                color: Colors.white,
                                margin: EdgeInsets.symmetric(horizontal: 8.w),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: MediaQuery.of(context).size.width,
                                  ),
                                  child: Row(
                                    children: [
                                      Flexible(
                                        flex: 1,
                                        child: Container(
                                          margin: EdgeInsets.only(right: 4.w),

                                          child: CustomImageWidget(
                                            imageUrl: auction.imageUrl,
                                            height: 400.h,
                                            width:  double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      Flexible(
                                        flex: 1,
                                        child: Container(
                                          margin: EdgeInsets.only(left: 4.w),

                                           child:  CustomImageWidget(
                                              imageUrl: auction.imageUrl1 ?? "",
                                              height: 400.h,
                                              width:  double.infinity,
                                              fit: BoxFit.cover,
                                            )

                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                                  : Container(
                                height: 400.h,
                                color: Colors.grey,
                                child: const Center(child: Icon(Icons.image_not_supported)),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  auction.heading ?? "No Heading",
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  auction.text ?? "",
                                  style: const TextStyle(fontSize: 15),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(height: 40.h),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                                child: CustomAppButton(
                                  text: auction.buttonText ?? "",
                                  color: black131313,
                                  textColor: backgroundColor,
                                 /* buttonTapped: () => controller.handleButtonTapCarousel(
                                    auction.auctionRegistrationUrl ?? "",
                                  ),*/
                                  buttonTapped: (){},
                                ),
                              ),
                            ],
                          );
                        },
                        options: CarouselOptions(
                          height: 600.h,
                          autoPlay: homePageControllerV1.mobileAuctions.length==1?false: true,
                          autoPlayInterval: const Duration(seconds: 3),
                          viewportFraction: 1.0,
                          onPageChanged: (index, reason) {
                            homePageControllerV1.currentIndex.value = index;

                          }
                        ),
                      ),
                      // verSpace(20.h),
                      homePageControllerV1.mobileAuctions.length==1?
                          Container():
                      Padding(
                        padding: EdgeInsets.only(left: 16.w, right: 16.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                homePageControllerV1.carouselController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Icon(
                                Icons.arrow_back,
                                color: black131313,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                // color: Colors.black45,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child:
                              homePageControllerV1.currentIndex.value==0?Container():
                              Text(
                                 //"${homePageControllerV1.currentIndex + 1} / ${homePageControllerV1.mobileAuctions.length}",
                                "${idx + 1} / $total",

                                style: const TextStyle(
                                    color: Colors.black, fontSize: 16),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                homePageControllerV1.carouselController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Icon(
                                Icons.arrow_forward_outlined,
                                color: black131313,
                              ),
                            ),
                          ],
                        ),
                      ),
                      verSpace(20.h),
                    ],
                  ),
                );
              }),

              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: black131313,
                ),
                child: Padding(
                  padding: EdgeInsets.only(left: 16.0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verSpace(100.h),
                      Padding(
                        padding: EdgeInsets.only(right: 16.0.w),
                        child: getIvyPrestoCustomText(
                          StringFile.featured,
                          28.sp,
                          backgroundColor,
                          weight: FontWeight.w600,
                          letterSpacing: 2.5,
                        ),
                      ),
                      verSpace(5.h),
                      Padding(
                        padding: EdgeInsets.only(right: 16.0.w),
                        child: getCustomText(StringFile.withMore, 15.sp, backgroundColor, weight: FontWeight.w300),
                      ),
                      verSpace(40.h),

                      Obx(
                            () {
                          final auctionList = homePageControllerV1.featuredDataHomePageModel.value.data?.auctions;
                          final canShowMore =homePageControllerV1.hasMoreAuction || homePageControllerV1.hasMoreHighlight;
                          return homePageControllerV1.isActiveFeatured.value
                              ? Center(
                            child: SizedBox(
                              width: double.infinity,
                              height: 300.h,
                              child: const Center(child: CircularProgressIndicator()),
                            ),
                          )
                              :
                          Column(
                            children: [
                              Column(
                                children: List.generate(
                                  homePageControllerV1.combinedList.length,
                                      (index) {
                                    final item = homePageControllerV1.combinedList[index];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: 16.w,
                                      ),
                                      child: InkWell(
                                        onTap: ()  {

                                          print("item.source===>${item.source}");


                                          if(item.source=="highlight"){
                                            ///old code
                                           // buyNowPageController.selectedImageUrl.value="";
                                          /*  Get.to(BuyNowDetailScreen(
                                              key: UniqueKey(),
                                              id: item.id,
                                              category: [],
                                              sortBy: "",
                                              orderBy: "",
                                              minPrice: "",
                                              maxPrice: "",
                                              from: "",
                                              to: "",
                                              brand:"" ,
                                              buyType:item.rawData.buyType,
                                            ));*/
                                            ///new code

                                            BuyNowDetailsControllerV1  buyNowDetailsControllerV1 =Get.find();
                                            BuyNowControllerV1 buyNowControllerV1 =Get.find();
                                            buyNowDetailsControllerV1.getBuyNowDetailApi(id: item.id ?? '');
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
                                            buyNowDetailsControllerV1.fromWhere.value = "buy";
                                            buyNowDetailsControllerV1.fromWhereHome.value = true;
                                            Get.toNamed(Pages.routeBuyNowDetailsScreenV1, arguments: {
                                              "index":index,
                                              "id": item.id??"",
                                            });
                                          }else{

                                            Get.to(ProductPageMobileRegisterScreenV1(
                                             /* id: item.id,
                                              assetId: '${item.assetId}',
                                              endTime: item.endTime,
                                              auctionId: item.auctionId,
                                              currentLotNumber: item.currentLotNumber,
                                              status : item.status,
                                              cardIndex: index,*/
                                            ),
                                            );
                                          }
                                        },
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              // height: 300.h,
                                              width: double.infinity.w,
                                              color: backgroundColor,
                                              child: Center(

                                                child: CustomImageWidget(
                                                  imageUrl: "$imageUri/${item.thumbnailUrl}",
                                                  height: 300.h,
                                                  width: double.infinity.w,
                                                  fit: BoxFit.cover,
                                                  borderRadius: 0,
                                                ),
                                              ),
                                            ),
                                            verSpace(10.h),
                                            //Highlights
                                            getCustomText(
                                              "${item.name}",
                                              18.sp,
                                              backgroundColor,
                                            ),
                                            Padding(
                                              padding: EdgeInsets.only(right: 16.0.w),
                                              child: getCustomText("${item.refNo}", 15.sp, taupeGray, weight: FontWeight.w300, maxLines: 2, overflow: TextOverflow.ellipsis),
                                            ),
                                            verSpace(60.h),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              homePageControllerV1.mobileAuctions.isEmpty?
                              const SizedBox(
                              height: 100,
                              child: Center(child: Text("No data Available", style: TextStyle(color: Colors.white),)),
                              ):


                              canShowMore?

                              homePageControllerV1.isLoadingNew.value?
                              const SizedBox(
                                width: 25,
                                height: 25,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              ) :
                              homePageControllerV1.combinedList.length== homePageControllerV1.pageSize?
                                  Container():

                              Padding(
                                padding: EdgeInsets.only(right: 15.0.w),
                                child: CustomAppButton(
                                  text: StringFile.showMore,
                                  color: backgroundColor,
                                  textColor: black131313,
                                  buttonTapped: () {
                                    homePageControllerV1.loadMoreCombined();
                                  },
                                ),
                              )
                                  : const SizedBox()
                            ],
                          );
                        },
                      ),

                      verSpace(50.h),
                    ],
                  ),
                ),
              ),

             // verSpace(10.h),


              Obx(() {


                return homePageControllerV1.isLoadingBrand.value
                    ? Center(
                  child: SizedBox(
                    width: double.infinity,
                    height: 300.h,
                    child: Center(
                      child: CustomSkeleton.shimmerBox(
                        width: double.infinity,
                        height: 300.h,
                      ),
                    ),
                  ),
                )
                    : (homePageControllerV1.brandPublicModel.value.data?.brands == null ||
                    homePageControllerV1.brandPublicModel.value.data!.brands!.isEmpty)
                    ? const SizedBox()
                    : Container(
                  height: 721.h,
                  width: double.infinity,
                  color: Colors.transparent,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: homePageControllerV1.pageController1,
                        itemCount:
                        homePageControllerV1.brandPublicModel.value.data?.brands?.length ?? 0,
                        onPageChanged: homePageControllerV1.onPageChanged,
                        itemBuilder: (context, index) {
                          final brand =
                          homePageControllerV1.brandPublicModel.value.data?.brands?[index];
                          return Column(
                            children: [
                              SizedBox(
                                height: 721.h,
                                width: double.infinity,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Image.network(
                                        '${brand?.imageUrl}',
                                        fit: BoxFit.cover,
                                        loadingBuilder: (context, child,
                                            loadingProgress) {
                                          if (loadingProgress == null) {
                                            return Stack(
                                              children: [
                                                Positioned.fill(child: child),
                                                Center(
                                                  child: Column(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                    children: [
                                                      getIvyPrestoCustomText(
                                                        brand?.brandName ?? '',
                                                        35.sp,
                                                        whiteColor,
                                                        weight: FontWeight.w500,
                                                        textAlign:
                                                        TextAlign.center,
                                                      ),
                                                      verSpace(10.h),
                                                      InkWell(
                                                        onTap: () {
                                                         /* Get.to(() =>
                                                              BradViewCollectionScreen(
                                                                brandName: brand
                                                                    ?.brandName,
                                                              ));*/
                                                        },
                                                        child: getCustomText(
                                                          StringFile
                                                              .viewCollection,
                                                          23.sp,
                                                          whiteColor,
                                                          textAlign:
                                                          TextAlign.center,
                                                          decorationThickness: 1.2,
                                                          decorationColor:
                                                          whiteColor,
                                                          textDecoration:
                                                          TextDecoration
                                                              .underline,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            );
                                          } else {
                                            return Shimmer.fromColors(
                                              baseColor: Colors.grey[300]!,
                                              highlightColor: Colors.grey[100]!,
                                              child: Container(
                                                height: 721.h,
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[300],
                                                  shape: BoxShape.rectangle,
                                                  borderRadius: BorderRadius.circular(0.0),
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return  Center(
                                            child: Container(
                                              height: 721.h,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.rectangle,
                                                borderRadius: BorderRadius.circular(0.0),
                                                color: Colors.white,
                                              ),
                                              // child: Icon(Icons.ima, size: width * 0.5, color: Colors.grey),
                                              child: Image.asset(AppImages.noImg, height: 721.h,),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            top: 670.h, left: 16.w, right: 16.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (homePageControllerV1.pageController1.page! > 0) {
                                  homePageControllerV1.pageController1.previousPage(
                                    duration:
                                    const Duration(milliseconds: 300),
                                    curve: Curves.easeIn,
                                  );
                                }
                              },
                              child: Icon(
                                Icons.arrow_back,
                                color: whiteColor,
                              ),
                            ),
                            Obx(() {
                              final current = homePageControllerV1.currentPage.value;
                              final total = homePageControllerV1.brandPublicModel.value.data
                                  ?.brands?.length ??
                                  0;

                              return Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                      "${(current + 1).toString().padLeft(2, '0')} /",
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        color: whiteColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    TextSpan(
                                      text: " ${total.toString().padLeft(2, '0')}",
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        color: greyShade500,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.left,
                              );
                            }),
                            GestureDetector(
                              onTap: () {
                                final total = homePageControllerV1.brandPublicModel.value.data
                                    ?.brands?.length ??
                                    0;
                                if (homePageControllerV1.pageController1.page! < total - 1) {
                                  homePageControllerV1.pageController1.nextPage(
                                    duration:
                                    const Duration(milliseconds: 300),
                                    curve: Curves.easeIn,
                                  );
                                }
                              },
                              child: Icon(
                                Icons.arrow_forward_outlined,
                                color: whiteColor,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              }),

              Container(
                width: double.infinity,
                color: backgroundColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                            weight: FontWeight.w300,
                          ),
                          verSpace(20.h),
                          getIvyPrestoCustomText(
                            StringFile.participate,
                            33.sp,
                            black131313,
                            weight: FontWeight.w600,
                          ),
                          verSpace(20.h),
                          getCustomText(
                            StringFile.fromTheComforts,
                            15.sp,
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
                                  getIvyPrestoCustomText(
                                    "${homePageControllerV1.asABuyerList[index]["num"]}",
                                    40.sp,
                                    black131313,
                                  ),
                                  horSpace(20.w),
                                  Expanded(
                                    child: getCustomText("${homePageControllerV1.asABuyerList[index]["text"]}", 20.sp, black131313, maxLines: 2, weight: FontWeight.w800, font: 'NeueHaasDisplayRoman'),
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
                                        fontSize: 15.sp,
                                        color: black131313,
                                      ),
                                    ),
                                    index == 0
                                        ? LinkTextSpan(
                                      url: StringFile.registrationPdf,
                                      text: 'step by step.',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        // Example font size, adjust as needed
                                        color: darkGray,
                                        fontWeight: FontWeight.w400,
                                        decoration: TextDecoration.underline,
                                        decorationColor: Colors.black,
                                        decorationThickness: 1.5,
                                      ),
                                    )
                                        : TextSpan(
                                      text: "${homePageControllerV1.asABuyerList[index]["text3"]}",
                                      style: TextStyle(
                                        fontFamily: 'YourFontFamily',
                                        fontSize: 15.sp,
                                        color: black131313,
                                        decoration: TextDecoration.underline,
                                        decorationThickness: 1.2,
                                        decorationColor: black131313,
                                      ),
                                      /*recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          Get.to(
                                            const AuctionMobileScreen(),
                                            arguments: {'scrollTo': 'upcomming'},
                                          );
                                        },*/
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.left,
                              ),
                              verSpace(25.h),
                              InkWell(
                                onTap: () async {
                                  if (index == 0) {
                                    Get.toNamed(Pages.routeBuyPage);
                                  } else if (index == 1) {
                                    Get.toNamed(Pages.routeMuseumMobilePage);
                                  } else if (index == 2) {
                                    Get.toNamed(Pages.routeFaqPage, arguments: 3);
                                  }
                                },
                                child: getCustomText("${homePageControllerV1.asABuyerList[index]["text2"]}", 13.sp, black131313, decorationThickness: 1.2, decorationColor: black131313, textDecoration: TextDecoration.underline),
                              ),
                              verSpace(40.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Divider(color: taupeGray),
                    verSpace(30.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: getCustomText(
                        StringFile.weOffer,
                        15.sp,
                        black131313,
                      ),
                    ),
                    verSpace(40.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: CustomAppButton(
                        text: "Find Out More",
                        color: black131313,
                        textColor: backgroundColor,
                        buttonTapped: () {
                         // Get.toNamed(Pages.routeAuction);
                        },
                      ),
                    ),
                    verSpace(80.h),
                  ],
                ),
              ),

              Container(
                height: 245.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  // color: Colors.red,
                  image: DecorationImage(
                    image: AssetImage(AppImages.homeMobileImage),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              Container(
                width: double.infinity,
                color: black131313,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          verSpace(60.h),
                          getCustomText(
                            StringFile.aSaSELLER,
                            14.sp,
                            backgroundColor,
                            weight: FontWeight.w300,
                          ),
                          verSpace(20.h),
                          getIvyPrestoCustomText(StringFile.receiveAFair, 28.sp, backgroundColor),
                          verSpace(20.h),
                          getCustomText(StringFile.sellingPreOwned, 14.sp, backgroundColor, weight: FontWeight.w300),
                          verSpace(15.h),
                        ],
                      ),
                    ),
                    Divider(color: Colors.grey.shade900),
                    verSpace(20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(
                          homePageControllerV1.aSaSELLERList.length,
                              (index) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  getIvyPrestoCustomText("${homePageControllerV1.aSaSELLERList[index]["num"]}", 45.sp, backgroundColor),
                                  horSpace(20.w),
                                  Expanded(
                                    child: getCustomText(
                                      "${homePageControllerV1.aSaSELLERList[index]["text"]}",
                                      20.sp,
                                      backgroundColor,
                                      weight: FontWeight.w800,
                                      font: 'NeueHaasDisplayRoman',
                                    ),
                                  ),
                                ],
                              ),
                              verSpace(20.h),
                              getCustomText(
                                "${homePageControllerV1.aSaSELLERList[index]["text1"]}",
                                13.sp,
                                backgroundColor,
                              ),
                              verSpace(25.h),
                              InkWell(
                                onTap: () {
                                  Get.toNamed(index == 0
                                      ? Pages.routeSellPage
                                      : index == 1
                                      ? Pages.routeServices
                                      : Pages.routeFaqPage);
                                },
                                child: getCustomText("${homePageControllerV1.aSaSELLERList[index]["text2"]}", 13.sp, backgroundColor, decorationThickness: 1.2, decorationColor: backgroundColor, textDecoration: TextDecoration.underline),
                              ),
                              verSpace(40.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Divider(color: Colors.grey.shade900),
                    verSpace(30.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: getCustomText(
                        StringFile.weOfferOneOf,
                        15.sp,
                        backgroundColor,
                      ),
                    ),
                    verSpace(40.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: CustomAppButton(
                        text: "Find Out More",
                        color: backgroundColor,
                        textColor: black131313,
                        buttonTapped: () {
                        //  Get.toNamed(Pages.routeSellPage);
                        },
                      ),
                    ),
                    verSpace(100.h),
                  ],
                ),
              ),

              Container(
                width: double.infinity,
                color: backgroundColor,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verSpace(60.h),
                      getCustomText(
                        StringFile.ourServiceSupport,
                        15.sp,
                        taupeGray,
                      ),
                      verSpace(20.h),
                      getIvyPrestoCustomText(StringFile.smoothAndSeamless, 28.sp, black131313, weight: FontWeight.w500),
                      verSpace(20.h),
                      getCustomText(
                        StringFile.asCollectors,
                        15.sp,
                        black131313,
                      ),
                      verSpace(30.h),
                      Column(
                        children: List.generate(
                            homePageControllerV1.ourServiceSupportList.length,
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
                                      "${homePageControllerV1.ourServiceSupportList[index]["image"]}",
                                      height: 240.h,
                                      width: 240.w,
                                    ),
                                  ),
                                ),
                                verSpace(30.h),
                                getCustomText(homePageControllerV1.ourServiceSupportList[index]["text"], 20.sp, black131313, weight: FontWeight.w600),
                                verSpace(5.h),
                                getCustomText(
                                  homePageControllerV1.ourServiceSupportList[index]["text1"],
                                  14.sp,
                                  black131313,
                                ),
                                verSpace(10.h),
                                getCustomText(
                                  homePageControllerV1.ourServiceSupportList[index]["text2"],
                                  14.sp,
                                  black131313,
                                ),
                                verSpace(20.h),
                              ],
                            )),
                      ),
                      verSpace(50.h),
                    ],
                  ),
                ),
              ),

              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppImages.watch6),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  children: [
                    verSpace(60.h),
                    Text.rich(
                      textAlign: TextAlign.center,
                      TextSpan(
                        children: [
                          TextSpan(
                            text: StringFile.weWantTo,
                            style: TextStyle(
                              fontFamily: 'YourFontFamily',
                              // Replace with your font family
                              fontSize: 25.sp,
                              // Example font size, adjust as needed
                              color: whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: StringFile.democratise,
                            style: TextStyle(
                              fontFamily: 'YourFontFamily',
                              // Replace with your font family
                              fontSize: 25.sp,
                              // Example font size, adjust as needed
                              color: whiteColor,
                              fontWeight: FontWeight.w500,
                              decoration: TextDecoration.underline,
                              decorationColor: greyShade500,
                              decorationThickness: 1.5,
                            ),
                          ),
                          TextSpan(
                            text: StringFile.watchCollecting,
                            style: TextStyle(
                              fontFamily: 'YourFontFamily',
                              // Replace with your font family
                              fontSize: 25.sp,
                              // Example font size, adjust as needed
                              color: whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: StringFile.accessible,
                            style: TextStyle(
                              fontFamily: 'YourFontFamily',
                              // Replace with your font family
                              fontSize: 25.sp,
                              // Example font size, adjust as needed
                              color: whiteColor,
                              fontWeight: FontWeight.w500,
                              decoration: TextDecoration.underline,
                              decorationColor: greyShade500,
                              decorationThickness: 1.5,
                            ),
                          ),
                          TextSpan(
                            text: StringFile.toAll,
                            style: TextStyle(
                              fontFamily: 'YourFontFamily',
                              // Replace with your font family
                              fontSize: 25.sp,
                              // Example font size, adjust as needed
                              color: whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    verSpace(10.h),
                    getCustomText(StringFile.notSolely, 15.sp, backgroundColor, weight: FontWeight.w300),
                    verSpace(320.h),
                    Text.rich(
                      textAlign: TextAlign.center,
                      TextSpan(
                        children: [
                          TextSpan(
                            text: StringFile.because,
                            style: TextStyle(
                              fontFamily: 'YourFontFamily',
                              // Replace with your font family
                              fontSize: 25.sp,
                              // Example font size, adjust as needed
                              color: whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: StringFile.knowledge,
                            style: TextStyle(
                              fontFamily: 'YourFontFamily',
                              // Replace with your font family
                              fontSize: 25.sp,
                              // Example font size, adjust as needed
                              color: whiteColor,
                              fontWeight: FontWeight.w500,
                              decoration: TextDecoration.underline,
                              decorationColor: greyShade500,
                              decorationThickness: 1.5,
                            ),
                          ),
                          TextSpan(
                            text: StringFile.isPower,
                            style: TextStyle(
                              fontFamily: 'YourFontFamily',
                              // Replace with your font family
                              fontSize: 25.sp,
                              // Example font size, adjust as needed
                              color: whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      // Adjust text alignment as needed
                    ),
                    verSpace(340.h),
                    getCustomText(StringFile.findOutMore, 15.sp, backgroundColor, weight: FontWeight.w300),
                    verSpace(20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: CustomAppButton(
                        text: StringFile.aboutUs,
                        color: backgroundColor,
                        textColor: black131313,
                        buttonTapped: () {
                         // Get.toNamed(Pages.routeAboutUsPage);
                        },
                      ),
                    ),
                    verSpace(80.h),
                  ],
                ),
              ),

              Container(
                width: double.infinity,
                color: backgroundColor,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(
                          homePageControllerV1.joinData.length,
                              (index) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              verSpace(20.h),
                              Container(
                                height: 400.h,
                                width: double.infinity.w,
                                decoration: BoxDecoration(image: DecorationImage(image: AssetImage("${homePageControllerV1.joinData[index]["image"]}"), fit: BoxFit.cover)),
                              ),
                              verSpace(15.h),
                              getCustomText(
                                "${homePageControllerV1.joinData[index]["text"]}",
                                15.sp,
                                black131313,
                              ),
                              verSpace(10.h),
                              getIvyPrestoCustomText(
                                "${homePageControllerV1.joinData[index]["text1"]}",
                                25.sp,
                                black131313,
                                weight: FontWeight.w500,
                              ),
                              verSpace(10.h),
                              getCustomText(
                                "${homePageControllerV1.joinData[index]["text2"]}",
                                15.sp,
                                black131313,
                              ),
                              verSpace(20.h),
                            ],
                          ),
                        ),
                      ),
                      verSpace(90.h),
                      Center(
                        child: getIvyPrestoCustomText(
                          StringFile.joinOurCommunity,
                          25.sp,
                          black131313,
                          weight: FontWeight.w500,
                        ),
                      ),
                      verSpace(60.h),
                      getIvyPrestoCustomText(
                        StringFile.futureGrailAccount,
                        24.sp,
                        black131313,
                        weight: FontWeight.w500,
                      ),
                      verSpace(20.h),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(
                          homePageControllerV1.futureGrailAccountList.length,
                              (index) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              verSpace(3.h),
                              getCustomText(
                                homePageControllerV1.futureGrailAccountList[index],
                                15.sp,
                                black131313,
                                weight: FontWeight.w400,
                              ),
                              verSpace(3.h),
                              if (index != homePageControllerV1.futureGrailAccountList.length - 1)
                                Divider(
                                  color: taupeGray,
                                ),
                            ],
                          ),
                        ),
                      ),
                      verSpace(30.h),
                      CustomAppButton(
                        text: StringFile.signUp,
                        color: black131313,
                        textColor: backgroundColor,
                        buttonTapped: ()=>homePageControllerV1.signUpMethod(),
                      ),
                      verSpace(80.h),
                      getIvyPrestoCustomText(
                        StringFile.futureGrailNewsletter,
                        24.sp,
                        black131313,
                        weight: FontWeight.w500,
                      ),
                      verSpace(20.h),
                      Column(
                        key: auctionController.getNotifiedGlobalKey,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(
                          homePageControllerV1.futureGrailNewsletterList.length,
                              (index) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              verSpace(3.h),
                              getCustomText(
                                homePageControllerV1.futureGrailNewsletterList[index],
                                15.sp,
                                black131313,
                                weight: FontWeight.w400,
                              ),
                              verSpace(3.h),
                              if (index != homePageControllerV1.futureGrailNewsletterList.length - 1)
                                Divider(
                                  color: taupeGray,
                                ),
                            ],
                          ),
                        ),
                      ),
                      verSpace(10.h),
                      Obx(
                            () => homePageControllerV1.isTextFieldVisible.value
                            ? Form(
                          key: homePageControllerV1.formKey,
                          child: PersonalInfoTextField(
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Please enter email address.';
                              }
                              return null;
                            },
                            hintText: StringFile.enterYourEmail,
                            controller: homePageControllerV1.subscribeController,
                            focusedBorderColor: false,
                            enabledBorder: true,
                            fontWeight: FontWeight.w400,
                            title: '',
                          ),
                        )
                            : Container(),
                      ),
                      verSpace(30.h),
                      CustomAppButton(
                        text: StringFile.subscribe,
                        color: backgroundColor,
                        textColor: black131313,
                        border: Border.all(color: black131313, width: 1),
                        buttonTapped: () {
                          print("subscribe---->");
                          if (homePageControllerV1.formKey.currentState?.validate() ?? false) {
                            homePageControllerV1.subscribeApi(email: homePageControllerV1.subscribeController.text.trim().toString());
                          }
                        },
                      ),
                      verSpace(80.h),
                    ],
                  ),
                ),
              ),

              const FooterBarMobile(),
            ],
          ),
        ),

      ),
    );
  }


}