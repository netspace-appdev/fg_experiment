import 'dart:convert';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:http/http.dart' as http;
import '../../api_service/api_call.dart';
import '../../model/faq_question_answers_model/faq_question_answers_model.dart';
import '../../utils/constants/constants.dart';

class FaqController extends GetxController {
  RxInt selectedValue = 0.obs;
  RxString faqSelectedValue = 'CONTACT US'.obs;
  List<String> faqList = [
    StringFile.contactUs1,
    StringFile.account,
    StringFile.general.toUpperCase(),
    StringFile.auctionAndBidding,
    StringFile.selling,
    StringFile.privateSales.toUpperCase(),
    StringFile.payment.toUpperCase(),
  ];

  // List<String> faqList2 = [
  //   "Contact Us",
  //   "Account",
  //   "General",
  //   "Auction and Bidding",
  //   "Selling",
  //   "Private Sales",
  //   "Payment",
  // ];

  var faqData = <Map<String, dynamic>>[].obs; // Holds API data
  var filteredQuestions = <Map<String, dynamic>>[].obs;
  var expandedIndices = <int>[].obs; // Tracks expanded questions

  @override
  void onInit() {
    super.onInit();
    fetchFAQData(); // Call the API on initialization
  }

  List<RxBool>? selectContactUs;
  List<RxBool>? selectAccount;
  List<RxBool>? selectGeneral;
  List<RxBool>? selectAuctionAndBidding;
  List<RxBool>? selectSelling;
  List<RxBool>? selectPrivateSales;
  List<RxBool>? selectPayment;

  List<Map<String, dynamic>> contactUsList = [
    {
      "title": StringFile.singaporeOfficeHours,
      "text": StringFile.generalInquiries1,
    },
    {
      "title": StringFile.contactInformation,
      "text": StringFile.contactInformationDetail,
    },
  ];

  List<Map<String, dynamic>> accountList = [
    {
      "title": StringFile.whyCreate,
      "text": StringFile.afterSetting,
    },
    {
      "title": StringFile.whyIsAccount,
      "text": StringFile.toParticipate,
    },
  ];

  List<Map<String, dynamic>> generalList = [
    {
      "title": StringFile.whatCategories,
      "text": StringFile.generalAns1,
    },
    {
      "title": StringFile.whereCan,
      "text": StringFile.generalAns2,
    },
    {
      "title": StringFile.whereCanIFindPast,
      "text": StringFile.generalAns3,
    },
    {
      "title": StringFile.whatDevices,
      "text": StringFile.generalAns4,
    },
    {
      "title": StringFile.howCan,
      "text": StringFile.generalAns5,
    },
  ];

  List<Map<String, dynamic>> auctionAndBiddingList = [
    // {
    //   "title": StringFile.howDo,
    //   "text": StringFile.auctionAns1,
    // },
    // {
    //   "title": StringFile.whatIsA,
    //   "text": StringFile.auctionAns2,
    // },
    // {
    //   "title": StringFile.canIView,
    //   "text": StringFile.auctionAns3,
    // },
    {
      "title": StringFile.whatAreThe,
      "text": "table and",
    },
    // {"title": StringFile.canICancelA, "text": StringFile.auctionAns45},
    // {
    //   "title": StringFile.howWillIKnow,
    //   "text": StringFile.auctionAns6,
    // },
    // {
    //   "title": StringFile.howCanITrack,
    //   "text": StringFile.auctionAns7,
    // },
    // {
    //   "title": StringFile.whatHappens,
    //   "text": StringFile.auctionAns8,
    // },
  ];

  List<Map<String, dynamic>> sellingList = [
    {
      "title": StringFile.howDoIGet,
      "text": StringFile.sellingAns1,
    },
    {
      "title": StringFile.howMuchDoes,
      "text": StringFile.sellingAns2,
    },
    {
      "title": StringFile.howDoesThe,
      "text": StringFile.sellingAns3,
    },
  ];

  List<Map<String, dynamic>> privateSalesList = [
    {
      "title": StringFile.whatInFutureGrail,
      "text": StringFile.privateSalesAns1,
    },
    {
      "title": StringFile.howCanIFind,
      "text": StringFile.sellingAns1,
    },
    {
      "title": StringFile.howDoIDetermine,
      "text": StringFile.privateSalesAns3,
    },
    {
      "title": StringFile.howLongDoes,
      "text": StringFile.privateSalesAns4,
    },
    {
      "title": StringFile.howCanIFindOut,
      "text": StringFile.privateSalesAns5,
    },
  ];

  List<Map<String, dynamic>> paymentList = [
    {
      "title": StringFile.whatPayment,
      "text": StringFile.paymentAns1,
    },
    {
      "title": StringFile.whatAreTheWire,
      "text": StringFile.paymentAns2,
    },
    {
      "title": StringFile.whatAreTheWireTransfer,
      "text": StringFile.paymentAns3,
    },
    {
      "title": StringFile.whatAreTheGuidelines,
      "text": StringFile.paymentAns4,
    },
    {
      "title": StringFile.whatAreTheGuidelinesFor,
      "text": StringFile.paymentAns5,
    },
  ];

  RxBool isAuctionAllCounts = false.obs;

  //==================api call======================
  Rx<FaqQuestionAnswersModel> faqQuestionAnswersModel = FaqQuestionAnswersModel().obs;
  Future<void> faqQuestionAnswersApi() async {
    try {
      var uri = "$baseUri/faq?page=1&items=1000";
      var response = await http.get(
        Uri.parse(uri),
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url: $uri");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        faqQuestionAnswersModel.value = FaqQuestionAnswersModel.fromJson(data);
        isAuctionAllCounts.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (faqQuestionAnswersModel.value.data != null) {
      printMyLog("Question List : ${faqQuestionAnswersModel.value.data?.count}");
    } else {
      printMyLog("count model or data is null or empty");
    }
  }

  Future<void> fetchFAQData() async {
    try {
      // API endpoint
      const uri = "$baseUri/faq?page=1&items=1000";
      final response = await http.get(Uri.parse(uri));

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Parse the response data
        if (data['data'] != null && data['data']['rows'] != null) {
          faqData.value = List<Map<String, dynamic>>.from(data['data']['rows'] as Iterable);
          filterQuestions();
        } else {
          printMyLog("No FAQ data found.");
          faqData.clear();
        }
      } else {
        printMyLog("Failed to load FAQs. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      printMyLog("Error occurred while fetching FAQs: $e");
    }
  }

  void filterQuestions() {
    final selectedType = faqSelectedValue.value;
    filteredQuestions.value = faqData.where((item) {
      return item['type'] == selectedType;
    }).toList();
    expandedIndices.clear(); // Reset expanded state when switching categories
  }

  void toggleExpanded(int index) {
    if (expandedIndices.contains(index)) {
      expandedIndices.clear(); // Close the current expanded item
    } else {
      expandedIndices
        ..clear() // Close any previously expanded item
        ..add(index); // Expand the new item
    }
  }
}
