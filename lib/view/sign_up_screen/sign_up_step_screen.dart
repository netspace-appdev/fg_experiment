import 'dart:ui';
import 'package:country_code_picker_plus/country_code_picker_plus.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart' as getX;
import 'package:toastification/toastification.dart';
import '../../controller/sign_up_controller/sign_up_controller.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';

class SignUpStep1Screen extends StatefulWidget {
  final int index;
  const SignUpStep1Screen({super.key, this.index = 0});

  @override
  State<SignUpStep1Screen> createState() => _SignUpStep1ScreenState();
}

class _SignUpStep1ScreenState extends State<SignUpStep1Screen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final SignUpController signUpController = Get.put(SignUpController());
  final ScrollController _scrollController = ScrollController();
  bool isActive = false;
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      signUpController.passwordVisible.value = true;
      signUpController.confirmPasswordVisible.value = true;
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }

        switch (widget.index) {
          case 0:
            homePageControllerV1.scrollToTabPosition(signUpController.signUpPageKey);
            break;
        }
      });
      signUpController.clearAllControllers();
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

  _printCountryCode(Country? country) {
    if (country != null) {
      debugPrint(country.name);
      debugPrint(country.code);
      debugPrint(country.dialCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      key: _scaffoldKey,
      appBar: CommonAppBar1(
        scaffoldKey: _scaffoldKey,
        scrollController: _scrollController,
        colorCheck: false,
      ),
      drawer: Drawer(
        width: double.infinity,
        backgroundColor: black131313,
        child: const DrawerOpen(),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Container(
          color: black131313,
          child: Column(
            key: signUpController.signUpPageKey,
            children: [
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        verSpace(50.h),
                        Container(
                          height: 294.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: signUpController.isStep2Active.value ? AssetImage(AppImages.signUpWatchImageStep2) : AssetImage(AppImages.forgotPasswordImage),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        verSpace(35.h),
                        getCustomText(StringFile.signUp, 40.sp, backgroundColor, font: 'IvyPrestoHeadline'),
                        verSpace(35.h),
                        signUpController.isStep2Active.value
                            ? Form(
                                key: signUpController.step2FormKey,
                                child: Column(
                                  children: [
                                    CommonTextFieldClass(
                                      validator: (value) => getEmailValidation(value),
                                      controller: signUpController.emailAddressController,
                                      hintText: StringFile.emailAddressHintText,
                                      obscureText: false,
                                      keyboardType: TextInputType.emailAddress,
                                      errorTextColorCheck: false,
                                      onChanged: (p0) {
                                        signUpController.step2FormKey.currentState?.validate();
                                      },
                                    ),
                                    verSpace(25.h),
                                    CommonTextFieldClass(
                                      onTap: () {},
                                      validator: (value) => getPasswordValidation1(value),
                                      controller: signUpController.signUpPasswordController,
                                      hintText: StringFile.passwordHintText1,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          signUpController.passwordVisible.value ? Icons.visibility_off : Icons.visibility,
                                          color: backgroundColor,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(
                                            () {
                                              signUpController.passwordVisible.value = !signUpController.passwordVisible.value;
                                            },
                                          );
                                        },
                                      ),
                                      // onChanged: (p0) {
                                      //   signUpController.formKey.currentState
                                      //       ?.validate();
                                      // },
                                      onChanged: (password) {
                                        signUpController.updateValidationStatus(password); // Updates validation status
                                        signUpController.step2FormKey.currentState?.validate(); // Validates the form
                                      },
                                      obscureText: signUpController.passwordVisible.value,
                                      errorTextColorCheck: false,
                                    ),
                                    verSpace(25.h),
                                    CommonTextFieldClass(
                                      validator: (value) {
                                        if (value?.isEmpty ?? true) {
                                          return 'Confirm password is required';
                                        } else if (signUpController.signUpPasswordController.text != value) {
                                          return 'Passwords must match';
                                        }
                                        return null;
                                      },
                                      onChanged: (p0) {
                                        signUpController.step2FormKey.currentState?.validate();
                                      },
                                      controller: signUpController.confirmPasswordController,
                                      hintText: StringFile.confirmPasswordHintText,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          signUpController.confirmPasswordVisible.value ? Icons.visibility_off : Icons.visibility,
                                          color: backgroundColor,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(
                                            () {
                                              signUpController.confirmPasswordVisible.value = !signUpController.confirmPasswordVisible.value;
                                            },
                                          );
                                        },
                                      ),
                                      obscureText: signUpController.confirmPasswordVisible.value,
                                      errorTextColorCheck: false,
                                    ),
                                  ],
                                ),
                              )
                            : Form(
                                key: signUpController.step1FormKey,
                                child: Column(
                                  children: [
                                    CommonTextFieldClass(
                                      validator: (value) {
                                        if (value?.isEmpty ?? true) {
                                          return "First Name is required";
                                        }
                                        bool firstNameValid = RegExp(r'^[a-zA-Z]+$').hasMatch(value!);

                                        if (!firstNameValid) {
                                          return "First Name should not contain special characters or\nnumbers";
                                        }

                                        // If everything is fine, return null (indicating no errors)
                                        return null;
                                      },
                                      onChanged: (p0) {
                                        signUpController.step1FormKey.currentState?.validate();
                                      },
                                      controller: signUpController.myFirstNameController,
                                      hintText: StringFile.myFirstNameHintText,
                                      obscureText: false,
                                      errorTextColorCheck: false,
                                    ),
                                    verSpace(15.h),
                                    CommonTextFieldClass(
                                      validator: (value) {
                                        if (value?.isEmpty ?? true) {
                                          return "Last Name is required";
                                        }
                                        bool lastNameValid = RegExp(r'^[a-zA-Z]+$').hasMatch(value!);

                                        if (!lastNameValid) {
                                          return "Last Name should not contain special characters or\nnumbers";
                                        }

                                        // If everything is fine, return null (indicating no errors)
                                        return null;
                                      },
                                      onChanged: (p0) {
                                        signUpController.step1FormKey.currentState?.validate();
                                      },
                                      controller: signUpController.myLastNameController,
                                      hintText: StringFile.lastNameHintText,
                                      obscureText: false,
                                      errorTextColorCheck: false,
                                    ),
                                    verSpace(15.h),
                                    CommonTextFieldClass(
                                      onChanged: (p0) {
                                        signUpController.step1FormKey.currentState?.validate();
                                      },
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Username is required';
                                        } else if (value.length < 4) {
                                          return 'Username must be at least 4 characters';
                                        }
                                        return null;
                                      },
                                      errorTextColorCheck: false,
                                      controller: signUpController.myUserNameController,
                                      hintText: StringFile.usernameHintText,
                                      obscureText: false,
                                    ),
                                    verSpace(15.h),
                                    CommonTextFieldClass(
                                      onChanged: (p0) {
                                        signUpController.step1FormKey.currentState?.validate();
                                      },
                                      validator: (value) {
                                        if (value?.isEmpty ?? true) {
                                          return 'Address is required';
                                        }
                                        return null;
                                      },

                                      controller: signUpController.shippingAddressController,
                                      hintText: StringFile.shippingAddressHintText,
                                      obscureText: false,
                                      // errorTextColorCheck: true,
                                    ),
                                    verSpace(15.h),
                                    Obx(
                                      () {
                                        return Row(
                                          children: [
                                            InkWell(
                                              borderRadius: BorderRadius.circular(3.r),
                                              onTap: () async {
                                                SharedPreferences preferences = await SharedPreferences.getInstance();
                                                signUpController.billingAddress.value = !signUpController.billingAddress.value;
                                                String selectedShippingAddress = '';
                                                if (signUpController.billingAddress.value) {
                                                  selectedShippingAddress = signUpController.shippingAddressController.text;
                                                  printMyLog("Shipping Address: $selectedShippingAddress");
                                                  await preferences.setString("shippingAddress", signUpController.shippingAddressController.text);
                                                  String shippingAddress = preferences.getString("shippingAddress") ?? '';
                                                  printMyLog('shippingAddress=====>$shippingAddress');
                                                } else {
                                                  selectedShippingAddress = '';
                                                }
                                              },
                                              child: Container(
                                                height: 20.h,
                                                width: 20.w,
                                                decoration: BoxDecoration(
                                                  color: signUpController.billingAddress.value ? Colors.blue : backgroundColor,
                                                  borderRadius: BorderRadius.circular(3.r),
                                                ),
                                                child: signUpController.billingAddress.value
                                                    ? Center(
                                                        child: Icon(
                                                          Icons.check,
                                                          size: 18,
                                                          color: whiteColor,
                                                        ),
                                                      )
                                                    : const SizedBox(),
                                              ),
                                            ),
                                            horSpace(10.w),
                                            getCustomText(
                                              StringFile.billingAddress,
                                              15.sp,
                                              backgroundColor,
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    verSpace(25.h),
                                    StreamBuilder(
                                        stream: signUpController.dialCode.stream,
                                        builder: (context, snapshot) {
                                          return CommonTextFieldClass(
                                            onChanged: (p0) {
                                              signUpController.step1FormKey.currentState?.validate();
                                            },
                                            validator: (value) {
                                              if (value == null || value.isEmpty) {
                                                return 'Mobile Number is required';
                                              } else if (value.length < 5) {
                                                return 'Invalid phone number format';
                                              }
                                              return null;
                                            },
                                            controller: signUpController.myMobileNumberController,
                                            hintText: StringFile.mobileNumberHintText,
                                            errorTextColorCheck: false,
                                            obscureText: false,
                                            maxLength: 15,
                                            contentPadding: EdgeInsets.only(top: 15.h, bottom: 15.h),
                                            keyboardType: TextInputType.number,
                                            prefixIcon: CountryCodePicker(
                                              padding: EdgeInsets.only(bottom: 0.h, right: 10.h),
                                              textStyle: TextStyle(
                                                color: whiteColor,
                                                fontSize: 14.sp,
                                              ),
                                              onChanged: (country) {
                                                setState(() {
                                                  signUpController.dialCode.value = country.dialCode ?? '';
                                                });
                                                _printCountryCode(country);
                                              },
                                              initialSelection: 'IN',
                                              favorite: [signUpController.dialCode.value],
                                              showFlag: false,
                                              showFlagDialog: true,
                                              showDropDownButton: false,
                                            ),
                                          );
                                        }),
                                  ],
                                ),
                              ),
                        signUpController.isStep2Active.value ? verSpace(30.h) : verSpace(40.h),
                        signUpController.isStep2Active.value
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 40.0),
                                child: Column(
                                  children: List.generate(
                                    5,
                                    (index) {
                                      bool isValidationComplete = signUpController.passwordValidationStatusList[index];
                                      return Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        // mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            height: 4.h,
                                            width: 4.w,
                                            decoration: BoxDecoration(
                                              color: isValidationComplete ? Colors.white : taupeGray, // Green when valid
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          horSpace(10.w),
                                          // getCustomText(
                                          //   signUpController
                                          //           .passwordValidationTextList[
                                          //       index],
                                          //   14.sp,
                                          //   taupeGray,
                                          // ),
                                          getCustomText(
                                            signUpController.passwordValidationTextList[index],
                                            14.sp,
                                            isValidationComplete ? Colors.white : taupeGray,
                                            textDecoration: isValidationComplete ? TextDecoration.lineThrough : null, // Apply line-through only when valid
                                            decorationColor: isValidationComplete ? Colors.white : null,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              )
                            : const SizedBox(),
                        signUpController.isStep2Active.value
                            ? CustomAppButton(
                                text: signUpController.isLoading.value ? 'Loading...' : StringFile.signUp,
                                color: backgroundColor,
                                textColor: black131313,
                                buttonTapped: () {
                                  if (!signUpController.isLoading.value) {
                                    if (signUpController.step2FormKey.currentState!.validate()) {
                                      if (signUpController.isTermsAndConditions.value) {
                                        signUpController.signUpApiCall(context);
                                      } else {
                                        showCustomToast(
                                          title: 'Terms and Conditions',
                                          description: "Please accept the Terms and Conditions to proceed.",
                                          type: ToastificationType.error,
                                          borderColor: orangeColor,
                                          icon: Icons.error,
                                          progressColor: orangeColor,
                                        );
                                        // Get.snackbar(
                                        //   "Terms and Conditions",
                                        //   "Please accept the Terms and Conditions to proceed.",
                                        //   backgroundColor: whiteColor,
                                        //   colorText: black131313,
                                        // );
                                      }
                                    }
                                  }
                                },
                              )
                            : CustomAppButton(
                                text: StringFile.next,
                                color: backgroundColor,
                                textColor: black131313,
                                buttonTapped: () async {
                                  SharedPreferences preferences = await SharedPreferences.getInstance();
                                  if (signUpController.step1FormKey.currentState!.validate()) {
                                    signUpController.isStep2Active.value = true;
                                    String selectedShippingAddress = '';
                                    if (signUpController.billingAddress.value) {
                                      selectedShippingAddress = signUpController.shippingAddressController.text;
                                      printMyLog("Shipping Address 1: $selectedShippingAddress");
                                      await preferences.setString("shippingAddress", signUpController.shippingAddressController.text);
                                      String shippingAddress = preferences.getString("shippingAddress") ?? '';
                                      printMyLog('shippingAddress 1=====>$shippingAddress');
                                    } else {
                                      selectedShippingAddress = '';
                                    }
                                    setState(() {});
                                  }
                                },
                              ),
                        signUpController.isStep2Active.value ? verSpace(20.h) : verSpace(40.h),
                        signUpController.isStep2Active.value
                            ? Padding(
                                padding: EdgeInsets.only(top: 10.0.h, bottom: 30.h),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    InkWell(
                                      splashColor: Colors.transparent,
                                      onTap: () {
                                        signUpController.isTermsAndConditions.value = !signUpController.isTermsAndConditions.value;
                                      },
                                      child: Container(
                                        height: 20,
                                        width: 20,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xffE5E5E7),
                                            width: 2,
                                          ),
                                        ),
                                        child: Center(
                                          child: signUpController.isTermsAndConditions.value
                                              ? Container(
                                                  height: 18,
                                                  width: 18,
                                                  margin: const EdgeInsets.all(2.5),
                                                  decoration: const BoxDecoration(
                                                    color: Colors.white,
                                                    shape: BoxShape.circle,
                                                  ),
                                                )
                                              : const SizedBox(),
                                        ),
                                      ),
                                    ),
                                    horSpace(10.w),
                                    getCustomText(
                                      StringFile.aAgreeToThe,
                                      14.sp,
                                      whiteColor,
                                    ),
                                    horSpace(3.w),
                                    InkWell(
                                      onTap: () {
                                        Get.toNamed(Pages.routeTermsAndConditions);
                                      },
                                      child: getCustomText(
                                        StringFile.termsAndConditions1,
                                        14.sp,
                                        whiteColor,
                                        textDecoration: TextDecoration.underline,
                                        decorationColor: whiteColor,
                                        decorationThickness: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox(),
                        signUpController.isStep2Active.value
                            ? Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: StringFile.yourPersonal,
                                      style: TextStyle(
                                        fontFamily: 'YourFontFamily',
                                        // Replace with your font family
                                        fontSize: 13.sp,
                                        // Example font size, adjust as needed
                                        color: backgroundColor,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    TextSpan(
                                      text: StringFile.privacyPolicy1,
                                      style: TextStyle(
                                        fontFamily: 'YourFontFamily',
                                        // Replace with your font family
                                        fontSize: 13.sp,
                                        // Example font size, adjust as needed
                                        color: backgroundColor,
                                        fontWeight: FontWeight.w400,
                                        decoration: TextDecoration.underline,
                                        decorationColor: greyShade500,
                                        decorationThickness: 1.5,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          printMyLog('Privacy Policy tapped');
                                          Get.toNamed(Pages.routePrivacyPolicy);
                                        },
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.left, // Adjust text alignment as needed
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  getCustomText(
                                    StringFile.alreadyHaveAnAccount,
                                    14.sp,
                                    whiteColor,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Get.toNamed(Pages.routeLoginPage);
                                    },
                                    child: getCustomText(
                                      StringFile.signIn,
                                      14.sp,
                                      whiteColor,
                                      textDecoration: TextDecoration.underline,
                                      decorationColor: whiteColor,
                                      decorationThickness: 1,
                                    ),
                                  ),
                                ],
                              ),
                        verSpace(60.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              // onTap: () {
                              //   signUpController.isStep2Active.value = false;
                              //   setState(() {}); // Rebuild to reflect state change
                              // },
                              onTap: () {
                                // Reset Step 2 form when navigating back to Step 1
                                signUpController.step2FormKey.currentState?.reset();
                                signUpController.isStep2Active.value = false;
                              },
                              child: getCustomText(
                                StringFile.step1,
                                14.sp,
                                whiteColor,
                              ),
                            ),
                            horSpace(12.w),
                            Container(
                              height: 1.h,
                              width: 58.w,
                              color: backgroundColor,
                            ),
                            horSpace(12.w),
                            InkWell(
                              // onTap: () async {
                              //   // signUpController.isStep2Active.value = true;
                              //   SharedPreferences preferences =
                              //       await SharedPreferences.getInstance();
                              //   if (signUpController.step1FormKey.currentState!
                              //       .validate()) {
                              //     signUpController.isStep2Active.value = true;
                              //     String selectedShippingAddress = '';
                              //     if (signUpController.billingAddress.value) {
                              //       selectedShippingAddress = signUpController
                              //           .shippingAddressController.text;
                              //       printMyLog(
                              //           "Shipping Address 1: $selectedShippingAddress");
                              //       await preferences.setString(
                              //           "shippingAddress",
                              //           signUpController
                              //               .shippingAddressController.text);
                              //       String shippingAddress = preferences
                              //               .getString("shippingAddress") ??
                              //           '';
                              //       printMyLog(
                              //           'shippingAddress 1=====>$shippingAddress');
                              //     } else {
                              //       selectedShippingAddress = '';
                              //     }
                              //
                              //     setState(() {});
                              //   }
                              // },
                              onTap: () async {
                                if (signUpController.step1FormKey.currentState!.validate()) {
                                  // Reset Step 1 form when navigating to Step 2
                                  signUpController.step1FormKey.currentState?.reset();
                                  signUpController.isStep2Active.value = true;
                                }
                              },
                              child: getCustomText(
                                StringFile.step2,
                                14.sp,
                                signUpController.isStep2Active.value ? whiteColor : taupeGray,
                              ),
                            ),
                          ],
                        ),
                        verSpace(30.h),
                      ],
                    ),
                  )),
              verSpace(30.h),
              Container(height: 1.h, width: double.infinity, color: dimGray),
              const FooterBarMobile(),
            ],
          ),
        ),
      ),
    );
  }
}
