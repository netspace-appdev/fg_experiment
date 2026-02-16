import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/controller/museum_controller/museum_controller_v1.dart';
import 'package:shaerylproject/controller/service_controller/service_controller_v1.dart';

class ServiceBindingV1 extends Bindings {
  @override
  void dependencies() {
    Get.put(ServicesControllerV1());
  }
}