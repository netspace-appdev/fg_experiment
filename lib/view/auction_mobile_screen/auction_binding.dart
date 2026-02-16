import 'package:get/get.dart';
import '../../controller/auction_controller/auction_controller_v1.dart';

class AuctionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuctionControllerV1>(() => AuctionControllerV1());
  }
} 