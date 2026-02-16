import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/controller/home_controller/home_page_controller_v1.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/custom_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return _SplashScreen();
  }
}

class _SplashScreen extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    try {
      Future.delayed(const Duration(milliseconds: 500), () {
        _navigateToHome();
      });
    } catch (e) {
      printMyLog("$e");
    }
  }

  _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 3), () {});
  // Get.toNamed(Pages.routeHome);

    ///pancode
    await precacheImage(AssetImage(AppImages.homePageBanner), Get.context!);
    final HomePageControllerV1 homePageControllerV1 =Get.find();
    homePageControllerV1.loadMoreCombined();
    homePageControllerV1.getHomeCaraousalsData();

    homePageControllerV1.brandPublicListDataApi();
   Get.toNamed(Pages.routeHomev1);

  }

  setNotification(String userId) async {
    printMyLog("result343434====");

    await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  Widget build(BuildContext context) {
    initializeScreenUtil(context);
    return Scaffold(
      appBar: getTransparentSafeArea(),
      body: Center(
        child: SvgPicture.asset(
          AppImages.appLogo,
          height: 50.h,
          width: 150.w,
        ),
      ),
    );
  }
}
