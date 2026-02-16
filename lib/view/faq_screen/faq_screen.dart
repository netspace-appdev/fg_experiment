import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'dart:ui' as ui;
import 'package:get/get.dart' as getX;
import 'package:shaerylproject/controller/faq_controller/faq_controller.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'auction_and_bidding_detail_class_screen.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  double getTextWidth(String text, TextStyle style) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: ui.TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity);

    return textPainter.size.width;
  }

  String email = "info@futuregrail.com";
  final FaqController faqController = Get.put(FaqController());
  @override
  void initState() {
    super.initState();
    int? argument = Get.arguments;
    if (argument != null) {
      faqController.selectedValue.value = argument;
    }
    //scroll code
    WidgetsBinding.instance.addPostFrameCallback((_) {
      faqController.faqSelectedValue.value;
      faqController.faqQuestionAnswersApi();
      faqController.fetchFAQData();
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
      faqController.selectedValue.value = 0;
      faqController.selectContactUs = List.generate(
        faqController.contactUsList.length,
        (index) => false.obs,
      );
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
    faqController.selectedValue.value = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        faqController.selectedValue.value = 0;
        return true;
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
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    verSpace(50.h),
                    getIvyPrestoCustomText(
                      StringFile.faq,
                      40.sp,
                      black131313,
                    ),
                  ],
                ),
              ),
              verSpace(50.h),
              Padding(
                  padding: EdgeInsets.only(left: 16.0.w, right: 16.w),
                  child: Obx(() {
                    printMyLog('1=====>${faqController.faqSelectedValue.value}');
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: List.generate(faqController.faqList.length, (index) {
                          final String text = faqController.faqList[index];
                          final TextStyle textStyle = TextStyle(
                            fontSize: 18.sp,
                            color: faqController.selectedValue.value == index ? black131313 : taupeGray,
                          );
                          final double textWidth = getTextWidth(text, textStyle);

                          /// toDo : new add

                          final bool isSelected = faqController.selectedValue.value == index;

                          return InkWell(
                            splashColor: Colors.transparent,
                            onTap: () {
                              // faqController.selectedValue.value = index;
                              // faqController.faqSelectedValue.value = text;
                              // printMyLog(
                              //     'faqSelectedValue====>${faqController.faqSelectedValue.value}');
                              // for (var i = 0;
                              //     i < faqController.selectContactUs!.length;
                              //     i++) {
                              //   faqController.selectContactUs![i].value = false;
                              // }
                              faqController.selectedValue.value = index;
                              faqController.faqSelectedValue.value = text.toLowerCase();
                              faqController.filterQuestions();
                            },
                            child: Padding(
                              padding: EdgeInsets.only(
                                top: 10.h,
                                right: (index == faqController.faqList.length - 1) ? 00.0.w : 40.0.w,
                                // right: 40.w,
                              ),
                              child: Column(
                                children: [
                                  getCustomText(
                                    text,
                                    18.sp,
                                    isSelected ? black131313 : taupeGray,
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
                  })),
              Container(
                color: colorBlack26,
                width: double.infinity.w,
                height: 1.h,
              ),
              verSpace(40.h),
              // StreamBuilder(
              //     stream: faqController.selectedValue.stream,
              //     builder: (context, snapshot) {
              //       return Padding(
              //         padding: EdgeInsets.symmetric(horizontal: 15.0.w),
              //         child: Column(children: [
              //           faqController.selectedValue.value == 0
              //               ? const ContactUsClass()
              //               : faqController.selectedValue.value == 1
              //                   ? const AccountClass()
              //                   : faqController.selectedValue.value == 2
              //                       ? const GeneralDetailClass()
              //                       : faqController.selectedValue.value == 3
              //                           ? const AuctionAndBiddingDetailClass()
              //                           : faqController.selectedValue.value == 4
              //                               ? const SellingDetailClass()
              //                               : faqController
              //                                           .selectedValue.value ==
              //                                       5
              //                                   ? const PrivateSalesDetailClass()
              //                                   : const PaymentDetailClass(),
              //         ]),
              //       );
              //     }),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Obx(
                  () {
                    // Check if the selected value is 'AUCTION AND BIDDING'
                    if (faqController.faqSelectedValue.value == 'auction and bidding') {
                      return const AuctionAndBiddingDetailClass(); // Show the widget
                    }

                    final filteredQuestions = faqController.filteredQuestions;
                    return Column(
                      children: List.generate(
                        filteredQuestions.length,
                        (index) {
                          final question = filteredQuestions[index]['question'];
                          final answer = filteredQuestions[index]['answer'];
                          final isExpanded = faqController.expandedIndices.contains(index);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                splashColor: Colors.transparent,
                                onTap: () {
                                  faqController.toggleExpanded(index);
                                },
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 10,
                                      child: getCustomText(
                                        question,
                                        17.sp,
                                        black131313,
                                        weight: FontWeight.w400,
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      isExpanded ? Icons.remove : Icons.add,
                                      color: darkGray,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(),
                              isExpanded ? verSpace(15.h) : verSpace(10.h),
                              if (isExpanded)
                                getCustomText(
                                  answer,
                                  15.sp,
                                  darkBlack,
                                  weight: FontWeight.w400,
                                ),
                              isExpanded ? verSpace(30.h) : verSpace(15.h),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              verSpace(20.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    getCustomText(
                      StringFile.canNotFindYour,
                      15.sp,
                      black131313,
                    ),
                    InkWell(
                      onTap: () async {
                        final Uri emailUri = Uri(
                          scheme: 'mailto',
                          path: email,
                        );
                        if (await canLaunchUrl(emailUri)) {
                          await launchUrl(emailUri);
                        } else {
                          getX.Get.snackbar(
                            "Error",
                            'Could not open email app',
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                            colorText: black131313,
                          );
                        }
                      },
                      child: getCustomText(
                        StringFile.emailId,
                        16.sp,
                        black131313,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              verSpace(80.h),
              const FooterBarMobile(),
            ],
          ),
        ),
      ),
    );
  }
}
