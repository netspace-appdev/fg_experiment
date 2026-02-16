import 'dart:convert';
import 'dart:ui';
import 'package:get/get.dart' as getX;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/utils/widgets/common_footer_side.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controller/login_controller/login_controller.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final LoginController loginController = Get.put(LoginController());
  final ScrollController _scrollController = ScrollController();
  int? cardIndex;

  @override
  void initState() {
    loginController.passwordVisible.value = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
       if (Get.arguments != null && Get.arguments is Map) {
          cardIndex = Get.arguments['cardIndex'];
          debugPrint('Received cardIndex: $cardIndex');
        }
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

  /// toDo : Remember code
  // Future<void> initializeState() async {
  //   SharedPreferences preferences = await SharedPreferences.getInstance();
  //   loginController.emailController.text = preferences.getString("RememberEmail") ?? '';
  //   loginController.passwordController.text = preferences.getString("RememberPassword") ?? '';
  //   // Check if the email and password are stored and set `isCheck`
  //   if (preferences.getString("RememberEmail") != null &&
  //       preferences.getString("RememberPassword") != null) {
  //     loginController.isCheck.value = true;
  //   }
  //
  //   // emailController.text = "lalit.p@shaeryldatatech.com";
  //   // passwordController.text = "Lalit@123#";
  // }

  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        //  return false; // Prevent back navigation
        SharedPreferences preferences = await SharedPreferences.getInstance();
        String token = preferences.getString("token") ?? "";
        if (token.isNotEmpty) {

           String route = preferences.getString("routeName") ?? "";
           printMyLog("route 2=====>Siya Ram $route");
           return false;
        } else {

            String route = preferences.getString("routeName") ?? "";
        final routeJson = preferences.getString('routeName2');
         if (route.isNotEmpty) {
          printMyLog("route 2=====>Siya Ram $route");
          //Get.offAllNamed(route); //pancode 22 sep, uncomment it, if there is abnormal behaviour

          if(route == Pages.routeProductPage){
            if (routeJson != null ) {
          final routeData = jsonDecode(routeJson) as Map<String, dynamic>;
          if (routeData['route'] == 'ProductPageMobileRegister') {
            final params = routeData['parameters'] as Map<String, dynamic>;
             // Check if the user is logged out

           if (!mounted) return false;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ProductPageMobileRegister(
                   id: params['id'],
              assetId: params['assetId'],
              endTime: params['endTime'],
              auctionId: params['auctionId'],
              currentLotNumber: params['currentLotNumber'],
              status: params['status'],
                ),
              ),
            );
          }
         }
          }
        }
        return true; // Allow the back navigation
        }

      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        key: _scaffoldKey,
        appBar: CommonAppBar1(
          scaffoldKey: _scaffoldKey,
          scrollController: _scrollController,
          // colorCheck: false,
        ),
        drawer: Drawer(
          width: double.infinity,
          backgroundColor: black131313,
          child: const DrawerOpen(),
        ),
        body: Form(
          key: formKey,
          child: SingleChildScrollView(
            controller: _scrollController,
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
                        getCustomText(StringFile.signIn, 40.sp, backgroundColor, font: 'IvyPrestoHeadline'),
                        verSpace(10.h),
                        CommonTextFieldClass(
                          controller: loginController.emailController,
                          hintText: StringFile.emailAddressHintText,
                          obscureText: false,
                          validator: (value) => getEmailValidation(value),
                          keyboardType: TextInputType.emailAddress,
                          errorTextColorCheck: true,
                        ),
                        verSpace(10.h),
                        CommonTextFieldClass(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password is required';
                            }
                            return null;
                          },
                          controller: loginController.passwordController,
                          hintText: StringFile.passwordHintText1,
                          suffixIcon: IconButton(
                            icon: Icon(
                              loginController.passwordVisible.value ? Icons.visibility_off : Icons.visibility,
                              color: backgroundColor,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(
                                () {
                                  loginController.passwordVisible.value = !loginController.passwordVisible.value;
                                },
                              );
                            },
                          ),
                          obscureText: loginController.passwordVisible.value,
                        errorTextColorCheck: true,
                        ),
                        verSpace(40.h),
                        CustomAppButton(
                          text: StringFile.signIn,
                          color: backgroundColor,
                          textColor: black131313,
                          buttonTapped: () {
                            printMyLog("loginData");
                            if (formKey.currentState?.validate() ?? false) {
                              loginController.loginApi(context, fromSignUp: Get.previousRoute == Pages.routeSignUpStep1);
                            }
                          },
                        ),
                        verSpace(30.h),
                        StreamBuilder(
                            stream: loginController.isCheck.stream,
                            builder: (context, snapshot) {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  InkWell(
                                    splashColor: Colors.transparent,
                                    onTap: () async {
                                      /// toDo : Remember code
                                      loginController.isCheck.value = !loginController.isCheck.value;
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
                                        child: loginController.isCheck.value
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
                                  horSpace(10),
                                  getCustomText(
                                    StringFile.rememberMe,
                                    14.sp,
                                    whiteColor,
                                  ),
                                ],
                              );
                            }),
                        verSpace(40.h),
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
                                // Get.to(TextFieldValidatorExample());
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
      ),
    );
  }
}
