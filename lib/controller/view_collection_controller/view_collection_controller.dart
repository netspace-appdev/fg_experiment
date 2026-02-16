import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/model/view_collection_model/view_collection_model.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;
import 'package:toastification/toastification.dart';
import '../../model/brand_count_model/brand_count_model.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/widgets/custom_widgets.dart';

class ViewCollectionController extends GetxController {
  static ViewCollectionController get to => Get.find();

  RxBool isActive = false.obs;
  RxBool isLoading = false.obs;
  Rx<BrandCountModel> brandCountModel = BrandCountModel().obs;

  TextEditingController assetNameController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController skuNumberController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController nameController1 = TextEditingController();
  TextEditingController enquiryDescriptionController = TextEditingController();

  String formatBidAmount(String? bidAmount) {
    // Check if the bidAmount is null or empty
    if (bidAmount == null || bidAmount.isEmpty) {
      return 'On Request';
    }

    double amount = double.tryParse(bidAmount) ?? 0.0;

    // Return "On Request" if amount is 0 (indicating a null or invalid amount)
    if (amount == 0.0) {
      return 'On Request';
    }

    NumberFormat formatter = NumberFormat('#,###');

    return '\$${formatter.format(amount)}';
  }

  Future<void> brandCountData(String? brandName) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    try {
      var response = await http.get(
        Uri.parse("$baseUri/assets/$brandName/brand-count"),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("1.url===>$baseUri/assets/$brandName/brand-count");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null) {
          brandCountModel.value = BrandCountModel.fromJson(data);
          isLoading.value = false;
        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (brandCountModel.value.data != null) {
      printMyLog("count first type ====> ${brandCountModel.value.data?.allAssetCount?.first.type}");
    } else {
      printMyLog("count model or data is null or empty");
    }
  }

  Rx<ViewCollectionModel> viewCollectionModel = ViewCollectionModel().obs;

  Future<void> viewCollectionData(String? brandName, String? type) async {
    // Check if brandName is null
    isActive.value = true;
    if (brandName == null) {
      printMyLog('Brand name is null. Cannot proceed with the API call.');
      return;
    }
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    try {
      final url = "$baseUri/assets/${Uri.encodeComponent(brandName)}/allAssets?page=1&items=1000&filter=${jsonEncode(
        {
          "type": type,
        },
      )}";

      var response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("2.url===>$url");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null && data['data']["assetList"] != null) {
          viewCollectionModel.value = ViewCollectionModel.fromJson(data);
          isActive.value = false;
        } else {
          printMyLog("Response data structure is unexpected.");
        }
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (viewCollectionModel.value.data?.assetList != null && viewCollectionModel.value.data!.assetList!.isNotEmpty) {
      printMyLog("ViewCollection first data ====> ${viewCollectionModel.value.data!.assetList!.first.id}");
      printMyLog("isFavorite ====> ${viewCollectionModel.value.data?.assetList?.first.isFavorite}");
    } else {
      printMyLog("ViewCollection model or data is null or empty");
    }
  }

  Future<void> postEnquiryCall(BuildContext context, String? assetId, String? brandName, String? type) async {
    // Show loading dialog
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xff4285F4),
              strokeWidth: 1.5,
            ),
          );
        });
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    printMyLog("Token from SharedPreferences: $token");
    var body = {
      "assetName": assetNameController.text.toString(),
      "price": priceController.text,
      "userName": userNameController.text.toString(),
      "name": nameController1.text.toString(),
      "description": enquiryDescriptionController.text.toString(),
    };
    if (skuNumberController.text.isNotEmpty) {
      body["sku"] = skuNumberController.text.toString();
    }
    printMyLog("Request Body: $body");
    try {
      var response = await http.post(
        Uri.parse("$baseUri/user/enquiry/asset/$assetId"),
        headers: {
          'Authorization': 'Bearer $token',
        },
        body: body,
      );

      printMyLog("statusCode=====${response.statusCode}");
      printMyLog("enquiryUrl=====${"$baseUri/user/enquiry/asset/$assetId"}");
      printMyLog("body=====${response.body}");

      // Close the loading dialog
      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        printMyLog("object=====>${data["message"]}");
        printMyLog("enquiry=====${response.body}");
        Navigator.of(context).pop();
        await viewCollectionData(brandName, type);
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Success'),
          description: Text('${data["message"]}'),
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
        // Handle error response
        final data = json.decode(response.body);
        printMyLog("=====1");
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Error'),
          description: Text('${data["error"]["message"]}'),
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
      }
    } catch (e) {
      printMyLog("=====2");
      // Close the dialog in case of an error
      Navigator.of(context).pop();
      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.flatColored,
        title: const Text('Error'),
        description: const Text('Something went wrong!'),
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
    }
  }

  Future<void> favoriteApi(String? assetId, BuildContext context, String? brandName, String? type) async {
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
              child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ));
        });
    SharedPreferences preferences = await SharedPreferences.getInstance();
    var response = await http.post(Uri.parse("$baseUri/favorite"), headers: {
      "Accept": "application/json",
      'Authorization': 'Bearer ${preferences.getString("token")}',
    }, body: {
      "assetId": assetId
    });

    printMyLog("isFavoriteStatusCode=====${response.statusCode}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      printMyLog("response=====${response.body}");
      await viewCollectionData(brandName, type);
      printMyLog('value====>${data['data']['isFavorite']}');
      Navigator.of(context).pop();
      printMyLog("AKJ===1");
      showCustomToast(
        title: 'Success',
        description: '${data["message"]}',
        type: ToastificationType.success,
        borderColor: greenColor,
        progressColor: greenColor,
        icon: Icons.check_circle,
      );
      // Update favoriteData based on the API response
      // Save the favorite status to SharedPreferences
    } else {
      Navigator.of(context).pop();
      final data = json.decode(response.body);
      String errorMessage = data['error']["message"] ?? "Unknown error";

      printMyLog("AKJ===2");
      printMyLog("AKJ===3 $errorMessage");

      getX.Get.snackbar(
        "Error",
        errorMessage,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: black131313,
        backgroundColor: whiteColor,
      );

      // Navigate to the login page if the token is invalid
      if (errorMessage == "Invalid token!") {
        Get.toNamed(Pages.routeLoginPage);
      }
    }
  }
}
