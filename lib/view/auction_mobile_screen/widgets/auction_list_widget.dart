import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controller/auction_controller/auction_controller_v1.dart';

class AuctionListWidget extends StatelessWidget {
  const AuctionListWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuctionControllerV1>();
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.auctions.isEmpty) {
        return const Center(child: Text('No auctions found.'));
      }
      return ListView.builder(
        itemCount: controller.auctions.length,
        itemBuilder: (context, i) {
          final auction = controller.auctions[i];
          return ListTile(
            title: Text(auction['title']),
            subtitle: Text(auction['desc']),
            trailing: Text(auction['status']),
          );
        },
      );
    });
  }
}