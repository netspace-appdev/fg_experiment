import 'package:get/get.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';

class AuctionOpenClassControllerV1 extends GetxController {
  // FAQ selection state
  List<RxBool>? selectFaq;
  
  // FAQ data list
  List<Map<String, dynamic>> fAQsAuctionBiddingList = [
    {
      "title": StringFile.beforeTheAuction,
    },
    {
      "title": StringFile.duringTheAuction,
    },
    {
      "title": StringFile.afterTheAuction,
    }
  ];

  @override
  void onInit() {
    super.onInit();
    // Initialize FAQ selection state
    selectFaq = List.generate(
      fAQsAuctionBiddingList.length,
      (index) => false.obs,
    );
  }

  // Toggle FAQ selection
  void toggleFaqSelection(int index) {
    bool isSelected = selectFaq![index].value;
    for (var i = 0; i < fAQsAuctionBiddingList.length; i++) {
      selectFaq![i].value = false;
    }
    selectFaq![index].value = !isSelected;
    update();
  }

  // Get FAQ content based on index
  String getFaqContent(int index) {
    switch (index) {
      case 0:
        return StringFile.beForeTheAuction;
      case 1:
        return StringFile.duringTheAuction1;
      case 2:
        return StringFile.afterTheAuction1;
      default:
        return '';
    }
  }
}
