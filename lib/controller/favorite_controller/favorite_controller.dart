// import 'dart:convert';
// import 'package:get/get.dart';
// import 'package:flutter/material.dart';
// import 'package:shaerylproject/utils/constants/constants.dart';
// import 'package:shaerylproject/utils/theme_data/color_util.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:get/get.dart' as getX;
//
// import '../../api_service/api_call.dart';
// import '../../routes/navigation_routes.dart';
// class FavoriteController extends GetxController {
//   static FavoriteController get to => Get.find();
//   RxBool favoriteData = false.obs;
//
//   //------------api call--------
//   Future<void> favoriteApi(String? assetId,BuildContext context) async {
//     showDialog(
//         context: context,
//         builder: (context) {
//           return const Center(
//               child: CircularProgressIndicator(
//                 color: Color(0xff4285F4),
//                 strokeWidth: 1.5,
//               ));
//         });
//     SharedPreferences preferences = await SharedPreferences.getInstance();
//     var response = await http.post(Uri.parse("$baseUri/favorite"), headers: {
//       "Accept": "application/json",
//       'Authorization': 'Bearer ${preferences.getString("token")}',
//     }, body: {
//       "assetId": assetId
//     });
//
//     printMyLog("isFavoriteStatusCode=====${response.statusCode}");
//
//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       printMyLog("response=====${response.body}");
//       printMyLog('value====>${data['data']['isFavorite']}');
//
//       Navigator.of(context).pop();
//       printMyLog("AKJ===1");
//       // Update favoriteData based on the API response
//       favoriteData.value = data['data']['isFavorite'] == true;
//
//       // Save the favorite status to SharedPreferences
//       preferences.setBool('favorite_${widget.assetId}', favoriteData.value);
//     } else {
//       Navigator.of(context).pop();
//       final data = json.decode(response.body);
//       String errorMessage = data['error']["message"] ?? "Unknown error";
//
//       printMyLog("AKJ===2");
//       printMyLog("AKJ===3 $errorMessage");
//
//       getX.Get.snackbar(
//         "Error",
//         errorMessage,
//         margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
//         colorText: black131313,
//         backgroundColor: whiteColor,
//       );
//
//       // Navigate to the login page if the token is invalid
//       if (errorMessage == "Invalid token!") {
//         Get.toNamed(Pages.routeLoginPage);
//       }
//     }
//   }
// }
