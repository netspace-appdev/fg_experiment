import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/controller/buy_controller/buy_now_details_controller_v1.dart';
import 'package:shaerylproject/model/buy_now_list_data_model/buy_now_list_data_model.dart';
import 'package:shaerylproject/utils/common_function/CommonFunction.dart';
import 'package:shaerylproject/utils/widgets/common_app_bar.dart' as commonAppBar;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../api_service/api_call.dart';

import '../../../controller/auction_controller/auction_asset_detail_controller.dart';

import '../../../routes/navigation_routes.dart';
import '../../../utils/app_images/app_images.dart';
import '../../../utils/theme_data/color_util.dart';
import '../../../utils/theme_data/string_file.dart';
import '../../../utils/v1_helper_tools/Auction_asset_shimmer.dart';
import '../../../utils/v1_helper_tools/CustomSkelton.dart';
import '../../../utils/v1_helper_tools/v1_helper_tools.dart';
import '../../../utils/widgets/common_footer_side.dart';
import '../../../utils/widgets/custom_widgets.dart';
import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../utils/custom_widget_v1/CustomImageWidget.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../view/buy_screen/modeal_data.dart'  as md;
import '../login_screen/login_screen.dart';
import 'BuyNowDataOpenClassV1.dart';

class BuyNowDetailsScreenV1 extends StatelessWidget {

  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<String> imageUrls = [
    "https://www.carlington.in/cdn/shop/products/1-ct2007-carlington-women-original-imagzvhjyhejfyhc.jpg?v=1685958073&width=800",
    "https://www.carlington.in/cdn/shop/products/4-ct2007-carlington-women-original-imagzvhjxzpbsmuk.jpg?v=1685958073&width=800",
    "https://www.carlington.in/cdn/shop/products/5-ct2007-carlington-women-original-imagzvhjfcdmdaxv.jpg?v=1685958073&width=800",
    "https://www.carlington.in/cdn/shop/products/6-ct2007-carlington-women-original-imagzvhjmb3yjv7r.jpg?v=1685958073&width=800",
  ];

  BuyNowDetailsControllerV1 buyNowDetailsControllerV1 =Get.find();
  BuyNowControllerV1 buyNowControllerV1 =Get.find();
  final formKey = GlobalKey<FormState>();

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
        body: Obx((){
          return SingleChildScrollView(
            child:
            buyNowDetailsControllerV1.isLoading.value
                ? CustomSkeleton.AuctionAssetShimmer(context):
            Column(
              children: [
                verSpace(50.h),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: ()  {
                            //Get.offNamed(Pages.routeBuyScreenV1);
                           /* Get.back();*/

                            if(buyNowDetailsControllerV1.fromWhereHome.value){
                              buyNowDetailsControllerV1.fromWhereHome.value=false;
                              Get.back();
                            }else{

                              if(buyNowDetailsControllerV1.fromWhere.value=="buy"){
                                Get.until((route) => Get.currentRoute == Pages.routeBuyScreenV1);
                              }else{
                                Get.until((route) => Get.currentRoute == Pages.routeMuseumScreenV1);
                              }

                            }
                          },
                          child: Container(
                            padding: EdgeInsets.all(8.0),
                            decoration: BoxDecoration(

                                borderRadius: BorderRadius.circular(4.0),
                                border: Border.all(color: colorBlack54, width: 0.5)
                            ),
                            child:  Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.arrow_back_ios, color: darkBlack, size : 16),
                                const SizedBox(width: 5),
                                Text('Back', style: TextStyle(fontSize: 16, color: darkBlack)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      verSpace(5.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: ()  {
                              ///for asset list

                              final prevId = buyNowDetailsControllerV1.getPreviousId();
                              if (prevId != null) {
                                print("Previous ID: $prevId");
                                // 🔹 call API here with prevId
                              }
                            },
                            child: SizedBox(
                              height: 50.h,
                              width: 50.w,
                              child: const Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.arrow_back_ios,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          getCustomText(
                            "${StringFile.lotNo} ${buyNowDetailsControllerV1.buyNowDetailModel.value.data?.lotNumber ??''}",
                            14.sp,
                            black131313,
                          ),
                          InkWell(
                            onTap: ()  {
                              print("asdf-->");

                              final nextId = buyNowDetailsControllerV1.getNextId();
                              if (nextId != null) {
                                print("Next ID: $nextId");
                                // 🔹 call API here with nextId
                              }
                            },
                            child: Container(
                              height: 50.h,
                              width: 50.w,
                              child: const Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],

                      ),
                      verSpace(5.h),
                      imageSection(context),
                      verSpace(120.h),
                      infoSection(context)

                    ],
                  ),
                ),
                verSpace(70.h),
                const FooterBarMobile(),
              ],
            ),
          );
        }),

      ),
    );
  }

  Widget imageSection(BuildContext context){
    var data=buyNowDetailsControllerV1.buyNowDetailModel.value.data;
    print("mainAssetUrl===>${buyNowDetailsControllerV1.buyNowDetailModel.value.data?.mainAssetUrl.toString()}");



    return Column(
      children: [
        Stack(
          children: [
            CustomImageWidget(
                imageUrl: HelperTools.getFormattedImageUrl(buyNowDetailsControllerV1.selectedImageUrl.value),
                // imageUrl: "",
                height: 300,
                width: MediaQuery.of(context).size.width
            ),
            Positioned(
              left: 8.w,
              bottom: 8.h,
              child: InkWell(
                onTap: () {
                  Get.toNamed(Pages.routeZoomImageScreenBuyV1);
                },
                child: Container(
                  height: 25.h,
                  width: 25.h,
                  color: black131313,
                  child: Center(
                    child: Image.asset(
                      AppImages.zoomOut,
                      height: 18.h,
                      width: 18.w,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        verSpace(15.h),
        Stack(
          children: [
            SizedBox(
              height: 100.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                controller:  buyNowDetailsControllerV1.horizontalScrollController,
                itemCount: data?.assetMediaFileData?.length,
                itemBuilder: (context, index) {
                  final currentUrl = HelperTools.getFormattedImageUrl(data?.assetMediaFileData?[index].filePath ?? "");
                  final isSelected = currentUrl == buyNowDetailsControllerV1.selectedImageUrl.value;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: InkWell(
                      onTap: (){
                        buyNowDetailsControllerV1.updateSelectedImage(data?.assetMediaFileData?[index].filePath??"");
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          border: isSelected ? Border.all(color: Colors.black54, width: 3) : Border.all(color: Colors.transparent, width: 3),
                          borderRadius: BorderRadius.circular(12),
                        ),

                        child: CustomImageWidget(
                          imageUrl: HelperTools.getFormattedImageUrl(data?.assetMediaFileData?[index].filePath??""),
                          height: 100.h,
                          width: 100.w,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Left arrow
            if((data?.assetMediaFileData?.length ?? 0) >3)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: InkWell(
                  onTap: () {
                    //for image scrolling
                    buyNowDetailsControllerV1.horizontalScrollController.animateTo(
                      buyNowDetailsControllerV1.horizontalScrollController.offset - 120,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.ease,
                    );
                  },
                  child: Container(
                    width: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54.withOpacity(0.7),Colors.black87.withOpacity(0.0)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
                  ),
                ),
              ),

            // Right arrow
            if((data?.assetMediaFileData?.length ?? 0) >3)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: InkWell(
                  onTap: () {
                    buyNowDetailsControllerV1.horizontalScrollController.animateTo(
                      buyNowDetailsControllerV1.horizontalScrollController.offset + 120,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.ease,
                    );
                  },
                  child: Container(
                    width: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54.withOpacity(0.7),Colors.black87.withOpacity(0.0)],
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                      ),
                    ),
                    child: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
                  ),
                ),
              ),
          ],
        )
      ],
    );

  }

  Widget infoSection(BuildContext context){
    var data=buyNowDetailsControllerV1.buyNowDetailModel.value.data;

  //  md.ModelData status = buyNowDetailsControllerV1.getStatusFromDataSync(buyNowDetailsControllerV1.buyNowDetailModel.value.data!.enquiryDetail!);
    var ind=(Get.arguments as Map?)?["index"] ?? 0;
    md.ModelData status = buyNowControllerV1.getStatusFromDataSync(buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[ind].enquiryDetail ?? []);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 8,
              child: getIvyPrestoCustomText(
                buyNowDetailsControllerV1.capitalizeWords(data?.name ?? ''),
                35.sp,
                black131313,
                weight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            /*Obx(() {
              final asset = buyNowDetailsControllerV1.buyNowDetailModel.value.data;

              if (asset == null) return const SizedBox();

              return InkWell(
                onTap: () {
                  // Call API when tapped
                  buyNowDetailsControllerV1.toggleFavoriteDetail(asset.id.toString());
                },
                child: Icon(
                  asset.isFavorite == true ? Icons.bookmark : Icons.bookmark_border,
                  size: 25,
                  color: asset.isFavorite == true ?  black131313 : Colors.black,
                ),
              );
            }),*/

            Obx(() {

              final asset = buyNowControllerV1.getBuyNowListDataModel.value.data?.assetList?[ind];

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
        verSpace(60.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  getCustomText(
                    data?.refNo ?? '',
                    16.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                    "(c)${data?.year ?? ''}",
                    16.sp,
                    black131313,
                  ),
                  verSpace(5.h),
                  getCustomText(
                   data?.fourthLine ?? '',
                    16.sp,
                    black131313,
                  ),
                ],
              ),
            ),
            const Spacer(),
            buyNowDetailsControllerV1.fromWhere.value == "museum"?
            Container():
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                (data?.buyType == 'sold')
                    ? const SizedBox()
                    : Row(
                  children: [
                    getCustomText(
                      StringFile.price,
                      16.sp,
                      taupeGray,
                    ),
                    horSpace(5.w),
                    InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            Future.delayed(const Duration(seconds: 2), () {
                              Navigator.of(context).pop();
                            });
                            return Dialog(
                              insetPadding: EdgeInsets.symmetric(horizontal: 100.w),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 10.h),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(5),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                      offset: Offset(2, 2),
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'All Prices are in USD',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                      child: Icon(
                        Icons.info_outline,
                        color: black131313,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                (data?.buyType == 'sold') ? const SizedBox() : verSpace(5.h),
                (data?.buyType == 'sold')
                    ? const SizedBox()
                    : getCustomText(
                  buyNowDetailsControllerV1.formatBidAmount('${data?.primarySalePrice}'),
                  20.sp,
                  black131313,
                  font: 'NeueHaasDisplayRoman',
                  weight: FontWeight.w600,
                ),
                (data?.buyType == 'sold') ? const SizedBox() : verSpace(8.h),
                (data?.buyType == 'sold')
                    ? Row(
                  children: [
                    getCustomText(
                      "Status :",
                      14.sp,
                      black131313,
                    ),
                    horSpace(3.h),
                    getCustomText('Sold', 14.sp, black131313, weight: FontWeight.w600)
                  ],
                )
                    : status == null
                    ? const SizedBox()
                    : Row(
                  children: [
                    getCustomText(
                      "Status :",
                      14.sp,
                      black131313,
                    ),
                    horSpace(3.h),
                    getCustomText((status.value == "fromSelf") ? "Available" : status.value, 14.sp, black131313, weight: FontWeight.w600)
                  ],
                ),
              ],
            )
          ],
        ),
        verSpace(100.h),
        buyNowDetailsControllerV1.fromWhere.value == "museum"?
            Container():
        (data?.buyType == 'sold')
            ? CustomAppButton(
          text: StringFile.enquiry,
          textColor: whiteColor,
          color: customColor,
          buttonTapped: () async {},
        )

        : CustomAppButton(
          width: double.infinity,
          height: 40.h,
          checkVertical: true,
          text: StringFile.enquire,
          textColor: whiteColor,
          border: Border.all(color: backgroundColor, width: 1),
          buttonTapped: () async {

            print("data?.buyType===>${data?.buyType}");
            print("buyNowControllerV1.token===>${buyNowControllerV1.token}");
            print("buyNowControllerV1.token===>${buyNowControllerV1.token}");
            print("buyNowControllerV1.userId!.isEmpty===>${buyNowControllerV1.userId!.isEmpty}");
            print("await buyNowControllerV1.isTokenExpired()===>${await buyNowControllerV1.isTokenExpired()}");
            print("status != null===>${status != null}");
            print("status.onTap===>${status.onTap}");
            if (data?.buyType == 'sold') {
              return;
            }
            SharedPreferences preferences = await SharedPreferences.getInstance();

            if (/*buyNowControllerV1.token == null || buyNowControllerV1.userId!.isEmpty || */await buyNowControllerV1.isTokenExpired()) {
              await preferences.setString('routeName', Pages.routeBuyNowDetailsScreenV1);
               Get.toNamed(Pages.routeLoginPage);//LoginScreen



              return;
            }
            if (status != null && !status.onTap) {
              return;
            } else {
              buyNowControllerV1.assetNameController.text = data?.name ?? '';
              buyNowControllerV1.priceController.text = data?.primarySalePrice ?? '0';
              buyNowControllerV1.enquiryDescriptionController.text =data?.description ?? '';
              buyNowControllerV1.skuNumberController.text = data?.sku ?? '';
              buyNowControllerV1.userNameController.text = "${preferences.getString("userName")}";
              buyNowControllerV1.nameController1.text = "${preferences.getString("firstName")}";
              showDialog(
                barrierDismissible: false,
                context: context,
                builder: (context) {
                  return showDialogBox(context, buyNowDetailsControllerV1.buyNowDetailModel.value.data);
                },
              );

              ///new code pancode





            }
          },
          color: (data?.buyType == 'sold')
              ? customColor
              : (status != null && !status.onTap)
              ? customColor
              : customColor1,
        ),
        verSpace(50.h),
        Column(
          children: List.generate(
            buyNowDetailsControllerV1.dataList.length,
                (index) => BuyNowDataOpenClassV1(index: index,
              description: "${buyNowDetailsControllerV1.buyNowDetailModel.value.data?.description}",
            ),
          ),
        ),
      ],
    );

  }
  Widget showDialogBox(BuildContext context, dynamic data){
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
                                    assetId:  data?.id??"0",
                                    assetName:buyNowControllerV1.assetNameController.text.toString(),
                                    price: buyNowControllerV1.priceController.text.toString(),
                                    userName:  buyNowControllerV1.userNameController.text.toString(),
                                    name: buyNowControllerV1.nameController1.text.toString(),
                                    description: buyNowControllerV1.enquiryDescriptionController.text.toString(),
                                    sku: buyNowControllerV1.skuNumberController.text.toString(),
                                    isBuyDetails: true,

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
}