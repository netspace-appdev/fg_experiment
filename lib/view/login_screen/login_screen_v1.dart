import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../controller/login_controller/login_controller_v1.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/constants/constants.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/widgets/common_footer_side.dart';

/// Enterprise-level Login Screen V1
/// Clean, focused sign-in functionality without unnecessary features
class LoginScreenV1 extends StatelessWidget {
  const LoginScreenV1({super.key});

  // Class-level static final variables to avoid recreation on every build
  static final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Get controller when needed
  LoginControllerV1 get _controller => Get.find<LoginControllerV1>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      key: _scaffoldKey,
      appBar: CommonAppBar1(
        scaffoldKey: _scaffoldKey,
        scrollController: ScrollController(),
      ),
      drawer: Drawer(
        width: double.infinity,
        backgroundColor: black131313,
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: backgroundColor,
              ),
              child: Center(
                child: getCustomText(
                  'Menu',
                  24.sp,
                  black131313,
                  font: 'IvyPrestoHeadline',
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.home, color: backgroundColor),
              title: getCustomText('Home', 16.sp, backgroundColor),
              onTap: () {
                Get.back();
                Get.toNamed(Pages.routeHomev1);
              },
            ),
            ListTile(
              leading: Icon(Icons.close, color: backgroundColor),
              title: getCustomText('Close', 16.sp, backgroundColor),
              onTap: () => Get.back(),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Container(
            color: black131313,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verSpace(50.h),

                      // Header Image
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

                      // Sign In Title
                      getCustomText(
                        StringFile.signIn,
                        40.sp,
                        backgroundColor,
                        font: 'IvyPrestoHeadline',
                      ),

                      verSpace(10.h),

                      // Email Field
                      CommonTextFieldClass(
                        controller: _controller.emailController,
                        hintText: StringFile.emailAddressHintText,
                        obscureText: false,
                        validator: _controller.validateEmail,
                        keyboardType: TextInputType.emailAddress,
                        errorTextColorCheck: true,
                      ),

                      verSpace(10.h),

                      // Password Field
                      CommonTextFieldClass(
                        controller: _controller.passwordController,
                        hintText: StringFile.passwordHintText1,
                        obscureText: _controller.passwordVisible,
                        validator: _controller.validatePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _controller.passwordVisible
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: backgroundColor,
                            size: 20,
                          ),
                          onPressed: _controller.togglePasswordVisibility,
                        ),
                        errorTextColorCheck: true,
                      ),

                      verSpace(40.h),

                      // Sign In Button
                      Obx(() => ElevatedButton(
                        onPressed: () {
                          _handleSignIn(context, _formKey, _controller);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: backgroundColor,
                          foregroundColor: black131313,
                          minimumSize: Size(double.infinity, 50.h),
                        ),
                        child: Text(
                          _controller.isLoading ? 'Signing In...' : StringFile.signIn,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )),

                      verSpace(40.h),

                      // Forgot Password Link
                      Center(
                        child: InkWell(
                          splashColor: Colors.transparent,
                          onTap: () {
                            Get.toNamed(Pages.routeForgetPasswordScreen);
                          },
                          child: getCustomText(
                            StringFile.forgotPassword,
                            14.sp,
                            whiteColor,
                            textDecoration: TextDecoration.underline,
                            decorationColor: whiteColor,
                            decorationThickness: 2,
                          ),
                        ),
                      ),

                      verSpace(40.h),

                      // Sign Up Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          getCustomText(
                            StringFile.doNotHaveAnAccount,
                            14.sp,
                            whiteColor,
                          ),
                          InkWell(
                            onTap: () {
                              Get.toNamed(Pages.routeSignUpStep1);
                            },
                            child: getCustomText(
                              StringFile.signUp,
                              14.sp,
                              whiteColor,
                              textDecoration: TextDecoration.underline,
                              decorationColor: whiteColor,
                              decorationThickness: 1,
                            ),
                          ),
                        ],
                      ),

                      verSpace(40.h),
                    ],
                  ),
                ),
                 Container(height: 1.h, width: double.infinity, color: dimGray),
                 const FooterBarMobile(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Handle sign in button tap
  void _handleSignIn(BuildContext context, GlobalKey<FormState> formKey, LoginControllerV1 loginController) {
    // Prevent multiple submissions while loading
    if (loginController.isLoading) {
      return;
    }
    
    if (formKey.currentState?.validate() ?? false) {
      printMyLog("p------> Sign in tapped");
      loginController.login(context);
    }
  }
}
