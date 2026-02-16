import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/controller/museum_controller/museum_controller_v1.dart';

import 'buy_scroll_controllerV1.dart';

class BuyBindingV1 extends Bindings {
  @override
  void dependencies() {
    Get.put(BuyScrollControllerV1());
  }
}