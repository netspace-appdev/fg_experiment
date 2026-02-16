import 'dart:convert';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart' as getX;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:http/http.dart' as http;
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:toastification/toastification.dart';

class ForgotPasswordController extends GetxController {
  static ForgotPasswordController get to => Get.find();

  TextEditingController emailController = TextEditingController();

  Future<void> forgotPasswordApi(BuildContext context) async {
    showDialog(
        context: context,
        builder: (context) {
          return Center(
              child: CircularProgressIndicator(
            color: colorBlue,
            strokeWidth: 2,
          ));
        });
    var uri = "$baseUri/user/forgotPassword";
    var response = await http.post(Uri.parse(uri), headers: {
      "Accept": "application/json"
    }, body: {
      "email": emailController.text,
    });
    printMyLog('uri====>$uri');
    printMyLog("statusCode=====${response.statusCode}");
    printMyLog("body=====${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      printMyLog("login=====${response.body}");
      Navigator.of(context).pop();
      Get.toNamed(Pages.routeLoginPage);
      emailController.clear();
      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.flatColored,
        // title: const Text(''),
        description: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text("${data['message']}"),
        ),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.topLeft,
        borderSide: const BorderSide(color: Colors.green, width: 2),
        foregroundColor: mediumGray,
        backgroundColor: whiteColor,
        progressBarTheme: ProgressIndicatorThemeData(color: Colors.green, linearMinHeight: 4.h),
        icon: const Icon(
          Icons.check_circle,
          color: Colors.green,
        ),
      );
    } else {
      printMyLog("AKJ===2");
      Navigator.of(context).pop();
      final data = json.decode(response.body);
      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.flatColored,
        // title: const Text('Error'),
        description: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text("${data['error']["message"]}"),
        ),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.topLeft,
        borderSide: const BorderSide(color: Colors.orange, width: 2),
        foregroundColor: mediumGray,
        backgroundColor: whiteColor,
        progressBarTheme: ProgressIndicatorThemeData(color: Colors.orange, linearMinHeight: 4.h),
        icon: const Icon(
          Icons.warning_rounded,
          color: Colors.orange,
        ),
      );
      printMyLog("AKJ===3");
    }
  }
}
