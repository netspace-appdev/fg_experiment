import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/bindings_interface.dart';
import 'package:shaerylproject/controller/events_controller/event_controller_v1.dart';

import '../museum_controller/museum_controller_v1.dart';

class EventBindingV1 extends Bindings {
  @override
  void dependencies() {
    Get.put(EventControllerV1());
  }
}