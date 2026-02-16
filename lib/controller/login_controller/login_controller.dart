import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/constants/constants.dart';

import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;

import '../../api_service/api_call.dart';
import '../../utils/theme_data/color_util.dart';
import '../buy_controller/buy_controller_v1.dart';
import '../buy_controller/buy_now_details_controller_v1.dart';

class LoginController extends GetxController {
  static LoginController get to => Get.find();

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  RxBool passwordVisible = false.obs;
  RxBool isCheck = false.obs;

  BuyNowDetailsControllerV1  buyNowDetailsControllerV1 =Get.find();
  BuyNowControllerV1  buyNowControllerV1 =Get.find();


  getEmailValidation(value) {
    bool emailValid = RegExp("^[a-zA-Z0-9.!#\$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*\$").hasMatch(value ?? "");
    if (value?.isEmpty ?? false) {
      return "Email must be required";
    } else if (!emailValid) {
      return "Please enter valid email";
    }
    return null;
  }

  getData(BuildContext context, {bool fromMain = false}) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    printMyLog("userId==$userID");

    if (userID.isEmpty) {
      return;
    }

    update();
  }

  Future<bool> isTokenExpired() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? tokenIssueTimeString = preferences.getString("tokenIssueTime");

    if (tokenIssueTimeString != null) {
      DateTime tokenIssueTime = DateTime.parse(tokenIssueTimeString);
      // Check if 24 hours have passed since the token was issued
      return DateTime.now().difference(tokenIssueTime).inHours >= 24;
    }
    return true; // Treat as expired if token issue time is missing
  }

  //---------------------api call---------------------------
  Future<void> loginApi(BuildContext context, {required bool fromSignUp}) async {
     SharedPreferences preferences = await SharedPreferences.getInstance();
     String route = preferences.getString("routeName") ?? "";
     final routeJson = preferences.getString('routeName2');
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
              child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ));
        });
    var uri = "$baseUri/user/signin";
    var response = await http.post(Uri.parse(uri), headers: {
      "Accept": "application/json"
    }, body: {
      "email": emailController.text,
      "password": passwordController.text,
    });

    printMyLog("loginStatusCode=====${response.statusCode}");
    printMyLog("body=====${response.body}");
    printMyLog("uri=====>$uri");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      printMyLog("login=====${response.body}");

      Navigator.of(context).pop();
      // SharedPreferences preferences = await SharedPreferences.getInstance();
       
      await preferences.setString("token", data["data"]["accessToken"].toString());
      await preferences.setString("tokenIssueTime", DateTime.now().toIso8601String()); // Fixed key name

      printMyLog("AKJ===1");
      getX.Get.snackbar(
        "successfully",
        data['message'],
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        backgroundColor: whiteColor,
        colorText: black131313,
      );
      // bool navigateToHome = Get.currentRoute == Pages.routeSignUpStep1;

      userID(
        data["data"]["id"].toString(),
        data["data"]["accessToken"].toString(),
        data["data"]["userName"].toString(),
        data["data"]["email"].toString(),
        data["data"]["firstName"].toString(),
        data["data"]["phone"].toString(),
      );

      printMyLog("route 1=====> Siya Ram$route");
      printMyLog("routeJson=====> Siya Ram$route");
      if (fromSignUp) {
        Get.offAllNamed(Pages.routeHomev1); // Clear the stack and go to home
      } else {
        if (route.isNotEmpty) {
      
          Get.offAllNamed(route); //uncomment it, 17 june
          debugPrint("route 2=====> Siya Ram$route");
          if(route == Pages.routeProductPage){
            if (routeJson != null ) {
            
          final routeData = jsonDecode(routeJson) as Map<String, dynamic>;
          
          if (routeData['route'] == 'ProductPageMobileRegister') {
            final params = routeData['parameters'] as Map<String, dynamic>;
            //@214
            final SharedPreferences prefs = await SharedPreferences.getInstance();
            Map<String, dynamic> newRouteData = {
              'route': 'ProductPageMobileRegister',
              'parameters': {
                'id': params['id'],
                'assetId': params['assetId'],
                'endTime': params['endTime'],
                'auctionId': params['auctionId'],
                'currentLotNumber': params['currentLotNumber'],
                'status': params['status'],
              }
            };
            await prefs.setString('routeName', Pages.routeProductPage);
            await prefs.setString('routeName2', jsonEncode(newRouteData));
            //@214 End

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ProductPageMobileRegister(
                    key: UniqueKey(),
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
          //commented on 2 sep
          /*if(route == Pages.routeBuyNowDetail){
            print("I am here--->");
            String id = preferences.getString("id_buy_detail") ?? "";

            final BuyNowPageController buyNowPageController = Get.find();
            Get.offAllNamed(Pages.routeBuyPage);
            Get.to(BuyNowDetailScreen(
              id: id, //index changed
              category: selectedCategoryId,
              sortBy: buyNowPageController.sortByString.value,
              orderBy: buyNowPageController.orderByString.value,
              minPrice: buyNowPageController.minPriceController.text,
              maxPrice: buyNowPageController.maxPriceController.text,
              from: buyNowPageController.formattedStartDate.value,
              to: buyNowPageController.formattedEndDate.value,
              brand: buyNowPageController.isSearchingController.text,
              buyType: buyNowPageController.selectedBuyNow1.value,
            ));
          }*/

          if(route == Pages.routeBuyNowDetailsScreenV1){
            print("I am here--->${route}");
            String id = preferences.getString("id_buy_detail") ?? "";

           // final BuyNowPageController buyNowPageController = Get.find();
            Get.offAllNamed(Pages.routeBuyScreenV1);
            buyNowDetailsControllerV1.fromWhere.value = "buy";
            Get.toNamed(Pages.routeBuyNowDetailsScreenV1, arguments: {
              "index":0,
              "id": id,
            });
          }
           if(route == Pages.routeBuyNowDetail){debugPrint("route 2=====> Siya Ram$route");
            if (routeJson != null ) {
            
          final routeData = jsonDecode(routeJson) as Map<String, dynamic>;
          
          if (routeData['route'] == 'BuyNowDetailScreen') {
            final params = routeData['parameters'] as Map<String, dynamic>;
          

            /* Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => BuyNowDetailScreen(
                    key: UniqueKey(),
                    id: params['id'],
                    // category: params['category'],
                    category: List<int>.from(params['category']), 
                    sortBy: params['sortBy'],
                    orderBy: params['orderBy'],
                    minPrice: params['minPrice'],
                    maxPrice: params['maxPrice'],
                    from: params['from'],
                    to: params['to'],
                    brand: params['brand'],
                    buyType: params['buyType'],
                    status: params['status'],
                  ),
                ),
              );*/
            Get.off(Pages.routeBuyNowDetailsScreenV1, arguments: {
              "index":0,
              "id":  params['id'],
            });
          }
         }
          }
        } 

        else {printMyLog("route 0=====>Siya Ram $route");
          // If no previous screen, go to the default home page
          Get.offAllNamed(Pages.routeHomev1);
        }
        
      }
    } else {
      printMyLog("AKJ===2");
      Navigator.of(context).pop();
      final data = json.decode(response.body);
      getX.Get.snackbar(
        "Error",
        data['error']["message"],
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        backgroundColor: whiteColor,
        colorText: black131313,
      );
      printMyLog("AKJ===3");
    }
  }

  void userID(
    String id,
    String token,
    String userName,
    String email,
    String firstName,
    String phone,
  ) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString("UserID", id);
    await preferences.setString("userName", userName);
    await preferences.setString("email", email);
    await preferences.setString("firstName", firstName);
    await preferences.setString("phone", phone);

    String userID = preferences.getString("UserID") ?? '';
    String saveUserName = preferences.getString("userName") ?? '';
    String savePhone = preferences.getString("phone") ?? '';

    printMyLog("g===$userID");
    printMyLog("g===$saveUserName");
    printMyLog("g===$savePhone");
  }
}
