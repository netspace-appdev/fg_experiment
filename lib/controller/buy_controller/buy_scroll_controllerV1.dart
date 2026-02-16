import 'package:get/get.dart';
import 'package:flutter/material.dart';

class BuyScrollControllerV1 extends GetxController {
  final scrollController2 = ScrollController();
  var isAtTop = true.obs;

  @override
  void onInit() {
    super.onInit();

    scrollController2.addListener(() {
      // if scrolled all the way to bottom
      if (scrollController2.position.pixels >=
          scrollController2.position.maxScrollExtent) {
        isAtTop.value = false;
      }
      // if scrolled all the way to top
      else if (scrollController2.position.pixels <=
          scrollController2.position.minScrollExtent) {
        isAtTop.value = true;
      }
    });
  }

  @override
  void onClose() {
    scrollController2.dispose();
    super.onClose();
  }
}