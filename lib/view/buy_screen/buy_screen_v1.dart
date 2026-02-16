import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import 'package:shaerylproject/utils/v1_helper_tools/CustomSkelton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../controller/buy_controller/buy_now_details_controller_v1.dart';
import '../../controller/buy_controller/buy_scroll_controllerV1.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';

import '../../utils/custom_widget_v1/CustomNoCacheImage.dart';
import '../../utils/custom_widget_v1/CustomSearchBox.dart';
import '../../utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/widgets/common_app_bar.dart' as commonAppBar;

import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../view/buy_screen/modeal_data.dart'  as md;

class BuyScreenV1 extends StatelessWidget {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final ScrollController _scrollController = ScrollController();
  BuyNowControllerV1 buyNowControllerV1 =Get.find();
  final formKey = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();
  BuyScreenV1({super.key});
  //final scrollController2 = ScrollController();
  final BuyScrollControllerV1 buyScrollControllerV1=Get.find();

  @override
  Widget build(BuildContext context) {
    /*WidgetsBinding.instance.addPostFrameCallback((_) {
      for (var item in buyNowControllerV1.buyNowData) {
        precacheImage(AssetImage(item["image"]), context);
      }
    });*/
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
          controller: buyScrollControllerV1.scrollController2,
          child: Column(
            children: [
              verSpace(20.h),
              Container(
                height: 385.h,
                width: double.infinity,
                color: Colors.black54,
                // color: Colors.transparent,
                child: Stack(
                  children: [

                    CarouselSlider.builder(
                      carouselController: buyNowControllerV1.carouselController,
                      options: CarouselOptions(
                        height: 385.h,
                        viewportFraction: 1, // full width
                        enableInfiniteScroll: false,
                        enlargeCenterPage: false,
                        onPageChanged: (index, reason) {
                          buyNowControllerV1.selectedBuyValue.value = index;
                        },
                      ),
                      itemCount: buyNowControllerV1.buyNowData.length,
                      itemBuilder: (context, index, realIndex) {
                        final item = buyNowControllerV1.buyNowData[index];
                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(item["image"]),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              getCustomText(
                                item["text"],
                                20.sp,
                                whiteColor,
                                weight: FontWeight.w600,
                                font: 'IvyPrestoHeadline',
                              ),
                              verSpace(10.h),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                                child: Column(
                                  children: [
                                    getCustomText(
                                      item["text1"],
                                      14.sp,
                                      whiteColor,
                                      textAlign: TextAlign.center,
                                      weight: FontWeight.w300,
                                    ),
                                    if (index == 2)
                                      InkWell(
                                        // onTap: () => openEmail('sales@futuregrail.com'),

                                        child: const Text(
                                          'sales@futuregrail.com',
                                          style: TextStyle(
                                            color: Colors.white,
                                            decoration: TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              index == 0 ? verSpace(15.h) : verSpace(10.h),
                              CustomAppButton(
                                checkVertical: true,
                                height: 45.h,
                                width: 168.w,
                                text: index == 3
                                    ? StringFile.getInTouch
                                    : StringFile.learnMore,
                                textColor: whiteColor,
                                border: Border.all(color: backgroundColor, width: 1),
                                buttonTapped: () {
                                  if (index == 0 || index == 1 || index == 2) {
                                    switch (index) {
                                      case 0:
                                        buyNowControllerV1.scrollToTabPosition(buyNowControllerV1.buyNowGlobalKey);
                                        buyNowControllerV1.selectedBuyNow.value = buyNowControllerV1.buyNowList1[0];
                                        buyNowControllerV1.getBuyNowListData(
                                            buyNowControllerV1.selectedCategoryId,
                                            buyNowControllerV1.sortByString.value,
                                            buyNowControllerV1.orderByString.value,
                                            buyNowControllerV1.selectedBuyNow1.value,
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
                                        buyNowControllerV1.isActive.value = true;
                                        break;

                                      case 1:

                                        break;
                                      case 2:
                                      // buyNowPageController.scrollToTabPosition(buyNowPageController.buyNowGlobalKey);
                                        buyNowControllerV1.scrollToTabPosition(buyNowControllerV1.buyNowGlobalKey);
                                        buyNowControllerV1.selectedBuyNow.value = buyNowControllerV1.buyNowList1[1];
                                        buyNowControllerV1.getBuyNowListData(
                                            buyNowControllerV1.selectedCategoryId,
                                            buyNowControllerV1.sortByString.value,
                                            buyNowControllerV1.orderByString.value,
                                            buyNowControllerV1.selectedBuyNow1.value,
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
                                        buyNowControllerV1.isActive.value = true;
                                        break;
                                      default:
                                        break;
                                    }
                                  }else if (index == 3) {
                                    buyNowControllerV1.nameController.clear();
                                    buyNowControllerV1.emailController.clear();
                                    buyNowControllerV1.descriptionController.clear();
                                    showDialog(
                                      barrierDismissible: false,
                                      context: context,
                                      builder: (context) {
                                        return showTouchDialogBox(context);
                                      },
                                    );
                                  }
                                },
                                color: Colors.transparent,
                              ),
                              if (index == 2)
                                verSpace(30.h)
                              else if (index == 3)
                                verSpace(50.h)
                            ],
                          ),
                        );
                      },
                    ),

                    Obx(
                          () => Positioned(
                        left: 16.w,
                        right: 16.w,
                        bottom: 10.h,
                        child: Container(
                          color: whiteColor,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 11.0.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(
                                buyNowControllerV1.buyNowList.length,
                                    (index) => InkWell(
                                  onTap: () {
                                    buyNowControllerV1.selectedBuyValue.value = index;
                                    buyNowControllerV1.carouselController.animateToPage(index);
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                    ),
                                    child: getCustomText(
                                      buyNowControllerV1.buyNowList[index],
                                      14.sp,
                                      Colors.black,
                                      weight: buyNowControllerV1.selectedBuyValue.value == index
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )

                  ],
                ),
              ),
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
                                  await buyNowControllerV1.getBuyNowListData(
                                      buyNowControllerV1.selectedCategoryId,
                                      buyNowControllerV1.sortByString.value,
                                      buyNowControllerV1.orderByString.value,
                                      buyNowControllerV1.selectedBuyNow1.value,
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
                                onSubmit: () async {
                                  buyNowControllerV1.isActive.value = true;
                                  await buyNowControllerV1.getBuyNowListData(
                                    // selectedCategoryId,
                                      buyNowControllerV1.selectedCategoryId,
                                      buyNowControllerV1.sortByString.value,
                                      buyNowControllerV1.orderByString.value,
                                      buyNowControllerV1.selectedBuyNow1.value,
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
                        horSpace(15.w),
                        InkWell(
                          onTap: () {
                            buyNowControllerV1.isSearching.value = false;
                            buyNowControllerV1.fromWhere.value = "buy";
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
              verSpace(20.h),
              Padding(
                key: buyNowControllerV1.buyNowGlobalKey,
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Obx(
                      () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      buyNowControllerV1.buyNowList1.length,
                          (index) {
                        final String text = buyNowControllerV1.buyNowList1[index];
                        final TextStyle textStyle = TextStyle(
                          fontSize: 18.sp,
                          color: buyNowControllerV1.selectedBuyNow.value == buyNowControllerV1.buyNowList1[index] ? black131313 : taupeGray,
                        );
                        final double textWidth = getTextWidth(text, textStyle);
                        return InkWell(
                          onTap: () {
                            ///pancode for filter clear
                            print("I ma tapped buy");
                            buyNowControllerV1.isSelectedBrands.clear();
                            buyNowControllerV1.isSearchingController.clear();

                            final int tappedIndex = index;

                            buyNowControllerV1.currentTabIndex.value = tappedIndex;
                            buyNowControllerV1.selectedBuyNow.value = buyNowControllerV1.buyNowList1[tappedIndex];
                            buyNowControllerV1.selectedBuyNow1.value = buyNowControllerV1.buyNowList2[tappedIndex];

                            buyNowControllerV1.currentPage.value = 1;
                            buyNowControllerV1.isShowAll.value = false;


                            buyNowControllerV1.getBuyNowListData(
                                buyNowControllerV1.selectedCategoryId,
                                buyNowControllerV1.sortByString.value,
                                buyNowControllerV1.orderByString.value,
                                buyNowControllerV1.selectedBuyNow1.value,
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
                            buyNowControllerV1.isActive.value = true;

                          },
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  getCustomText(
                                    text,
                                    18.sp,
                                    buyNowControllerV1.selectedBuyNow.value == buyNowControllerV1.buyNowList1[index] ? black131313 : taupeGray,
                                  ),
                                ],
                              ),
                              Container(
                                color: buyNowControllerV1.selectedBuyNow.value == buyNowControllerV1.buyNowList1[index] ? Colors.black : Colors.transparent,
                                width: textWidth,
                                height: 2.h,
                              )
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              Container(
                color: colorBlack26,
                width: double.infinity.w,
                height: 1.h,
              ),
              verSpace(20.h),

              Padding(
                  padding: EdgeInsets.only(left: 16.0.w, right: 0.w),
                  child: Obx(
                        () => SingleChildScrollView(

                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: List.generate(
                            buyNowControllerV1.auctionList.length,
                                (index) => InkWell(
                              onTap: () {
                                buyNowControllerV1.selectedValue.value = index;
                                buyNowControllerV1.isActive.value = true;




                                buyNowControllerV1.selectedCategoryId.value = buyNowControllerV1.intList[index];
                                print("intIndex--->${buyNowControllerV1.intList[index]}");
                                print("selectedCategoryId--->${buyNowControllerV1.selectedCategoryId.value}");

                                buyNowControllerV1.currentPage.value = 1;
                                buyNowControllerV1.isShowAll.value = false;
                                buyNowControllerV1.getBuyNowListData(
                                    buyNowControllerV1.selectedCategoryId,
                                    buyNowControllerV1.sortByString.value,
                                    buyNowControllerV1.orderByString.value,
                                    buyNowControllerV1.selectedBuyNow1.value,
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

                              },
                              child: Padding(
                                padding: EdgeInsets.only(right: (index == buyNowControllerV1.auctionList.length - 1) ? 16.0.w : 40.0.w),
                                child: Column(
                                  children: [
                                    getCustomText(
                                      buyNowControllerV1.auctionList[index],
                                      18.sp,
                                      buyNowControllerV1.selectedValue.value == index ? black131313 : taupeGray,
                                    ),
                                    Container(
                                      color: buyNowControllerV1.selectedValue.value == index ? Colors.black : Colors.transparent,
                                      width: index == 0
                                          ? 25.w
                                          : index == 1
                                          ? 180.w
                                          : 130.w,
                                      height: 2.h,
                                    )
                                  ],
                                ),
                              ),
                            )),
                      ),
                    ),
                  )),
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
                    : ( buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?.isEmpty ?? false)//buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?.isEmpty ?? true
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
                        buyNowDetailsControllerV1.fromWhere.value = "buy";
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

                                  child: CustomNoCacheImage(
                                    imageUrl: getImagePath("${buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].mainAssetUrl}"),
                                    height: 150.h, // Adjust height as needed
                                    width: 150.w,
                                    fit: BoxFit.cover,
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

                                  if (/*buyNowControllerV1.token == null || buyNowControllerV1.userId!.isEmpty || */await buyNowControllerV1.isTokenExpired()) {
                                    await preferences.setString('routeName', Pages.routeBuyScreenV1);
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
              /*   Padding(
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
                              buyNowControllerV1.getBuyNowListData(
                                  buyNowControllerV1.selectedCategoryId,
                                  buyNowControllerV1.sortByString.value,
                                  buyNowControllerV1.orderByString.value,
                                  buyNowControllerV1.selectedBuyNow1.value,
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
                              //  buyNowControllerV1.clearCachedImages(); //pancode
                            },
                          ),
                        verSpace(10.h),
                        if (!buyNowControllerV1.isShowAll.value && buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList != null && buyNowControllerV1.getBuyNowListDataModel.value.data!.assetList!.length < (buyNowControllerV1.getBuyNowListDataModel.value.data?.pageMeta?.totalItems ?? 0))
                          buyNowControllerV1.isShowAll.value?
                          const SizedBox(
                            width: 25,
                            height: 25,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                          ) :
                          CustomAppButton(
                            text: StringFile.showAll,
                            color: backgroundColor,
                            textColor: black131313,
                            border: Border.all(color: black131313),
                            buttonTapped: () {
                              buyNowControllerV1.isShowAllLoading.value = true;
                              buyNowControllerV1.getBuyNowListData(
                                  buyNowControllerV1.selectedCategoryId,
                                  buyNowControllerV1.sortByString.value,
                                  buyNowControllerV1.orderByString.value,
                                  buyNowControllerV1.selectedBuyNow1.value,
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
                            buyNowControllerV1.getBuyNowListData(
                                buyNowControllerV1.selectedCategoryId,
                                buyNowControllerV1.sortByString.value,
                                buyNowControllerV1.orderByString.value,
                                buyNowControllerV1.selectedBuyNow1.value,
                                buyNowControllerV1.minPriceController.text,
                                buyNowControllerV1.maxPriceController.text,
                                buyNowControllerV1.formattedStartDate.value,
                                buyNowControllerV1.formattedEndDate.value,
                                buyNowControllerV1.isSearchingController.text,
                                buyNowControllerV1.isSelectedBrands.text,
                                buyNowControllerV1.currentTabIndex.value,
                                true,  // loadMore
                                false  // showAll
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
                            // Reset current page for show all
                            buyNowControllerV1.currentPage.value = 1;
                            buyNowControllerV1.getBuyNowListData(
                                buyNowControllerV1.selectedCategoryId,
                                buyNowControllerV1.sortByString.value,
                                buyNowControllerV1.orderByString.value,
                                buyNowControllerV1.selectedBuyNow1.value,
                                buyNowControllerV1.minPriceController.text,
                                buyNowControllerV1.maxPriceController.text,
                                buyNowControllerV1.formattedStartDate.value,
                                buyNowControllerV1.formattedEndDate.value,
                                buyNowControllerV1.isSearchingController.text,
                                buyNowControllerV1.isSelectedBrands.text,
                                buyNowControllerV1.currentTabIndex.value,
                                false, // loadMore
                                true   // showAll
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



        floatingActionButton:  Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3), // 👈 white border
          ),
          child: FloatingActionButton(
            onPressed: () async {
              if (buyScrollControllerV1.isAtTop.value) {
                await buyScrollControllerV1.scrollController2.animateTo(
                  buyScrollControllerV1.scrollController2.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
                buyScrollControllerV1.isAtTop.value = false;
              } else {
                await  buyScrollControllerV1.scrollController2.animateTo(
                  0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
                buyScrollControllerV1.isAtTop.value = true;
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
                buyScrollControllerV1.isAtTop.value
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
                color: Colors.white,
                size: 28, // Slightly larger icon
              )),
            ),
          ),
        ),


      ),
    );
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

                  /*buyNowControllerV1.isEnquiryLoading.value?
                  const SizedBox(
                    width: 25,
                    height: 25,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                  ) :*/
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
                    /* if (value?.isEmpty ?? true) {
                                                                   return 'Please enter email address.';
                                                                 }
                                                                 return null;*/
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
