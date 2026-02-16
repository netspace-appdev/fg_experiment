import 'package:get/get.dart';
import 'package:shaerylproject/controller/auction_controller/auction_mobile_controller.dart';
import '../controller/events_controller/events_controller.dart';
import '../controller/home_controller/home_controller.dart';
import '../controller/login_controller/login_controller.dart';


import '../controller/sign_up_controller/sign_up_controller.dart';
import '../model/auction_by_status_list_data_model/auction_by_status_list_data_model.dart';

class RootBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<LoginController>(LoginController(), permanent: true);
    Get.put<SignUpController>(SignUpController(), permanent: true);
    // Get.put<GetMuseumController>(GetMuseumController(), permanent: true);
    Get.put<AuctionByStatusListDataModel>(AuctionByStatusListDataModel(), permanent: true);
    // Get.put<MuseumDetailController>(MuseumDetailController(), permanent: true);
   // Get.put<HomePageController>(HomePageController(), permanent: true);
    // Get.put<BuyNowPageController>(BuyNowPageController(), permanent: true);
    Get.put<EventsController>(EventsController(), permanent: true);
    Get.put<AuctionController>(AuctionController(), permanent: true);

  }
}
