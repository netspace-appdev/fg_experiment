import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/controller/forget_password_controller/forget_password_controller.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/utils/widgets/button.dart';
import 'package:shaerylproject/utils/widgets/common_app_bar.dart';
import 'package:shaerylproject/utils/widgets/common_footer_side.dart';
import 'package:shaerylproject/utils/widgets/common_textField_class.dart';
import 'package:shaerylproject/utils/widgets/custom_widgets.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ForgotPasswordController forgotPasswordController = Get.put(ForgotPasswordController());
  final formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    //scroll code
    WidgetsBinding.instance.addPostFrameCallback((_) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: black131313,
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
        child: Form(
          key: formKey,
          child: Column(
            children: [
              verSpace(15.h),
              Container(
                width: double.infinity,
                color: black131313,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          verSpace(20.h),
                          Container(
                            height: 294.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(AppImages.forgotPasswordImage),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          verSpace(35.h),
                          getIvyPrestoCustomText(
                            StringFile.forgotPasswordText,
                            35.sp,
                            backgroundColor,
                            letterSpacing: 1.1,
                            weight: FontWeight.w600,
                          ),
                          verSpace(30.h),
                          getIvyPrestoCustomText(
                            StringFile.pleaseEnterYourRegisteredEmail,
                            18.sp,
                            backgroundColor,
                            letterSpacing: 1,
                          ),
                          verSpace(30.h),
                          CommonTextFieldClass(
                            controller: forgotPasswordController.emailController,
                            hintText: StringFile.emailAddressHintText,
                            obscureText: false,
                            validator: (value) => getEmailValidation(value),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          verSpace(40.h),
                          CustomAppButton(
                            text: StringFile.sendResetPasswordLink,
                            color: backgroundColor,
                            textColor: black131313,
                            buttonTapped: () {
                              if (formKey.currentState?.validate() ?? false) {
                                forgotPasswordController.forgotPasswordApi(context);
                              }
                            },
                          ),
                          verSpace(40.h),
                          Row(
                            // mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              getCustomText(
                                StringFile.backTo,
                                16.sp,
                                whiteColor,
                              ),
                              InkWell(
                                onTap: () {
                                  Get.toNamed(Pages.routeLoginPage);
                                },
                                child: getCustomText(
                                  StringFile.signIn,
                                  16.sp,
                                  whiteColor,
                                  textDecoration: TextDecoration.underline,
                                  decorationColor: whiteColor,
                                  decorationThickness: 1,
                                ),
                              ),
                            ],
                          ),
                          verSpace(20.h),
                        ],
                      ),
                    ),
                    verSpace(10.h),
                    Container(height: 1.h, width: double.infinity, color: dimGray),
                    const FooterBarMobile(),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
