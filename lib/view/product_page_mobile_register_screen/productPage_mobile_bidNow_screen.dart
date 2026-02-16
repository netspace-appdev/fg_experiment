// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:shaerylproject/controller/product_controller/product_controller.dart';
// import '../../utils/app_images/app_images.dart';
// import '../../utils/widgets/button.dart';
// import '../../utils/widgets/common_app_bar.dart';
// import '../../utils/widgets/common_footer_side.dart';
// import '../../utils/widgets/custom_widgets.dart';
// import 'package:shaerylproject/utils/theme_data/color_util.dart';
// import 'package:shaerylproject/utils/theme_data/string_file.dart';
//
// import '../auction_mobile_screen/auction_mobile_screen.dart';
//
// class ProductPageMobileBidNow extends StatefulWidget {
//   const ProductPageMobileBidNow({super.key});
//
//   @override
//   State<ProductPageMobileBidNow> createState() =>
//       _ProductPageMobileBidNowState();
// }
//
// class _ProductPageMobileBidNowState extends State<ProductPageMobileBidNow> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   final ProductController productController = Get.find();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: backgroundColor,
//       key: _scaffoldKey,
//       appBar: CommonAppBar1(scaffoldKey: _scaffoldKey),
//       body: SingleChildScrollView(
//         child: Obx(
//           () => Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 16.0.w),
//                 child: Column(
//                   children: [
//                     SizedBox(height: 50.h),
//                     Row(
//                       children: [
//                         const Icon(Icons.arrow_back),
//                         const Spacer(),
//                         getAssetImage(AppImages.vector, 16.w, 20.h),
//                       ],
//                     ),
//                     SizedBox(height: 50.h),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         const Icon(
//                           Icons.arrow_back_ios,
//                           size: 16,
//                         ),
//                         getCustomText(
//                           StringFile.lotNo102,
//                           14.sp,
//                           black131313,
//                         ),
//                         const Icon(
//                           Icons.arrow_forward_ios,
//                           size: 16,
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 15.h),
//                     Container(
//                       height: 361.h,
//                       width: double.infinity,
//                       color: whiteColor,
//                       child: Center(
//                           child: getAssetImage(
//                               AppImages.productImage, 361.w, 361.h)),
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 15.h),
//               SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: Padding(
//                   padding: EdgeInsets.only(left: 16.0.w),
//                   child: Row(
//                     children: List.generate(
//                       4,
//                       (index) => Container(
//                         height: 100.h,
//                         width: 100.w,
//                         margin: const EdgeInsets.only(right: 10),
//                         decoration: BoxDecoration(
//                           color: whiteColor,
//                           image: DecorationImage(
//                             fit: BoxFit.cover,
//                             image: AssetImage(
//                                 productController.watchImageList[index]),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 30.h),
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 16.0.w),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     getIvyPrestoCustomText(
//                       StringFile.girardPerregaux,
//                       30.sp,
//                       black131313,
//                       weight: FontWeight.w500,
//                     ),
//                     SizedBox(height: 30.h),
//                     getCustomText(
//                       StringFile.ref2599LimitedEdition,
//                       16.sp,
//                       black131313,
//                     ),
//                     SizedBox(height: 5.h),
//                     getCustomText(
//                       StringFile.lotNo102,
//                       16.sp,
//                       black131313,
//                     ),
//                     SizedBox(height: 5.h),
//                     getCustomText(
//                       "(c.) 2002",
//                       16.sp,
//                       black131313,
//                     ),
//                     SizedBox(height: 5.h),
//                     getCustomText(
//                       StringFile.noReserve,
//                       16.sp,
//                       black131313,
//                     ),
//                     SizedBox(height: 30.h),
//                     getCustomText(
//                       StringFile.estimatePrice,
//                       15.sp,
//                       taupeGray,
//                     ),
//                     SizedBox(height: 5.h),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         getCustomText(
//                           "\$1000",
//                           20.sp,
//                           black131313,
//                           weight: FontWeight.w500,
//                         ),
//                         Container(
//                           height: 1.h,
//                           width: 163.w,
//                           color: black131313,
//                         ),
//                         getCustomText(
//                           "\$2000",
//                           20.sp,
//                           black131313,
//                           weight: FontWeight.w500,
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 35.h),
//                     Row(
//                       children: [
//                         Column(
//                           children: [
//                             getCustomText(
//                               StringFile.currentHighestBid,
//                               15.sp,
//                               taupeGray,
//                             ),
//                             SizedBox(height: 5.h),
//                             getCustomText(
//                               "\$1750",
//                               20.sp,
//                               black131313,
//                               weight: FontWeight.w500,
//                             ),
//                           ],
//                         ),
//                         SizedBox(width: 70.w),
//                         Column(
//                           children: [
//                             getCustomText(
//                               StringFile.currentMaxBid,
//                               15.sp,
//                               taupeGray,
//                             ),
//                             SizedBox(height: 5.h),
//                             getCustomText(
//                               "\$2000",
//                               20.sp,
//                               black131313,
//                               weight: FontWeight.w500,
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//
//                     SizedBox(height: 35.h),
//                     getCustomText(
//                       StringFile.auctionEndsIn,
//                       15.sp,
//                       taupeGray,
//                     ),
//                     SizedBox(height: 10.h),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: List.generate(
//                           4,
//                           (index) => Column(
//                                 children: [
//                                   getCustomText(
//                                     productController.auctionEndsInList[index]
//                                         ["time"],
//                                     20.sp,
//                                     black131313,
//                                     weight: FontWeight.w500,
//                                   ),
//                                   Container(
//                                     height: 1.h,
//                                     width: 65.w,
//                                     color: black131313,
//                                   ),
//                                   SizedBox(height: 5.h),
//                                   getCustomText(
//                                     productController.auctionEndsInList[index]
//                                         ["time1"],
//                                     15.sp,
//                                     taupeGray,
//                                   ),
//                                 ],
//                               )),
//                     ),
//                     SizedBox(height: 40.h),
//                     // CustomAppButton(
//                     //   text: StringFile.registerNow,
//                     //   color: black131313,
//                     //   textColor: backgroundColor,
//                     //   buttonTapped: () {
//                     //
//                     //   },
//                     // ),
//                     /// todo : ProductPage_Mobile_Pending screen ka  code
//                     // SizedBox(height: 10.h),
//                     // CustomAppButton(
//                     //   text: StringFile.pendingAdminApproval,
//                     //   color:backgroundColor ,
//                     //   textColor: color17B7979,
//                     //   border: Border.all(color: black131313),
//                     //   buttonTapped: () {},
//                     //   child: Padding(
//                     //     padding:  EdgeInsets.only(right: 8.0.w),
//                     //     child: getAssetImage(AppImages.lock, 15.w, 20.h),
//                     //   ),
//                     // ),
//                     /// todo : ProductPage_Mobile_BidNow screen ka button
//                     // SizedBox(height: 10.h),
//                     productController.isStep2Active.value
//                         ? Container(
//                             // height: 176.h,
//                             width: double.infinity,
//                             decoration: BoxDecoration(
//                               border: Border.all(color: black131313),
//                             ),
//                             child: Column(
//                               children: [
//                                 SizedBox(height: 18.h),
//                                 Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     getCustomText(
//                                       StringFile.selectBid,
//                                       16.sp,
//                                       darkGray,
//                                     ),
//                                     SizedBox(width: 10.w),
//                                     Icon(
//                                       Icons.arrow_downward_sharp,
//                                       color: black131313,
//                                       size: 20,
//                                     ),
//                                   ],
//                                 ),
//                                 SizedBox(height: 10.h),
//                                 Divider(color: taupeGray),
//                                 Column(
//                                   children: List.generate(
//                                     productController.selectBidList.length,
//                                     (index) => InkWell(
//                                       onTap: () {
//                                         productController.selectedText.value =
//                                             productController
//                                                 .selectBidList[index];
//                                         productController.isStep2Active.value =
//                                             false;
//                                         setState(() {});
//                                       },
//                                       child: Column(
//                                         children: [
//                                           Padding(
//                                             padding: const EdgeInsets.symmetric(
//                                                 vertical: 5.0),
//                                             child: getCustomText(
//                                               productController
//                                                   .selectBidList[index],
//                                               20.sp,
//                                               black131313,
//                                               weight: FontWeight.w500,
//                                             ),
//                                           ),
//                                           if (index !=
//                                               productController
//                                                       .selectBidList.length -
//                                                   1)
//                                             Divider(
//                                               color: taupeGray,
//                                             ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(height: 8.h),
//                               ],
//                             ),
//                           )
//                         : Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               CustomAppButton(
//                                 text: productController.selectedText.value == ''
//                                     ? StringFile.selectBid
//                                     : productController.selectedText.value,
//                                 color: backgroundColor,
//                                 textColor: black131313,
//                                 border: Border.all(color: black131313),
//                                 buttonTapped: () {
//                                   productController.isStep2Active.value = true;
//                                   setState(() {});
//                                 },
//                                 rightChild: Padding(
//                                   padding: EdgeInsets.only(left: 8.0.w),
//                                   child: Icon(
//                                     Icons.arrow_downward_sharp,
//                                     color: black131313,
//                                     size: 20,
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(height: 15.h),
//                               CustomAppButton(
//                                 text: StringFile.placeBid,
//                                 color:
//                                     productController.selectedText.value == ''
//                                         ? Colors.grey
//                                         : Colors.black,
//                                 textColor: backgroundColor,
//                                 buttonTapped: () {},
//                                 rightChild: Padding(
//                                   padding: EdgeInsets.only(left: 8.0.w),
//                                   child: Icon(
//                                     Icons.check,
//                                     color: backgroundColor,
//                                     size: 20,
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(height: 15.h),
//                               getCustomText(
//                                 StringFile.bidsWillBe,
//                                 14.sp,
//                                 darkGray,
//                               ),
//                               productController.selectedText.value == ''
//                                   ? const SizedBox()
//                                   : Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         SizedBox(height: 60.h),
//                                         getCustomText(
//                                           StringFile.myBids,
//                                           20.sp,
//                                           darkGray,
//                                         ),
//                                         Container(
//                                           height: 1.h,
//                                           width: double.infinity,
//                                           color: taupeGray,
//                                         ),
//                                         SizedBox(height: 20.h),
//                                         Obx(() => Column(
//                                               children: List.generate(
//                                                 3,
//                                                 (index) => Padding(
//                                                   padding: EdgeInsets.only(
//                                                       bottom: 6.0.h),
//                                                   child: InkWell(
//                                                     splashColor:
//                                                         Colors.transparent,
//                                                     onTap: () {
//                                                       productController
//                                                           .selectedIndex
//                                                           .value = index;
//                                                     },
//                                                     child: Row(
//                                                       mainAxisAlignment:
//                                                           MainAxisAlignment
//                                                               .spaceBetween,
//                                                       children: [
//                                                         getCustomText(
//                                                           "${index + 1}",
//                                                           20.sp,
//                                                           productController
//                                                                       .selectedIndex
//                                                                       .value ==
//                                                                   index
//                                                               ? black131313
//                                                               : greyShade400,
//                                                         ),
//                                                         getCustomText(
//                                                             "\$1,650",
//                                                             20.sp,
//                                                             productController
//                                                                         .selectedIndex
//                                                                         .value ==
//                                                                     index
//                                                                 ? black131313
//                                                                 : greyShade400,
//                                                             weight: FontWeight
//                                                                 .w500),
//                                                         getCustomText(
//                                                           'Feb 24, 2024',
//                                                           14.sp,
//                                                           productController
//                                                                       .selectedIndex
//                                                                       .value ==
//                                                                   index
//                                                               ? black131313
//                                                               : greyShade400,
//                                                         ),
//                                                         getCustomText(
//                                                           '13:22 PM',
//                                                           14.sp,
//                                                           productController
//                                                                       .selectedIndex
//                                                                       .value ==
//                                                                   index
//                                                               ? black131313
//                                                               : greyShade400,
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ),
//                                             )),
//                                       ],
//                                     ),
//                             ],
//                           ),
//
//                     SizedBox(height: 50.h),
//                     Column(
//                       children: List.generate(
//                         productController.dataList.length,
//                         (index) => ProductDataOpenClass(index: index),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 70.h),
//               const FooterBarMobile(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
