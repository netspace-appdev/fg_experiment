import 'package:get/get.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';

import '../../utils/app_images/app_images.dart';

class AboutUsController extends GetxController {
  List<Map<String, dynamic>> ourServiceSupportList = [
    {
      "image": AppImages.trust,
      "text": StringFile.trust,
      "text1": StringFile.trustIsOur,
    },
    {
      "image": AppImages.authenticity,
      "text": StringFile.authenticity,
      "text1": StringFile.fromSourcing,
    },
    {
      "image": AppImages.equality,
      "text": StringFile.equality,
      "text1": StringFile.weUnite,
    },
    {
      "image": AppImages.innovation,
      "text": StringFile.innovation,
      "text1": StringFile.weAreAt,
    },
  ];
  RxList<Map<String, dynamic>> visibleList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    visibleList.addAll(aboutUsList1.take(4));
  }

  void loadMoreItems() {
    if (visibleList.length < aboutUsList1.length) {
      int nextIndex = visibleList.length;
      int remainingItems = aboutUsList1.length - nextIndex;
      int itemsToAdd = remainingItems > 4 ? 4 : remainingItems;
      visibleList.addAll(aboutUsList1.sublist(nextIndex, nextIndex + itemsToAdd));
    }
  }

  List<Map<String, dynamic>> aboutUsList1 = [
    {
      'image': AppImages.mrAliNael,
      "text": StringFile.aliNael,
      'text1': StringFile.ceoCoFounder,
      'text2': StringFile.seniorSpecialist,
      'email': StringFile.aliEmailId,
      'number': '+65 90234921',
      'detail': StringFile.aliNaelIs,
    },
    {
      'image': AppImages.arnaudPortrait,
      "text": StringFile.arnaudTellier,
      'text1': StringFile.headOfCuration,
      'text2': StringFile.seniorSpecialist,
      'email': 'arnaud@futuregrail.com',
      'number': '+41 797472020',
      'detail': StringFile.arnaudTellierIsA,
    },
    {
      'image': AppImages.mrMohsinImage,
      "text": StringFile.mohsinRizvi,
      'text1': StringFile.coo,
      'text2': StringFile.seniorSpecialist,
      'email': 'mohsin@futuregrail.com',
      'number': '+65 80890475',
      'detail': StringFile.mohsinRizviIs,
    },
    {
      'image': AppImages.samSeow,
      "text": StringFile.samSeow,
      'text1': '',
      'text2': StringFile.specialist,
      'email': 'Sam@futuregrail.com',
      'number': '+65 88025937',
      'detail': '',
    },
    {
      'image': AppImages.evelyn,
      "text": StringFile.evelynYap,
      'text1': StringFile.operationsManager,
      'text2': '',
      'email': 'evelyn@futuregrail.com',
      'number': '+65 88032217',
      'detail': '',
    },
    {
      'image': AppImages.lee,
      "text": StringFile.leeChai,
      'text1': '',
      'text2': StringFile.generalManager,
      'email': 'Lee.sc@futuregrail.com',
      'number': '+65 88222848',
      'detail': '',
    },
    {
      'image': AppImages.abed,
      "text": StringFile.abdelelahJafar,
      'text1': '',
      'text2': StringFile.masterWatchmaker,
      'email': 'info@futuregrail.com',
      'number': '+65 88032217',
      'detail': '',
    },
  ];
}
