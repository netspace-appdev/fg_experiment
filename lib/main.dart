import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:motion/motion.dart';
import 'package:shaerylproject/api_service/root_binding.dart';
import 'package:shaerylproject/controller/home_controller/home_page_controller_v1.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/widgets/app_scroll_behavior.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:flutter/services.dart';
import 'package:toastification/toastification.dart';
import 'package:flutter/foundation.dart';
import 'package:shaerylproject/controller/login_controller/login_controller_v1.dart';
import 'package:shaerylproject/controller/profile_controller/profile_controller.dart';
import 'package:shaerylproject/controller/product_controller/product_controller_v1.dart';
import 'package:shaerylproject/controller/product_controller/product_controller.dart';
import 'package:shaerylproject/controller/auction_controller/auction_mobile_controller.dart';
import '../../controller/home_controller/home_controller.dart';

import 'controller/buy_controller/buy_controller_v1.dart';
import 'controller/buy_controller/buy_now_details_controller_v1.dart';
import 'controller/drawer_controller_v1/drawer_controller_v1.dart';
import 'controller/museum_controller/museum_controller_v1.dart';

Future<void> main() async {
  //WidgetsFlutterBinding.ensureInitialized();
  // SystemChrome.setPreferredOrientations([
  //   DeviceOrientation.portraitUp,
  // ]);

  // await ScreenUtil.ensureScreenSize();
  // await Motion.instance.initialize();
  // Motion.instance.setUpdateInterval(60.fps);
 
  // runApp(const MyApp());
  
    // Wrap everything inside runZonedGuarded
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    await ScreenUtil.ensureScreenSize();

    // await Motion.instance.initialize();
    // Motion.instance.setUpdateInterval(60.fps);
  

    // ✅ Initialize your controller here so it's available globally
    Get.put(BuyNowControllerV1(), permanent: true);
    Get.put(BuyNowDetailsControllerV1(), permanent: true);

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
  }; 
  
  // Register singleton instance
  Get.put(LoginControllerV1(), permanent: true);
  Get.put(MyProfileController(), permanent: true);
  Get.put(ProductControllerV1(), permanent: true); // Singleton controller for asset management
  Get.put(ProductController(), permanent: true);
  Get.put(AuctionController(), permanent: true);
  Get.put(HomePageControllerV1(), permanent: true);
  Get.put(DrawerControllerV1(), permanent: true);
  //Get.put(HomePageController(), permanent: true);
  
    runApp(const MyApp());
  }, (error, stackTrace) {
    // Handle uncaught errors here
    debugPrint('Uncaught error: $error');
    debugPrint('Stack trace: $stackTrace');
    // You could also log this to a service like Firebase Crashlytics
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    switch (state) {
      case AppLifecycleState.paused:
        // App is going to background
        break;
      case AppLifecycleState.resumed:
        // App is coming to foreground
        break;
      case AppLifecycleState.detached:
        // App is being terminated
        // Clean up all asset data from singleton controller
        final productController = Get.find<ProductControllerV1>();
        productController.clearAllAssetData();
        break;
      case AppLifecycleState.inactive:
        // App is inactive
        break;
      case AppLifecycleState.hidden:
        // App is hidden
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: EdgeInsets.zero,
        viewInsets: EdgeInsets.zero,
        viewPadding: EdgeInsets.zero,
      ),
      child: ToastificationWrapper(
        child: GetMaterialApp(
          initialBinding: RootBinding(),
          scrollBehavior: AppScrollBehavior(),
          debugShowCheckedModeBanner: false,
          title: 'FutureGrail',
          initialRoute: Pages.initRoute,
          getPages: Pages.appRoutes,
        ),
      ),
    );
  }
}
