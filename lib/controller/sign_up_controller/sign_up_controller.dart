import 'dart:convert';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:get/get.dart' as getX;
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:toastification/toastification.dart';

import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../login_controller/login_controller.dart';

class SignUpController extends GetxController {
  static SignUpController get to => Get.find();

  final LoginController loginController = Get.put(LoginController());

  GlobalKey signUpPageKey = GlobalKey();
  // final formKey = GlobalKey<FormState>();

  // Define separate form keys for Step 1 and Step 2
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> step2FormKey = GlobalKey<FormState>();

  TextEditingController myFirstNameController = TextEditingController();
  TextEditingController myLastNameController = TextEditingController();
  TextEditingController myUserNameController = TextEditingController();
  TextEditingController shippingAddressController = TextEditingController();
  TextEditingController myMobileNumberController = TextEditingController();
  TextEditingController emailAddressController = TextEditingController();
  TextEditingController signUpPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController verifyCodeController = TextEditingController();

  RxBool isStep2Active = false.obs;

  RxBool passwordVisible = false.obs;
  RxBool confirmPasswordVisible = false.obs;
  RxString dialCode = '+91'.obs;
  RxBool billingAddress = false.obs;
  RxBool isTermsAndConditions = false.obs;

  List passwordValidationTextList = [
    StringFile.passwordValidationText,
    StringFile.passwordValidationText1,
    StringFile.passwordValidationText2,
    StringFile.passwordValidationText3,
    StringFile.passwordValidationText4,
  ];

  var passwordValidationStatusList = [false, false, false, false, false].obs;

  void updateValidationStatus(String password) {
// Update individual validation status based on conditions
    passwordValidationStatusList[0] = password.length >= 8; // At least 8 characters
    passwordValidationStatusList[1] = RegExp(r'^(?=.*?[A-Z])').hasMatch(password); // At least one uppercase letter
    passwordValidationStatusList[2] = RegExp(r'^(?=.*?[a-z])').hasMatch(password); // At least one lowercase letter
    passwordValidationStatusList[3] = RegExp(r'^(?=.*?[!@#\$&*~])').hasMatch(password); // At least one special character
    passwordValidationStatusList[4] = RegExp(r'^(?=.*?[0-9])').hasMatch(password); // At least one number
  }

  //-------------------api call----------
  RxBool isLoading = false.obs;
  Future<void> signUpApiCall(BuildContext context) async {
    if (!step2FormKey.currentState!.validate()) {
      return;
    }
    isLoading.value = true;
    printMyLog('First Name (before API call): ${myFirstNameController.text}');

    try {
      var uri = Uri.parse("$baseUri/user/signup");

      // Create headers
      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
      };

      // Create the body
      Map<String, dynamic> body = {
        "firstName": myFirstNameController.text,
        "lastName": myLastNameController.text,
        "userName": myUserNameController.text,
        "countryCode": dialCode.value.toString(),
        "phone": myMobileNumberController.text,
        "address": shippingAddressController.text,
        "email": emailAddressController.text,
        "password": confirmPasswordController.text,
        "addressDuplicate": billingAddress.value,
      };

      // Log the request for debugging
      printMyLog('Request Body: ${json.encode(body)}');

      final response = await http.post(
        uri,
        headers: headers, // Include headers
        body: json.encode(body),
      );
      printMyLog("uri: $uri");
      printMyLog("Response: ${response.body}");
      if (response.statusCode == 200) {
        printMyLog("Response: ${response.body}");
        printMyLog("Response: $uri");
        var data = json.decode(response.body);

        if (data is Map<String, dynamic>) {
          showCustomToast(
            title: 'Success',
            description: "${data['message']}",
            type: ToastificationType.success,
            borderColor: greenColor,
            icon: Icons.check_circle,
            progressColor: greenColor,
          );
          userID(
            emailAddressController.text.toString(),
            confirmPasswordController.text.toString(),
            context,
          );

          printMyLog('UserId: ${data['data']['id']}');
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        var data = json.decode(response.body);
        getX.Get.snackbar(
          "Error",
          data['error']["message"],
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          backgroundColor: whiteColor,
          colorText: black131313,
        );
        printMyLog('Error: ${response.statusCode} - ${response.reasonPhrase}');
        printMyLog('Response Body: ${response.body}'); // Log the error details
      }
    } catch (e) {
      printMyLog('Error: $e');
    } finally {
      isLoading.value = false; // End loading
    }
  }

  void userID(String email, String password, BuildContext context) async {
    // SharedPreferences preferences = await SharedPreferences.getInstance();
    // await preferences.setString("email", email);
    // await preferences.setString("password", password);

    // String saveEmail = preferences.getString("email") ?? '';
    // String savePassword = preferences.getString("password") ?? '';

    // printMyLog("g===$saveEmail");
    // printMyLog("g===$savePassword");
    // Get.toNamed(Pages.routeLoginPage);
    loginController.emailController.text = email;
    loginController.passwordController.text = password;
    showVerificationDialog(context);
    // isStep2Active.value = false;
  }

  void showVerificationDialog(BuildContext context) {
    showDialog(
      context: context,
      // barrierDismissible: false, // Disable dialog dismiss by tapping outside
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              verSpace(30),
              const Text(
                "Verify your email through the\nlink sent to your inbox to Sign In",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  fontFamily: 'IvyPrestoHeadline',
                ),
              ),
              verSpace(15),
              const Text(
                "Don't forget to check your spam folder if you can't find the email!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              verSpace(15),
              SizedBox(
                width: 150.w,
                child: ElevatedButton(
                  onPressed: () {
                    Get.toNamed(Pages.routeLoginPage);
                    isStep2Active.value = false;
                    myFirstNameController.clear();
                    myLastNameController.clear();
                    myUserNameController.clear();
                    // dialCode.value = '';
                    myMobileNumberController.clear();
                    shippingAddressController.clear();
                    emailAddressController.clear();
                    signUpPasswordController.clear();
                    confirmPasswordController.clear();
                    billingAddress.value = false;

                    passwordValidationStatusList.value = [false, false, false, false, false];
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 5.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(0),
                    ),
                    backgroundColor: Colors.black, // Button background color
                  ),
                  child: const Text(
                    'Got It',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white, // Button text color
                    ),
                  ),
                ),
              ),
              verSpace(30),
            ],
          ),
        );
      },
    );
  }

  void clearAllControllers() {
    myFirstNameController.clear();
    myLastNameController.clear();
    myUserNameController.clear();
    shippingAddressController.clear();
    myMobileNumberController.clear();
    emailAddressController.clear();
    signUpPasswordController.clear();
    confirmPasswordController.clear();
    verifyCodeController.clear();
  }
}
