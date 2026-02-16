/*
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/controller/view_collection_controller/view_collection_controller.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/utils/widgets/button.dart';
import 'package:shaerylproject/utils/widgets/common_footer_side.dart';
import 'package:shaerylproject/utils/widgets/common_textField_class.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../controller/buy_controller/buy_now_details_controller_v1.dart';
import '../../controller/home_controller/home_controller.dart';
import '../../model/view_collection_model/view_collection_model.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/custom_widgets.dart';


class BradViewCollectionScreen extends StatefulWidget {
  final String? brandName;

  const BradViewCollectionScreen({super.key, this.brandName});

  @override
  State<BradViewCollectionScreen> createState() => _BradViewCollectionScreenState();
}

final ViewCollectionController viewCollectionController = Get.put(ViewCollectionController());

class _BradViewCollectionScreenState extends State<BradViewCollectionScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final HomePageController homePageController = Get.find();
  final ScrollController _scrollController = ScrollController();

  BuyNowDetailsControllerV1  buyNowDetailsControllerV1 =Get.find();
  BuyNowControllerV1  buyNowControllerV1 =Get.find();

  final formKey = GlobalKey<FormState>();
  String formatBidAmount(String bidAmount) {
    double amount = double.tryParse(bidAmount) ?? 0.0;

    NumberFormat formatter = NumberFormat('#,###');

    return '\$${formatter.format(amount)}';
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewCollectionController.brandCountData(widget.brandName);
      viewCollectionController.viewCollectionData(widget.brandName, homePageController.selectedType.value);
      viewCollectionController.isActive.value = true;
      viewCollectionController.isLoading.value = true;
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
    });
    super.initState();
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

  Future<bool> isTokenExpired() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? tokenIssueTimeString = preferences.getString("tokenIssueTime");

    if (tokenIssueTimeString != null) {
      DateTime tokenIssueTime = DateTime.parse(tokenIssueTimeString);
      return DateTime.now().difference(tokenIssueTime).inHours >= 24;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    printMyLog("brandName==>${widget.brandName}");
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
            verSpace(20.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: InkWell(
                onTap: () {
                  Get.back();
                },
                child: const Icon(Icons.arrow_back),
              ),
            ),
            verSpace(20.h),
            Center(
              child: getCustomText(
                "${widget.brandName}",
                30.sp,
                black131313,
              ),
            ),
            verSpace(30.h),
            Padding(
                padding: EdgeInsets.only(left: 16.0.w, right: 0.w),
                child: Obx(
                  () => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: List.generate(
                        homePageController.bradCountList.length,
                        (index) {
                          String getCountText(int index) {
                            final data = viewCollectionController.brandCountModel.value.data;

                            if (index == 0) {
                              if (data?.allAssetCount != null && data!.allAssetCount!.length > index) {
                                return data.allAssetCount![index].count.toString();
                              }
                            } else if (index == 1) {
                              if (data?.auctionCount != null && (data?.auctionCount?.length ?? 0) > 0) {
                                return data!.auctionCount![0].count.toString();
                              }
                            } else if (index == 2) {
                              if (data?.privateSellCount != null && (data?.auctionCount?.length ?? 0) > 0) {
                                return data!.privateSellCount![0].count.toString();
                              }
                            } else if (index == 3) {
                              if (data?.buyNowCount != null && (data?.auctionCount?.length ?? 0) > 0) {
                                return data!.buyNowCount![0].count.toString();
                              }
                            }
                            return '0';
                          }

                          final String text = homePageController.bradCountList[index];
                          final TextStyle textStyle = TextStyle(
                            fontSize: 18.sp,
                            color: homePageController.selectedText.value == homePageController.bradCountList[index] ? black131313 : taupeGray,
                          );

                          List<String> texts = [
                            homePageController.bradCountList[index],
                            "(${getCountText(index)})",
                          ];
                          double textWidth = getTextListWidth(texts, textStyle);

                          return InkWell(
                            onTap: () {
                              homePageController.selectedText.value = homePageController.bradCountList[index];

                              viewCollectionController.isActive.value = true;

                              homePageController.selectedType.value = homePageController.typeList[index];
                              printMyLog('typeList=====>${homePageController.selectedType.value}');
                              viewCollectionController.viewCollectionData(widget.brandName, homePageController.selectedType.value);
                            },
                            child: Padding(
                              padding: EdgeInsets.only(right: (index == homePageController.bradCountList.length - 1) ? 16.0.w : 35.w),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      getCustomText(
                                        text,
                                        18.sp,
                                        homePageController.selectedText.value == homePageController.bradCountList[index] ? black131313 : taupeGray,
                                      ),
                                      horSpace(5.w),
                                      getCustomText(
                                        "(${getCountText(index)})",
                                        12.sp,
                                        homePageController.selectedText.value == homePageController.bradCountList[index] ? black131313 : taupeGray,
                                      ),
                                    ],
                                  ),
                                  Container(
                                    color: homePageController.selectedText.value == homePageController.bradCountList[index] ? Colors.black : Colors.transparent,
                                    width: textWidth,
                                    height: 2.h,
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                )),
            Container(
              color: colorBlack26,
              width: double.infinity.w,
              height: 1.h,
            ),
            verSpace(30.h),
            Container(
              padding: EdgeInsets.only(left: 16.w),
              height: 532.h,
              child: Obx(
                () {debugPrint("SiyaRam RisActive====>${viewCollectionController.isActive.value}");
                  return viewCollectionController.isActive.value
                      ? const Center(child: CircularProgressIndicator())
                      : (viewCollectionController.viewCollectionModel.value.data?.assetList?.isEmpty ?? true)
                          ? SizedBox(
                              height: 250.h,
                              child: Center(
                                child: getCustomText(
                                  StringFile.noDataAvailable,
                                  18.sp,
                                  black131313,
                                ),
                              ),
                            )
                          : Obx(
                              () {
                                return ListView.builder(
                                  itemCount: viewCollectionController.viewCollectionModel.value.data?.assetList?.length ?? 0,
                                  // scrollDirection: Axis.horizontal,
                                  scrollDirection: Axis.vertical,
                                  itemBuilder: (context, index) {
                                    var auction = viewCollectionController.viewCollectionModel.value.data?.assetList?[index];
                                    String apiDate = '${auction?.endTime}';
                                    String formattedDate = '';
                                    if (auction?.type == "buy") {
                                      apiDate = '';
                                    } else if (apiDate != null && apiDate.isNotEmpty) {
                                      DateTime parsedDate = DateTime.parse(apiDate);
                                      DateFormat newFormat = DateFormat('dd/MM/yyyy');
                                      formattedDate = newFormat.format(parsedDate);
                                    }
                                    (auction?.type == "buy") ? "$imageUri/${viewCollectionController.viewCollectionModel.value.data?.assetList?[index].thumbnailUrl}" : "$imageUri/${viewCollectionController.viewCollectionModel.value.data?.assetList?[index].assetEdition?.assetsData?.thumbnailUrl}";
                                    var thumbnailUrl = (auction?.type == "buy") ? "$imageUri/${viewCollectionController.viewCollectionModel.value.data?.assetList?[index].thumbnailUrl}" : "$imageUri/${viewCollectionController.viewCollectionModel.value.data?.assetList?[index].assetEdition?.assetsData?.thumbnailUrl}";
                                    var imageUrl = getImagePath(thumbnailUrl);
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        InkWell(
                                          onTap: () {

                                            if(auction?.type == "buy"){
                                              buyNowDetailsControllerV1.fromWhere.value = "buy";
                                              Get.toNamed(Pages.routeBuyNowDetailsScreenV1, arguments: {
                                                "index":index,
                                                "id": buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[index].id,
                                              });
                                            }else{
                                              Get.to(
                                                    () => ProductPageMobileRegister(
                                                  id: viewCollectionController.viewCollectionModel.value.data?.assetList?[index].id,
                                                  assetId: '${viewCollectionController.viewCollectionModel.value.data?.assetList?[index].assetEdition?.assetsData?.id}',
                                                  endTime: "${viewCollectionController.viewCollectionModel.value.data?.assetList?[index].endTime}",
                                                  auctionId: viewCollectionController.viewCollectionModel.value.data?.assetList?[index].auctionId,
                                                  currentLotNumber: viewCollectionController.viewCollectionModel.value.data?.assetList?[index].lotNumber ?? '',
                                                ),
                                              );
                                            }



                                          },
                                          child: Expanded(
                                            child: Container(
                                              // height: 532.h,
                                              width: 340.w,
                                              margin: EdgeInsets.only(right: 15.w),
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(2),
                                                color: whiteColor,
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(horizontal: 15.0.w, vertical: 00.h),
                                                child: (auction?.type == "buy")
                                                    ? FutureBuilder(
                                                        future: getStatusFromData(auction?.enquiryDetail ?? []),
                                                        builder: (context, snapshot) {
                                                          ModelData? status = snapshot.data;
                                                          var thumbnailUrl = "${auction?.mainAssetUrl}";
                                                          var imageUrl = getImagePath(thumbnailUrl);
                                                          return Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              verSpace(15.h),
                                                              Row(
                                                                children: [
                                                                  Expanded(
                                                                    flex: 7,
                                                                    child: getCustomText(
                                                                      '${StringFile.lotNo} ${auction?.lotNumber ?? ''}',
                                                                      13.sp,
                                                                      black131313,
                                                                      weight: FontWeight.w300,
                                                                    ),
                                                                  ),
                                                                  const Spacer(),
                                                                  BradViewCollectionFavorite(
                                                                    assetId: (auction?.type == "buy") ? '${auction?.id}' : '${auction?.assetEdition?.assetsData?.id}',
                                                                    index: index,
                                                                    brandName: "${widget.brandName}",
                                                                    type: homePageController.selectedType.value,
                                                                  )
                                                                ],
                                                              ),
                                                              verSpace(30.h),
                                                              Center(
                                                                child: Image.network(
                                                                  width: double.infinity,
                                                                  fit: BoxFit.contain,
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
                                                                  loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                                                    if (loadingProgress == null) {
                                                                      return child;
                                                                    } else {
                                                                      return SizedBox(
                                                                        height: 295.h,
                                                                        width: 295.w,
                                                                        child: const Center(
                                                                          child: CircularProgressIndicator(
                                                                          ),
                                                                        ),
                                                                      );
                                                                    }
                                                                  },
                                                                ),
                                                              ),
                                                              verSpace(30.h),
                                                              Row(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Expanded(
                                                                    flex: 3,
                                                                    child: Column(
                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        getCustomText(
                                                                          // (auction?.name ?? '').split(' ').take(2).join(' '),
                                                                          (auction?.name ?? ''),
                                                                          20.sp,
                                                                          black131313,
                                                                          weight: FontWeight.w500,
                                                                          overflow: TextOverflow.ellipsis,
                                                                        ),
                                                                        verSpace(5.h),
                                                                        getCustomText(
                                                                          "${StringFile.c2010} ${auction?.year}",
                                                                          textAlign: TextAlign.start,
                                                                          14.sp,
                                                                          black131313,
                                                                        ),
                                                                        verSpace(5.h),
                                                                        // IntrinsicWidth(
                                                                        //   child: getCustomText(
                                                                        //     "${auction?.refNo}",
                                                                        //     14.sp,
                                                                        //     black131313,
                                                                        //     overflow: TextOverflow.ellipsis,
                                                                        //     maxLines: 2,
                                                                        //     textAlign: TextAlign.start,
                                                                        //   ),
                                                                        // ),
                                                                        getCustomText(
                                                                          "${auction?.refNo}",
                                                                          14.sp,
                                                                          black131313,
                                                                          textAlign: TextAlign.start, // Keep the text aligned to the start
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  const Spacer(),
                                                                  Column(
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                      (auction?.buyType == 'sold') ? const SizedBox() : getCustomText(viewCollectionController.formatBidAmount('${auction?.primarySalePrice}'), 16.sp, black131313, weight: FontWeight.w500),
                                                                      verSpace(6.h),
                                                                      CustomAppButton(
                                                                        width: 100.w,
                                                                        height: 40.h,
                                                                        checkVertical: true,
                                                                        text: StringFile.enquire,
                                                                        textColor: whiteColor,
                                                                        border: Border.all(color: backgroundColor, width: 1),
                                                                        buttonTapped: () async {
                                                                          if (auction?.buyType == 'sold') {
                                                                            return;
                                                                          }
                                            
                                                                          SharedPreferences preferences = await SharedPreferences.getInstance();
                                                                          String? token = preferences.getString("token");
                                                                          String userID = preferences.getString("UserID") ?? '';
                                            
                                                                          if (token == null || userID.isEmpty || await isTokenExpired()) {
                                                                            Get.toNamed(Pages.routeLoginPage);
                                                                            return;
                                                                          }
                                            
                                                                          if (status != null && !status.onTap) {
                                                                            return;
                                                                          } else {
                                                                            viewCollectionController.assetNameController.text = auction?.name ?? '';
                                                                            viewCollectionController.priceController.text = auction?.primarySalePrice ?? '0';
                                                                            viewCollectionController.enquiryDescriptionController.text = auction?.description ?? '';
                                                                            viewCollectionController.skuNumberController.text = auction?.sku ?? '';
                                                                            viewCollectionController.userNameController.text = "${preferences.getString("userName")}";
                                                                            viewCollectionController.nameController1.text = "${preferences.getString("firstName")}";
                                            
                                                                            showDialog(
                                                                              barrierDismissible: false,
                                                                              context: context,
                                                                              builder: (context) {
                                                                                return Dialog(
                                                                                  backgroundColor: Colors.white,
                                                                                  alignment: Alignment.center,
                                                                                  insetPadding: EdgeInsets.symmetric(horizontal: 15.w),
                                                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                                                  child: Container(
                                                                                    width: double.infinity,
                                                                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                                                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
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
                                                                                              controller: viewCollectionController.assetNameController,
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
                                                                                              controller: viewCollectionController.priceController,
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
                                                                                              controller: viewCollectionController.skuNumberController,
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
                                                                                              controller: viewCollectionController.userNameController,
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
                                                                                              controller: viewCollectionController.nameController1,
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
                                                                                              controller: viewCollectionController.enquiryDescriptionController,
                                                                                              fontWeight: FontWeight.w400,
                                                                                              focusedBorderColor: false,
                                                                                              enabledBorder: true,
                                                                                              height: 3.h,
                                                                                              title: 'Description',
                                                                                              titleTextShow: true,
                                                                                              maxLines: 3,
                                                                                            ),
                                                                                            verSpace(50.h),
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
                                                                                                      printMyLog("assetId=====1>${auction?.id}");
                                                                                                      viewCollectionController.postEnquiryCall(context, auction?.id, widget.brandName, homePageController.selectedType.value);
                                                                                                      viewCollectionController.isActive.value = true;
                                                                                                    },
                                                                                                  ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                            verSpace(50.h),
                                                                                          ],
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                );
                                                                              },
                                                                            );
                                                                          }
                                                                        },
                                                                        color: (auction?.buyType == 'sold')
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
                                                                                (auction?.buyType == 'sold') ? getCustomText(StringFile.sold, 14.sp, black131313, weight: FontWeight.w600) : getCustomText((status.value == "fromSelf") ? "Available" : status.value, 14.sp, black131313, weight: FontWeight.w600)
                                                                              ],
                                                                            ),
                                                                    ],
                                                                  ),
                                                                ],
                                                              ),
                                                              verSpace(15.h),
                                                            ],
                                                          );
                                                        },
                                                      )
                                                    : Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          verSpace(15.h),
                                                          Row(
                                                            children: [
                                                              getCustomText(
                                                                "${StringFile.lotNo} ${auction?.lotNumber ?? ''}",
                                                                13.sp,
                                                                black131313,
                                                                weight: FontWeight.w300,
                                                              ),
                                                              const Spacer(),
                                                              BradViewCollectionFavorite(
                                                                assetId: (auction?.type == "buy") ? '${auction?.id}' : '${auction?.assetEdition?.assetsData?.id}',
                                                                index: index,
                                                                brandName: "${widget.brandName}",
                                                                type: homePageController.selectedType.value,
                                                              )
                                                            ],
                                                          ),
                                                          verSpace(30.h),
                                                          Center(
                                                            child: Image.network(
                                                              height: 295.h,
                                                              width: 295.w,
                                                              imageUrl,
                                                              errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                                                                return SizedBox(
                                                                  height: 290.h,
                                                                  width: 290.w,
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
                                                          Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              getCustomText((viewCollectionController.viewCollectionModel.value.data?.assetList?[index].assetEdition?.assetsData?.name ?? '').replaceAll(RegExp(r'\s+'), ' ').trim(), 24.sp, black131313, weight: FontWeight.w500),
                                                              verSpace(5.h),
                                                              Row(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Expanded(
                                                                    child: Column(
                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        getCustomText(
                                                                          "${StringFile.c2010} ${viewCollectionController.viewCollectionModel.value.data?.assetList?[index].assetEdition?.assetsData?.year ?? ''}",
                                                                          14.sp,
                                                                          black131313,
                                                                        ),
                                                                        verSpace(5.h),
                                                                        getCustomText(
                                                                          "${StringFile.ref2650Santos} ${viewCollectionController.viewCollectionModel.value.data?.assetList?[index].assetEdition?.assetsData?.refNo ?? ''}",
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
                                                                            formatBidAmount(viewCollectionController.viewCollectionModel.value.data?.assetList?[index].minPrice ?? '0'),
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
                                                                            formatBidAmount(viewCollectionController.viewCollectionModel.value.data?.assetList?[index].maxPrice ?? '0'),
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
                                                                            formatBidAmount(viewCollectionController.viewCollectionModel.value.data?.assetList?[index].bidAmount ?? '0'),
                                                                            14.sp,
                                                                            black131313,
                                                                            weight: FontWeight.w500,
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      getCustomText(
                                                                        // (auction?.type == "buy") ? "" : "${StringFile.ending} : $formattedDate",
                                                                         (auction?.type == "buy") ? "" : "${"Closing"} : $formattedDate",
                                                                        14.sp,
                                                                        black131313,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ],
                                                              )
                                                            ],
                                                          )
                                                        ],
                                                      ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        verSpace(10.h)
                                      ],
                                    );
                                  },
                                );
                              },
                            );
                },
              ),
            ),
            verSpace(60.h),
            const FooterBarMobile(),
          ],
        ),
      ),
    );
  }

  Future<ModelData?> getStatusFromData(List<EnquiryDetail> list) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userId = preferences.getString("UserID") ?? '';
    printMyLog('userID======>$userId');
    List<EnquiryDetail> userList = list.where((enquiry) => enquiry.userId!.toString() == userId).toList();
    String? value;
    bool onTap = true;
    printMyLog('11=====>${userList.length}=====$userId');
    if (userList.isNotEmpty) {
      value = "Enquiry";
      onTap = false;
    }

    List<EnquiryDetail> enquiries = list.where((enquiry) => enquiry.status!.toLowerCase() == "on hold").toList();

    if (enquiries.isNotEmpty) {
      value = "On Hold";
    }

    if (value != null && value.isEmpty) {
      enquiries = list.where((enquiry) => enquiry.status!.toLowerCase() == "sold").toList();

      if (enquiries.isNotEmpty) {
        value = "sold";
        printMyLog('userID=1======>$userId===${enquiries.first.userId.toString()}');
      }
    }

    if (value != null && value.isEmpty) {
      enquiries = list.where((enquiry) => enquiry.userId.toString() == userId).toList();
      printMyLog('=====>$enquiries=====$userId');
      if (enquiries.isNotEmpty) {
        value = "enquiry";
      }
    }

    if (value == null) {
      value = 'Available';
    }
    ModelData modelData = ModelData(value: value, onTap: onTap);

    return modelData;
  }
}

class ModelData {
  String value = '';
  bool onTap = false;

  ModelData({required this.value, required this.onTap});
}

class BradViewCollectionFavorite extends StatefulWidget {
  final String assetId;
  final int index;
  final String brandName;
  final String type;

  const BradViewCollectionFavorite({super.key, required this.assetId, required this.index, required this.brandName, required this.type});

  @override
  State<BradViewCollectionFavorite> createState() => _BradViewCollectionFavoriteState();
}

class _BradViewCollectionFavoriteState extends State<BradViewCollectionFavorite> {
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
    return Obx(() {
      var auction = viewCollectionController.viewCollectionModel.value.data?.assetList?[widget.index];
      auction?.type == "buy";
      return InkWell(
        onTap: () async {
          SharedPreferences preferences = await SharedPreferences.getInstance();
          String? token = preferences.getString("token");
          String userID = preferences.getString("UserID") ?? '';
          if (token == null || userID.isEmpty) {
            Get.toNamed(Pages.routeLoginPage);
          } else {
            await viewCollectionController.favoriteApi(widget.assetId, context, widget.brandName, widget.type);
            printMyLog('assetId======>${widget.assetId}');
          }
        },
        child: auction?.type == "buy"
            ? (viewCollectionController.viewCollectionModel.value.data?.assetList?[widget.index].isFavorite) == true
                ? const Icon(Icons.bookmark)
                : Icon(
                    Icons.bookmark_border,
                    color: black131313,
                  )
            : (viewCollectionController.viewCollectionModel.value.data?.assetList?[widget.index].assetEdition?.assetsData?.isFavorite) == true
                ? const Icon(Icons.bookmark)
                : Icon(
                    Icons.bookmark_border,
                    color: black131313,
                  ),
      );
    });
  }
}
*/
