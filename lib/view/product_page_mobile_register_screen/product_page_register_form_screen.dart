import 'package:flutter/gestures.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/controller/product_controller/product_controller.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart' as getX;
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controller/profile_controller/profile_controller.dart';
import '../../model/get_company_list_data_model/get_company_list_data_model.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';

class ProductPageRegisterForm extends StatefulWidget {
  const ProductPageRegisterForm({super.key});

  @override
  State<ProductPageRegisterForm> createState() => _ProductPageRegisterFormState();
}

final ProductController productController = Get.put(ProductController());

class _ProductPageRegisterFormState extends State<ProductPageRegisterForm> {
  final ScrollController _scrollController = ScrollController();
  final _formKey = GlobalKey<FormState>();
  String? eventId;
  int selectedIndex = -1;
  final MyProfileController myProfileController = Get.put(MyProfileController());
  // Future<void> Function()? determineButtonTextCallback;

  @override
  void initState() {
    // productController.selectedTypeListIndex = List<RxBool>.generate(
    //   productController.selectTypeList.length,
    //   (index) => false.obs,
    // );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      myProfileController.isActive.value = true;
      Future.delayed(const Duration(milliseconds: 100), () {
        productController.selectedTypeListIndex = List<RxBool>.generate(
          productController.selectTypeList.length,
          (index) => (index == 0).obs, // Set 0th index to true by default
        );
        // eventId = Get.arguments['eventId'];
        final Map<String, dynamic>? arguments = Get.arguments;
        if (arguments != null) {
          eventId = arguments['eventId'] as String?;
          productController.determineButtonTextCallback = arguments['determineButtonTextCallback'] as Future<void> Function()?;
        }
        if (productController.determineButtonTextCallback != null) {
          productController.determineButtonTextCallback!();
        }
        // EventsController.to.getEventsDetailsCall();
        printMyLog("eventId id===>$eventId");
        initializeState();
        myProfileController.profileApi();
        myProfileController.getCompanyListData();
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

  Future<void> initializeState() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    // Perform asynchronous operations here

    productController.userNameController.text = preferences.getString("userName") ?? '';
    productController.emailController.text = preferences.getString("email") ?? '';

    // Any other async operations can be added here
  }
  //
  // String getSelectedText() {
  //   for (int i = 0; i < selectedTypeListIndex.length; i++) {
  //     if (selectedTypeListIndex[i].value) {
  //       return productController.selectTypeList[i];
  //     }
  //   }
  //   return ''; // Return an empty string or default value if no selection
  // }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        child: Obx(
          () {
            return (myProfileController.isActive.value)
                ? Container(
                    padding: EdgeInsets.only(top: MediaQuery.of(context).size.height / 2.5),
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(
                      color: Color(0xff4285F4),
                      strokeWidth: 1.5,
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              verSpace(30.h),
                              Center(
                                child: getIvyPrestoCustomText(
                                  StringFile.registerNow,
                                  30.sp,
                                  black131313,
                                  weight: FontWeight.w500,
                                ),
                              ),
                              verSpace(40.h),
                              CommonTextFieldClass(
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter user name';
                                  } else if (value.length < 4) {
                                    return 'Username must be at least 4 characters';
                                  }
                                  return null;
                                },
                                controller: productController.userNameController,
                                hintText: StringFile.usernameHintText,
                                borderColorCheck: true,
                                obscureText: false,
                                textColorCheck: true,
                                readOnly: true,
                              ),
                              verSpace(10.h),
                              CommonTextFieldClass(
                                validator: (value) => getEmailValidation(value),
                                controller: productController.emailController,
                                hintText: StringFile.emailAddressHintText,
                                borderColorCheck: true,
                                textColorCheck: true,
                                obscureText: false,
                                readOnly: true,
                              ),
                              verSpace(45.h),
                              getCustomText(
                                StringFile.selectType,
                                14.sp,
                                darkGray,
                              ),
                              verSpace(10.h),
                              Padding(
                                  padding: EdgeInsets.only(right: 60.w),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: List.generate(
                                      productController.selectTypeList.length,
                                      (index) => Obx(
                                        () => InkWell(
                                          splashColor: Colors.transparent,
                                          onTap: () {
                                            bool isSelected = productController.selectedTypeListIndex[index].value;
                                            // Set all items to false
                                            for (var i = 0; i < productController.selectedTypeListIndex.length; i++) {
                                              productController.selectedTypeListIndex[i].value = false;
                                            }
                                            // Toggle the selected state of the clicked item
                                            productController.selectedTypeListIndex[index].value = !isSelected;
                                          },
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 17.h,
                                                width: 17.w,
                                                decoration: BoxDecoration(
                                                  border: Border.all(color: productController.selectedTypeListIndex[index].value ? blueColor : black131313, width: 1.2),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Container(
                                                  height: 17.h,
                                                  width: 17.w,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: productController.selectedTypeListIndex[index].value ? blueColor : Colors.transparent,
                                                  ),
                                                  margin: const EdgeInsets.all(1.5),
                                                ),
                                              ),
                                              horSpace(6.w),
                                              getCustomText(
                                                productController.selectTypeList[index],
                                                16.sp,
                                                black131313,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  )),
                              verSpace(10.h),
                              Obx(() {
                                bool showSecondTextField = productController.selectedTypeListIndex[1].value;
                                return Column(
                                  children: [
                                    if (showSecondTextField)
                                      Column(
                                        children: [
                                          verSpace(10.h),
                                          Row(
                                            children: [
                                              getCustomText(
                                                StringFile.company,
                                                16.sp,
                                                taupeGray,
                                              ),
                                              Spacer(),
                                              InkWell(
                                                onTap: () {
                                                  Get.toNamed(Pages.routeMyProfile);
                                                },
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.add,
                                                      size: 20,
                                                      color: taupeGray,
                                                    ),
                                                    horSpace(5.w),
                                                    getCustomText(
                                                      StringFile.addCompany,
                                                      16.sp,
                                                      taupeGray,
                                                    ),
                                                  ],
                                                ),
                                              )
                                            ],
                                          ),
                                          verSpace(5.h),
                                          Container(
                                            decoration: BoxDecoration(
                                              border: Border(
                                                bottom: BorderSide(
                                                  color: black131313,
                                                  // Specify the color of the bottom border
                                                  width: 1.0, // Specify the width of the bottom border
                                                ),
                                              ),
                                            ),
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton2<String>(
                                                isExpanded: true,
                                                hint: Text(
                                                  'Select Company',
                                                  style: TextStyle(color: taupeGray, fontSize: 14.sp, fontWeight: FontWeight.w400),
                                                ),
                                                // items: productController.items
                                                //     .map((String item) =>
                                                //         DropdownMenuItem<String>(
                                                //           value: item,
                                                //           child: Text(
                                                //             item,
                                                //             style: TextStyle(
                                                //                 fontSize: 14,
                                                //                 color: black131313),
                                                //           ),
                                                //         ))
                                                //     .toList(),
                                                items: (myProfileController.getCompanyListDataModel.value.data?.companies == null || myProfileController.getCompanyListDataModel.value.data!.companies!.isEmpty)
                                                    ? [
                                                        DropdownMenuItem<String>(
                                                          value: null,
                                                          child: Text(
                                                            'No Company Data',
                                                            style: TextStyle(
                                                              fontSize: 14,
                                                              color: black131313,
                                                            ),
                                                          ),
                                                        ),
                                                      ]
                                                    : myProfileController.getCompanyListDataModel.value.data!.companies!
                                                        .map((company) => DropdownMenuItem<String>(
                                                              value: company.name,
                                                              child: Text(
                                                                company.name ?? '',
                                                                style: TextStyle(
                                                                  fontSize: 14,
                                                                  color: black131313,
                                                                ),
                                                              ),
                                                            ))
                                                        .toList(),
                                                value: productController.selectedValue,
                                                // onChanged: (String? value) {
                                                //   setState(() {
                                                //     productController.selectedValue = value;
                                                //
                                                //   });
                                                // },
                                                onChanged: (String? value) {
                                                  // Find the selected company by name
                                                  final selectedCompany = myProfileController.getCompanyListDataModel.value.data!.companies!.firstWhere(
                                                    (company) => company.name == value,
                                                    orElse: () => Company(id: '', name: ''), // Default value in case not found
                                                  );

                                                  setState(() {
                                                    productController.selectedValue = value;
                                                    productController.selectedCompanyId = selectedCompany.id;
                                                    printMyLog('selectedValue=====>${productController.selectedValue}');
                                                    printMyLog('id=====>${productController.selectedCompanyId}');
                                                  });
                                                },
                                                buttonStyleData: const ButtonStyleData(
                                                  padding: EdgeInsets.symmetric(horizontal: 00),
                                                  height: 40,
                                                  width: double.infinity,
                                                ),
                                                menuItemStyleData: const MenuItemStyleData(
                                                  height: 40,
                                                ),
                                                dropdownStyleData: DropdownStyleData(
                                                  maxHeight: 300,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    verSpace(10.h),
                                    CommonTextFieldClass(
                                      validator: (value) {
                                        if (value?.isEmpty ?? true) {
                                          return 'Bid amount is required';
                                        }
                                        return null;
                                      },
                                      controller: productController.anticipatedBidAmountController,
                                      hintText: StringFile.anticipatedBidAmount,
                                      borderColorCheck: true,
                                      textColorCheck: true,
                                      obscureText: false,
                                      keyboardType: TextInputType.number,
                                      errorTextColorCheck: true,
                                    ),
                                  ],
                                );
                              }),
                              verSpace(40.h),
                              Row(
                                children: [
                                  getCustomText(
                                    StringFile.kycStatus,
                                    16.sp,
                                    darkGray,
                                  ),
                                  horSpace(60.w),
                                  Obx(
                                    () {
                                      printMyLog("kycStatus===>${myProfileController.profileModel.value.data?.kycStatus}");
                                      if (myProfileController.profileModel.value.data?.kycStatus == "Completed") {
                                        printMyLog("Completed");
                                      } else if (myProfileController.profileModel.value.data?.kycStatus == "Pending") {
                                        printMyLog("Pending");
                                      }
                                      return Container(
                                        decoration: BoxDecoration(
                                          // color: Colors.blue.shade100,
                                          color: myProfileController.profileModel.value.data?.kycStatus == "Completed" ? Colors.blue.shade100 : redColor,
                                          borderRadius: BorderRadius.circular(25.r),
                                        ),
                                        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
                                        child: myProfileController.profileModel.value.data?.kycStatus == "Completed"
                                            ? Row(
                                                children: [
                                                  getAssetImage(AppImages.check, 16.w, 16.h),
                                                  horSpace(6.w),
                                                  getCustomText(
                                                    StringFile.verified,
                                                    18.sp,
                                                    black131313,
                                                    weight: FontWeight.w400,
                                                  ),
                                                ],
                                              )
                                            : Row(
                                                children: [
                                                  InkWell(
                                                    onTap: () {
                                                      Get.toNamed(Pages.routeMyProfile);
                                                    },
                                                    child: getCustomText(
                                                      StringFile.verifyNow,
                                                      18.sp,
                                                      whiteColor,
                                                      weight: FontWeight.w400,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      );
                                    },
                                  )
                                ],
                              ),
                              verSpace(20.h),
                              Obx(() => InkWell(
                                    splashColor: Colors.transparent,
                                    onTap: () {
                                      productController.selectedBox.value = !productController.selectedBox.value;
                                    },
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        productController.selectedBox.value
                                            ? Icon(
                                                Icons.check_box,
                                                color: colorBlue,
                                              )
                                            : Icon(
                                                Icons.check_box_outline_blank,
                                                color: greyShade500,
                                              ),
                                        horSpace(7.w),
                                        Expanded(
                                          child: Text.rich(
                                            TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: StringFile.byClicking,
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    // Example font size, adjust as needed
                                                    color: darkGray,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                LinkTextSpan(
                                                  url: StringFile.registrationPdf1,
                                                  text: StringFile.byClicking1,
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    // Example font size, adjust as needed
                                                    color: darkGray,
                                                    fontWeight: FontWeight.w400,
                                                    decoration: TextDecoration.underline,
                                                    decorationColor: Colors.black,
                                                    decorationThickness: 1.5,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: StringFile.byClicking2,
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    // Example font size, adjust as needed
                                                    color: darkGray,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                LinkTextSpan(
                                                  url: 'https://asn-uat-design.shaeryldatatech.in/files/COS_FG_2024.pdf',
                                                  text: StringFile.byClicking1,
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    // Example font size, adjust as needed
                                                    color: darkGray,
                                                    fontWeight: FontWeight.w400,
                                                    decoration: TextDecoration.underline,
                                                    decorationColor: Colors.black,
                                                    decorationThickness: 1.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                              verSpace(10.h),
                              Obx(() => Visibility(
                                    visible: !productController.selectedBox.value && productController.showErrorMessage.value,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: getCustomText(
                                        "You must agree to the terms",
                                        13.sp,
                                        Colors.red,
                                      ),
                                    ),
                                  )),
                              verSpace(15.h),
                              Row(
                                children: [
                                  CustomAppButton(
                                    horizontal: 60.w,
                                    height: 50.h,
                                    text: StringFile.cancel,
                                    color: backgroundColor,
                                    textColor: black131313,
                                    border: Border.all(color: black131313),
                                    buttonTapped: () {
                                      productController.anticipatedBidAmountController.clear();
                                      productController.selectedValue = null;
                                      productController.selectedCompanyId = null;
                                      printMyLog('2=====>${productController.anticipatedBidAmountController.text}');
                                      Get.back();
                                    },
                                  ),
                                  const Spacer(),
                                  // CustomAppButton(
                                  //   horizontal: 55.w,
                                  //   text: StringFile.submit,
                                  //   color: black131313,
                                  //   textColor: backgroundColor,
                                  //   buttonTapped: () {
                                  //     if (_formKey.currentState?.validate() ?? false) {
                                  //       bool showSecondTextField = productController
                                  //           .selectedTypeListIndex[1].value;
                                  //       // Validate the form
                                  //       if (showSecondTextField) {
                                  //         if (productController.selectedValue == null) {
                                  //           // getX.Get.snackbar(
                                  //           //   "Error",
                                  //           //   StringFile.pleaseSelectACompany,
                                  //           //   margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                                  //           //   colorText: black131313,
                                  //           //   backgroundColor: whiteColor,
                                  //           //   borderColor: redColor
                                  //           // );
                                  //           showCustomToast(
                                  //             title: 'Error',
                                  //             description:
                                  //                 StringFile.pleaseSelectACompany,
                                  //             type: ToastificationType.error,
                                  //             progressColor: redColor,
                                  //             borderColor: redColor,
                                  //             icon: Icons.error,
                                  //           );
                                  //         }
                                  //       }
                                  //       if (!productController.selectedBox.value) {
                                  //         // Show the error message if the checkbox is not selected
                                  //         productController.showErrorMessage.value = true;
                                  //       } else {
                                  //         // Proceed with your submission logic
                                  //         productController.registrationApiCall(
                                  //           productController
                                  //               .anticipatedBidAmountController.text,
                                  //           productController.getSelectedText(),
                                  //           eventId,
                                  //           context,
                                  //         );
                                  //         // Hide the error message after submission
                                  //         productController.showErrorMessage.value =
                                  //             false;
                                  //       }
                                  //     }
                                  //   },
                                  // ),
                                  CustomAppButton(
                                    horizontal: 55.w,
                                    text: StringFile.submit,
                                    color: black131313,
                                    textColor: backgroundColor,
                                    buttonTapped: () {
                                      if (myProfileController.profileModel.value.data?.kycStatus == "Pending") {
                                        // Show a message if KYC is still pending
                                        showCustomToast(
                                          title: 'KYC Pending',
                                          description: 'KYC is still pending or under review. You cannot submit the form at this time.',
                                          type: ToastificationType.error,
                                          progressColor: redColor,
                                          borderColor: redColor,
                                          icon: Icons.error,
                                        );
                                      } else {
                                        // Proceed only if KYC is not pending
                                        if (_formKey.currentState?.validate() ?? false) {
                                          bool showSecondTextField = productController.selectedTypeListIndex[1].value;
                                          // Validate the form
                                          if (showSecondTextField && productController.selectedValue == null) {
                                            showCustomToast(
                                              title: 'Error',
                                              description: StringFile.pleaseSelectACompany,
                                              type: ToastificationType.error,
                                              progressColor: redColor,
                                              borderColor: redColor,
                                              icon: Icons.error,
                                            );
                                          } else if (!productController.selectedBox.value) {
                                            // Show the error message if the checkbox is not selected
                                            productController.showErrorMessage.value = true;
                                          } else {
                                            // Proceed with your submission logic
                                            productController
                                                .registrationApiCall(
                                              productController.anticipatedBidAmountController.text,
                                              productController.getSelectedText(),
                                              eventId,
                                              productController.selectedCompanyId,
                                              context,
                                            )
                                                .then((_) {
                                              // Clear the values after the API call completes

                                              productController.anticipatedBidAmountController.clear();
                                              productController.selectedValue = null;
                                              productController.selectedCompanyId = null;
                                              printMyLog('1=====>${productController.anticipatedBidAmountController}');
                                            });
                                            // Hide the error message after submission
                                            productController.showErrorMessage.value = false;
                                          }
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                              verSpace(40.h),
                              Center(
                                child: RichText(
                                  text: LinkTextSpan(
                                    url: 'https://asn-uat-design.shaeryldatatech.in/files/fg-how-to-register.pdf',
                                    text: StringFile.howToRegister,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      color: darkGray,
                                      decoration: TextDecoration.underline,
                                      decorationThickness: 1.5,
                                      decorationColor: darkGray,
                                    ),
                                  ),
                                ),
                              ),
                              verSpace(100.h),
                            ],
                          ),
                        ),
                      ),
                      const FooterBarMobile(),
                    ],
                  );
          },
        ),
      ),
    );
  }
}

class LinkTextSpan extends TextSpan {
  LinkTextSpan({required TextStyle style, required String url, required String text})
      : super(
            style: style,
            text: text,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                launch(url);
              });
}

// class MyPdfViewer extends StatefulWidget {
//   final String title;
//   final String pdfPath;
//
//   const MyPdfViewer({super.key, required this.title, required this.pdfPath});
//
//   @override
//   State<MyPdfViewer> createState() => _MyPdfViewerState();
// }
//
// class _MyPdfViewerState extends State<MyPdfViewer> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: getCustomText(
//           widget.title,
//           16.sp,
//           black131313,
//         ),
//       ),
//       body: SfPdfViewer.asset(widget.pdfPath),
//     );
//   }
// }

class SuccessfullyCreated extends StatefulWidget {
  const SuccessfullyCreated({super.key});

  @override
  State<SuccessfullyCreated> createState() => _SuccessfullyCreatedState();
}

class _SuccessfullyCreatedState extends State<SuccessfullyCreated> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: getIvyPrestoCustomText(StringFile.successfullyCreated, 30.sp, textAlign: TextAlign.center, black131313, weight: FontWeight.w600),
          ),
          verSpace(30.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            child: CustomAppButton(
              text: StringFile.goToAuction,
              color: black131313,
              textColor: backgroundColor,
              buttonTapped: () {},
            ),
          ),
        ],
      ),
    );
  }
}
