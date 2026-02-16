import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import '../../utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';

class ServicesControllerV1 extends GetxController {

  final scrollController = ScrollController();
  var isAtTop = true.obs;

  void scrollToTop() {
    final distance = scrollController.position.pixels;
    final duration = _getDuration(distance);

    scrollController.animateTo(
      0,
      duration: duration,
      curve: Curves.easeInOutCubic, // smoother curve
    );
    isAtTop.value = true;
  }

  void scrollToBottom() {
    final distance = scrollController.position.maxScrollExtent -
        scrollController.position.pixels;
    final duration = _getDuration(distance);

    scrollController.animateTo(
      scrollController.position.maxScrollExtent,
      duration: duration,
      curve: Curves.easeInOutCubic,
    );
    isAtTop.value = false;
  }

  /// Dynamically adjust scroll duration based on distance
  Duration _getDuration(double distance) {
    // 300ms for short scroll, up to 1200ms for long scroll
    final ms = (distance / 800 * 600).clamp(300, 1200);
    return Duration(milliseconds: ms.toInt());
  }
  List<Map<String, dynamic>> howToSellList = [
    {
      "text": StringFile.authentication,
      "text1": StringFile.trustedExpert1,
      "text2": StringFile.everySingleTimepiece,
    },
    {
      "text": StringFile.describingATimepiece,
      "text1": StringFile.understanding,
      "text2": StringFile.asWeExamine,
    },
  ];

  List<String> duringList = [
    StringFile.brandAndModel,
    StringFile.conditionOfEach,
    StringFile.rarity,
    StringFile.quality,
    StringFile.grade,
    StringFile.age,
    StringFile.provenance,
    StringFile.comparable,
  ];

  List<Map<String, dynamic>> ourServiceSupportList = [
    {
      // "image": AppImages.shippingImage,
      "image": AppImages.serviceImage,
      "text": StringFile.shipping,
      "text1": StringFile.securingShipment,
      "text2": StringFile.from,
    },
    {
      // "image": AppImages.insuranceImage,
      "image": AppImages.insuranceImage1,
      "text": StringFile.insurance,
      "text1": StringFile.fullInsurance,
      "text2": StringFile.weProvideWatchInsurance,
    },
    {
      // "image": AppImages.vaultStorageImage,
      "image": AppImages.serviceImage1,
      "text": StringFile.vaultStorage,
      "text1": StringFile.highestStandard,
      "text2": StringFile.yourValued,
    },
    {
      // "image": AppImages.netImage,
      "image": AppImages.serviceImage2,
      "text": StringFile.net,
      "text1": StringFile.uniqueDigital,
      "text2": StringFile.nonFungible,
    },
  ];

  List<Map<String, dynamic>> bespokeServicesList = [
    {
      "text": StringFile.legacyPlanning,
      "text1": StringFile.smoothTransferOfOwnership,
      "text2": StringFile.fractionaisation,
      "text3": StringFile.weCollaborate,
    },
    {
      "text": StringFile.curationAndAdvisory,
      "text1": StringFile.empoweredDecisionMaking,
      "text2": StringFile.asWeExamine,
      "text3": '',
    },
    {
      "text": StringFile.collectionManagement,
      "text1": StringFile.easeOfManagingYourCollection,
      "text2": StringFile.weOfferEndToEnd,
      "text3": StringFile.withADedicated,
    },
  ];

  List serviceList = [
    StringFile.howToBuy,
    StringFile.howToSell,
    StringFile.postSaleServices,
    StringFile.bespokeServices,
  ];

  RxInt selectIndex = 0.obs;
 /* GlobalKey howToBuyGlobalKey = GlobalKey();
  GlobalKey howToSellGlobalKey = GlobalKey();
  GlobalKey postSaleServiceGlobalKey = GlobalKey();
  GlobalKey bespokeServiceGlobalKey = GlobalKey();
  void scrollToTabPosition(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }*/


///nw code
  var isUpdatingFromTap = false; // to prevent conflict


  // Global keys for your sections
  final howToBuyGlobalKey = GlobalKey();
  final howToSellGlobalKey = GlobalKey();
  final postSaleServiceGlobalKey = GlobalKey();
  final bespokeServiceGlobalKey = GlobalKey();

  List<GlobalKey> get sectionKeys => [
    howToBuyGlobalKey,
    howToSellGlobalKey,
    postSaleServiceGlobalKey,
    bespokeServiceGlobalKey,
  ];

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_updateSelectedIndex);
  }

  void _updateSelectedIndex() {
    if (isUpdatingFromTap) return;

    for (int i = 0; i < sectionKeys.length; i++) {
      final key = sectionKeys[i];
      final context = key.currentContext;
      if (context != null) {
        final renderBox = context.findRenderObject() as RenderBox;
        final position = renderBox.localToGlobal(Offset.zero);

        if (position.dy >= 0 &&
            position.dy < Get.height) { // within screen height
          if (selectIndex.value != i) {
            selectIndex.value = i;
            print('Updated index on scroll = $i');
          }
          break;
        }
      }
    }
  }

  void scrollToTabPosition(GlobalKey key, int index) {
    final ctx = key.currentContext;
    if (ctx != null) {
      isUpdatingFromTap = true;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
      selectIndex.value = index;

      Future.delayed(const Duration(milliseconds: 600), () {
        isUpdatingFromTap = false;
      });
    }
  }

  @override
  void onClose() {
    scrollController.removeListener(_updateSelectedIndex); // ✅ remove listener
    scrollController.dispose();
    super.onClose();
  }
}
