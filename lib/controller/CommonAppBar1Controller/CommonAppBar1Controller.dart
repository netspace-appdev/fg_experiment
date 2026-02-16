import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/controller/home_controller/home_page_controller_v1.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../routes/navigation_routes.dart';

class CommonAppBar1Controller extends GetxController {
  final HomePageControllerV1 homePageControllerV1=Get.find();
  final ScrollController scrollController;
  CommonAppBar1Controller({required this.scrollController});

  var isActive = true.obs;
  var token = RxnString();
  var isAppBarVisible = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to scroll changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.addListener(_scrollListener);
      }
    });
    _initializeState();
  }

  @override
  void onClose() {
    scrollController.removeListener(_scrollListener);
    super.onClose();
  }

  void _scrollListener() {
    if (scrollController.hasClients) {
      if (scrollController.offset > 10) {
        isAppBarVisible.value = true;
      } else {
        isAppBarVisible.value = false;
      }
    }
  }

  Future<void> _initializeState() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    token.value = preferences.getString("token");

    if (token.value == null) {
      isActive.value = false;
    } else {
      isActive.value = false; // (your original logic sets false anyway)
    }
  }

  Future<void> handleButtonTap(BuildContext context) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    token.value = preferences.getString("token") ?? '';

    if (token.value!.isEmpty ||
        userID.isEmpty ||
        await homePageControllerV1.isTokenExpired()) {
      Get.toNamed(Pages.routeLoginPage);
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) => Dialog(
          alignment: Alignment.topRight,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          backgroundColor: Colors.white,
          insetPadding:
          EdgeInsets.only(left: 210, right: 10, top: 60), // adjust for your use
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    Get.back();
                    Get.toNamed(Pages.routeMyProfile);
                  },
                  child: const Text('MyProfile',
                      style: TextStyle(fontSize: 16, color: Colors.black)),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    Get.back();
                    Get.toNamed(Pages.routeMyDashboard);
                  },
                  child: const Text('MyDashboard',
                      style: TextStyle(fontSize: 16, color: Colors.black)),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    homePageControllerV1.logoutApi();
                  },
                  child: const Text('Logout',
                      style: TextStyle(fontSize: 16, color: Colors.black)),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
}
