import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/state_manager.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import '../../utils/app_images/app_images.dart';

class MediaController extends GetxController {
  static MediaController get to => Get.find();

  RxBool showAll = false.obs;
  List<Map<String, dynamic>> mediaLatestStories = [
    {
      'image': AppImages.latestStoriesImage1,
      "text": StringFile.futureGrailPresents,
      "text1": StringFile.singaporeFutureGrail,
      "date": 'Jul 17, 2024',
    },
    {
      'image': AppImages.latestStoriesImage2,
      "text": StringFile.watchesWorth,
      "text1": StringFile.singaporeFutureGrailA,
      "date": 'Sep 02, 2023',
    },
  ];

  List<Map<String, dynamic>> allStories = [
    {'image': AppImages.allStoriesImage1, "text": StringFile.insideFutureGrail, "text1": StringFile.anUnassuming, "date": 'Jul 2 , 2023', "readMore": '6 Min Read', "url": 'https://www.scmp.com/magazines/style/luxury/article/3226095/inside-futuregrails-new-watch-museum-singapore-how-private-museum-unassuming-warehouse-widening'},
    {'image': AppImages.allStoriesImage2, "text": StringFile.getToKnow, "text1": StringFile.ifYouHad, "date": 'Apr 27, 2023', "readMore": '10 Min Read', "url": 'https://www.tatlerasia.com/style/watches/futuregrail-launches-in-singapore'},
    {'image': AppImages.allStoriesImage3, "text": StringFile.watchInvestment, "text1": StringFile.futureGrailThe, "date": 'July 21, 2022', "readMore": '13 Min Read', "url": 'https://luxuryasiainsider.com/2023/04/26/watch-investment-advisory-firm-futuregrail-opened-in-singapore/'},
    {'image': AppImages.allStoriesImage4, "text": StringFile.singaporeFutureGrailHas, "text1": StringFile.singaporeAbout, "date": 'Apr 29, 2023', "readMore": '11 Min Read', "url": 'https://www.straitstimes.com/life/style/singapore-s-futuregrail-has-watch-museum-vault-for-collectors-is-first-to-offer-fractionalised-bidding-for-fine-timepieces'},
    {'image': AppImages.allStoriesImage5, "text": StringFile.watchInvestmentAdvisory, "text1": StringFile.singaporeFutureGrailAn, "date": 'Apr 18, 2023', "readMore": '11 Min Read', "url": 'https://www.victormagazine.net/watch-investment-advisory-specialists-futuregrail-to-open-in-singapore-in-april-will-hold-worlds-first-online-fractionalised-auction-of-high-horology-watches-and-unveil-watch-museum-of-rare/'},
  ];
}
