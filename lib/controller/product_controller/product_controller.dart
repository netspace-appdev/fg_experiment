import 'dart:convert';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/state_manager.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/model/create_bids_model/create_bids_model.dart';
import 'package:shaerylproject/model/get_auction_registration_model/get_auction_registration_model.dart';
import 'package:shaerylproject/model/highlight_redirection_model/highlight_redirection_model.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;
import 'package:toastification/toastification.dart';

import '../../model/auction_lot_numbers_id_model/auction_lot_numbers_id_model.dart';
import '../../model/get_auction_lot_numbers_eternal_icons_model/get_auction_lot_numbers_eternal_icons_model.dart';
import '../../model/get_company_list_data_model/get_company_list_data_model.dart';
import '../../model/get_lot_numbers_detail_model/get_lot_numbers_detail_model.dart';
import '../../utils/widgets/custom_widgets.dart';

class ProductController extends GetxController {
  List<String> selectBidList = [
    '\$1800',
    '\$1900',
    '\$2000',
  ];
  RxString selectedText = ''.obs;
  RxString selectedTypeValue = ''.obs;
  String? selectedValue;
  Company? selectedCompany;
  String? selectedCompanyId;
  RxInt selectedIndex = 0.obs;
  RxBool selectedType = false.obs;
  RxBool isStep2Active = false.obs;
  RxBool showErrorMessage = false.obs;
  RxBool selectedBox = false.obs;
  RxBool isActive = false.obs;
  RxString statusValue = ''.obs;
  RxBool myBidsValue = false.obs;
  RxString redirectionScreen = ''.obs; 
  RxBool isTaxesInfoVisible = false.obs;
  RxBool isPriceInfoVisible = false.obs;
  RxString? currentUserLotNumber; 
  RxBool isFetchingLotDetails = false.obs;
  // RxBool isFetchingLotDetails = false.obs;
  // String? _activeLotNumberRequest;
  RxBool isPreviousNextIconClicked = false.obs;
  String?  lastAuctionId; // Track the last auctionId
  String?  lastLotNumber; // Track the last lot number
  String? _activeLotNumberRequest;
  RxString? previousAuctionId = ''.obs; // Track the previous auctionId
  RxString? auctionId = ''.obs; // Track the current auctionId

  TextEditingController userNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController companyController = TextEditingController();
  TextEditingController anticipatedBidAmountController = TextEditingController();

  List<String> watchImageList = [
    AppImages.productImage1,
    AppImages.productImage2,
    AppImages.productImage3,
    AppImages.productImage4,
  ];

  List<Map<String, dynamic>> auctionEndsInList = [
    {
      "time": "3",
      "time1": StringFile.dAYS,
    },
    {
      "time": "17",
      "time1": StringFile.hOURS,
    },
    {
      "time": "2",
      "time1": StringFile.minutes,
    },
    {
      "time": "10",
      "time1": StringFile.seconds,
    },
  ];
  List<Map<String, dynamic>> dataList = [
    {
      "title": StringFile.details,
    },
    {
      "title": StringFile.lotEssay,
    },
    {
      "title": StringFile.conditionReport,
    },
    {
      "title": StringFile.biography,
    },
  ];
  List<Map<String, dynamic>> conditionReportList = [
    {
      "title": StringFile.elegance,
      "titleName": StringFile.fine,
    },
    {
      "title": StringFile.rarity,
      "titleName": StringFile.rare,
    },
    {
      "title": StringFile.case1,
      "titleName": StringFile.excellent,
    },
    {
      "title": StringFile.dial,
      "titleName": StringFile.asNew,
    },
    {
      "title": StringFile.movement,
      "titleName": StringFile.asNew,
    },
    {
      "title": StringFile.expertOpinion,
      "titleName": StringFile.veryGood,
    },
  ];
  final List<String> items = [
    'Select Company',
    'Test company',
  ];
  List selectTypeList = [StringFile.individual, StringFile.company];
  String formatBidAmount(String bidAmount) {
    double amount = double.tryParse(bidAmount) ?? 0.0;

    NumberFormat formatter = NumberFormat('#,###');

    return '\$${formatter.format(amount)}';
  }

  List detailTitleList = [
    "Brand",
    "Model",
    "Retailed By",
    "Reference",
    "Movement",
    "Year",
    "Calibre",
    "Case",
    "Material",
    "Bracelet",
    "Buckle",
    "Dimensions",
    "Thickness",
    "Weight",
    "Signature",
    "Accessories",
  ];
  RxString description = ''.obs;
  @override
  void onInit() {
    super.onInit();
    print("ProductPageMobileRegister initState: ${DateTime.now()}");
  }

  RxBool isLoading = false.obs;

  var selectedImageUrl = ''.obs;
  var selectedImageIndex = 0.obs;
  DateTime endTime = DateTime.now();

  OverlayEntry? _overlayEntry;
  bool isTooltipVisible = false;
  
  ProductController() {
    print("ProductController created: ${DateTime.now()}");
  }
  
  void toggleTooltip(BuildContext context, Offset offset, String text) {
    if (isTooltipVisible) {
      hideTooltip();
    } else {
      _showTooltip(context, offset, text);
    }
  }

  void _showTooltip(BuildContext context, Offset offset, String text) {
    isTooltipVisible = true;
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: offset.dx - 5, // Adjust position as needed
        top: offset.dy - 30, // Offset slightly below the icon
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: hideTooltip,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Text(
                text,
                style: TextStyle(color: Colors.black, fontSize: 11.sp),
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);

    // Automatically close the tooltip after a duration
    Future.delayed(const Duration(minutes: 3), () {
      if (isTooltipVisible) {
        hideTooltip();
      }
    });
  }

  void hideTooltip() {
    isTooltipVisible = false;
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

//---------------------api call-------------------------

  Rx<GetAuctionLotNumbersEternaliconsModel> getAuctionLotNumbersEternaliconsModel = GetAuctionLotNumbersEternaliconsModel().obs;
  Rx<AuctionLotNumbersIdModel> auctionLotNumbersIdModel = AuctionLotNumbersIdModel().obs;
  Rx<GetLotNumbersDetailModel> getLotNumbersDetailModel = GetLotNumbersDetailModel().obs;
  Rx<HighlightRedirectionModel> highlightRedirectionModel = HighlightRedirectionModel().obs;
 
  String? eventId; 
  // late final List<RxBool> selectedTypeListIndex;
  List<RxBool> selectedTypeListIndex = [];
  Future<void> Function()? determineButtonTextCallback;
  String getSelectedText() {
    for (int i = 0; i < selectedTypeListIndex.length; i++) {
      if (selectedTypeListIndex[i].value) {
        return selectTypeList[i];
      }
    }
    return ''; // Return an empty string or default value if no selection
  }

  Future<void> registrationApiCall(String? lockAmount, String? type, String? eventId, String? companyId, BuildContext context) async {
    String selectedType = getSelectedText();
    showDialog(
      context: context,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ),
        );
      },
    );

    SharedPreferences preferences = await SharedPreferences.getInstance();

    // Create the base request body
    Map<String, String> requestBody = {
      "lockAmount": '$lockAmount', // Convert the int to a String
      "type": '$type'
    };

    // Conditionally add companyId if the selected type is "Company"
    if (selectedType == "Company") {
      requestBody["companyId"] = "$companyId";
    }

    var response = await http.post(
      Uri.parse("$baseUri/auction/$eventId/registration"),
      headers: {
        "Accept": "application/json",
        'Authorization': 'Bearer ${preferences.getString("token")}',
      },
      body: requestBody,
    );

    printMyLog("requestBody=====$requestBody");
    printMyLog("Response Status Code: ${response.statusCode}");
    printMyLog("Response Body: ${response.body}");
    printMyLog("/auction/:auctionId/registration'url: $baseUri/auction/$eventId/registration");
    Navigator.of(context).pop();

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      printMyLog("response=====${response.body}");

      if (determineButtonTextCallback != null) {
        determineButtonTextCallback!(); // Call the callback if it's not null
      }
      await getAuctionRegistration(eventId); // Fetch auction registration
      Navigator.of(context).pop();
      printMyLog("AKJ===1");
      showCustomToast(
        title: 'Success',
        description: '${data["message"]}',
        type: ToastificationType.success,
        borderColor: greenColor,
        progressColor: greenColor,
        icon: Icons.check_circle,
      );
      printMyLog("requestBody cleared: $requestBody");
    } else {
      printMyLog("AKJ===2");
      final data = json.decode(response.body);
      getX.Get.snackbar(
        "Error",
        data['error']["message"],
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: black131313,
        backgroundColor: whiteColor,
      );
      printMyLog("AKJ===3");
    }
  }

  // get registration api call
  Rx<GetAuctionRegistrationModel> getAuctionRegistrationModel = GetAuctionRegistrationModel().obs;

  Future<void> getAuctionRegistration(String? id) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    try {
      var url = "$baseUri/auction/$id/registration";
      var response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("get registration url : $url");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        printMyLog('valuestatustest====>${data['data']['status']}');
        getAuctionRegistrationModel.value = GetAuctionRegistrationModel.fromJson(data);
        await preferences.setString('status_$id', data['data']['status']);
        String s = preferences.getString('status_$id') ?? '';
        printMyLog('valuestatustest---====>${s}');
        statusValue.value = s;
        printMyLog('valuestatustestva---====>${statusValue.value}');
        update();
        printMyLog("Response Body: ${response.body}");
        isActive.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (getAuctionRegistrationModel.value.data != null) {
      printMyLog("Get Registration ID: ${getAuctionRegistrationModel.value.data?.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Rx<CreateBidsModel> createBidsModel = CreateBidsModel().obs;

  Future<void> auctionCreateBids(BuildContext context, String? id) async {
    // Show loading dialog
    showDialog(
      context: context,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ),
        );
      },
    );

    SharedPreferences preferences = await SharedPreferences.getInstance();
    try {
      var uri = "$baseUri/auction/bids/$id";
      Map<String, dynamic> body = {
        "bidAmount": selectedText.value.toString(),
      };
      var response = await http.post(
        Uri.parse(uri),
        headers: {
          "Accept": "application/json",
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
        body: body,
      );
      printMyLog("uri======>$uri");
      printMyLog("body======>${body}");
      printMyLog("token======>${preferences.getString("token")}");

      // Close the loading dialog
      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        createBidsModel.value = CreateBidsModel.fromJson(data);
        String? upperLimit = createBidsModel.value.data?.upperLimit;

        // Storing the upper limit in SharedPreferences
        await preferences.setString('upperLimit_$id', upperLimit ?? "");
        showCustomToast(
          title: 'Success',
          description: '${data["message"]}',
          type: ToastificationType.success,
          borderColor: greenColor,
          progressColor: greenColor,
          icon: Icons.check_circle,
        );

        selectedText.value = '';
      } else {
        // Handle error response
        final data = json.decode(response.body);
        String errorMessage = data["error"]['message'];
        printMyLog('Ram .... Error====>$errorMessage');

        // Check if the error is about the highest bid
        if (errorMessage.contains("The current highest bid is with you")) {
          showDialog(
            context: context,
            builder: (context) {
              return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Row with 'Auction Bid' and Close Icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Auction Bid',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              Navigator.of(context).pop(); // Close dialog
                            },
                          ),
                        ],
                      ),
                      verSpace(20),

                      // Message Text
                      const Center(
                        child: Text(
                          'The current highest bid is with you,\n'
                          'you cannot bid against yourself.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Email Message
                      const Center(
                        child: Text(
                          'Submit your written bids at',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Center(
                        child: Text(
                          'sales@futuregrail.com',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Close Button
                      Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop(); // Close dialog
                            },
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
          selectedText.value = '';
        } else if (errorMessage.contains("Bid amount higher than the limit set for the user")) {
          showDialog(
            context: context,
            builder: (context) {
              return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Row with 'Auction Bid' and Close Icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Auction Bid',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              Navigator.of(context).pop(); // Close dialog
                            },
                          ),
                        ],
                      ),
                      verSpace(20),

                      // Message Text
                      const Center(
                        child: Text(
                          'Bid amount higher than the limit,\n'
                          'set for the user',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Email Message
                      const Center(
                        child: Text(
                          'Submit your written bids at',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Center(
                        child: Text(
                          'sales@futuregrail.com',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Close Button
                      Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop(); // Close dialog
                            },
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        } else {
          // showCustomToast(
          //   title: 'Error',
          //   description: errorMessage,
          //   type: ToastificationType.error,
          //   borderColor: orangeColor,
          //   icon: Icons.warning_rounded,
          // );
          showDialog(
            context: context,
            builder: (context) {
              return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Row with 'Auction Bid' and Close Icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Auction Bid',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              Navigator.of(context).pop(); // Close dialog
                            },
                          ),
                        ],
                      ),
                      verSpace(20),

                      // Message Text
                      Center(
                        child: Text(
                          // 'A bid at this amount is already inplace,\n'
                          // 'please increase your bid amount',
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Email Message
                      const Center(
                        child: Text(
                          'Submit your written bids at',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Center(
                        child: Text(
                          'sales@futuregrail.com',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Close Button
                      Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop(); // Close dialog
                            },
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
      
        }
        selectedText.value = '';
      }
    } catch (e) {
      printMyLog('error=====');
      showCustomToast(
        title: 'Error',
        description: 'Something went wrong!',
        type: ToastificationType.error,
        borderColor: orangeColor,
        icon: Icons.warning_rounded,
      );
    }
  }

  Future<void> getAuctionLotNumbersIdCall(String? auctionId) async {
    debugPrint("Calling getAuctionLotNumbersIdCall with auctionId: $auctionId");
    SharedPreferences preferences = await SharedPreferences.getInstance();
    isLoading.value = true; 
    try {
      var uri = "$baseUri/auction/auctionLotNumbers/$auctionId";
      var response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url: $uri");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        auctionLotNumbersIdModel.value = AuctionLotNumbersIdModel.fromJson(data);
        isLoading.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (auctionLotNumbersIdModel.value.data != null) {
      printMyLog("lotNumbers auction id ===>${auctionLotNumbersIdModel.value.data?.auctionId}");
      printMyLog("lotNumbers ===>${auctionLotNumbersIdModel.value.data?.lotNumbers}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }
 
  Future<void> getLotNumberUserDetail(String? currentLotNumber, String? auctionId, String? endTimeValue, String? codeMArk, String? previousAuctionId ) async {
    print("getLotNumberUserDetail called with lot: $currentLotNumber, auction: $auctionId");
    debugPrint("getLotNumberUserDetail method is called with lotnumbew:$currentLotNumber, auction: $auctionId");
    SharedPreferences preferences = await SharedPreferences.getInstance();
    if (isFetchingLotDetails.value || currentLotNumber == lastLotNumber && auctionId == lastAuctionId) {
    // if (isFetchingLotDetails.value && currentLotNumber == lastLotNumber && auctionId == lastAuctionId) {
      debugPrint("Skipping call: another request in progress.");
      return;
    }
    if (currentLotNumber == null || currentLotNumber!.isEmpty || auctionId == null || auctionId.isEmpty) {
      debugPrint("Invalid request: lotNumber = $currentLotNumber, auctionId = $auctionId");
      return;
    }
    
    //Reset old data to avoid flicker
    // getLotNumbersDetailModel.value = GetLotNumbersDetailModel(); // or null if nullable
    // description.value = '';
    isLoading.value = true;

    // Update the last auctionId and lotNumber
    lastAuctionId = auctionId;
    lastLotNumber = currentLotNumber;
    
    _activeLotNumberRequest = currentLotNumber;
    // Add the debug statement here
    // debugPrint("Calling getLotNumberUserDetail with auctionId: $auctionId, currentLotNumber: $currentLotNumber, codeMArk: $codeMArk");

    isFetchingLotDetails.value = true;
  
    
    try {
      var uri = "$baseUri/auction/$auctionId/$currentLotNumber";
      var response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );
       // Cancel outdated request response
    // if (_activeLotNumberRequest != currentLotNumber) {
    //   debugPrint("Skipped outdated response for $currentLotNumber");
    //   return;
    // }
     if (_activeLotNumberRequest != currentLotNumber) {
      debugPrint("Skipped outdated response for $currentLotNumber");
      return;
    }
      print("API raw response: $response");
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body getLotNumberUserDetail: ${response.body}");
      printMyLog("uri: Rammmmm $uri");
      printMyLog("token: Rammmmm ${preferences.getString("token")}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // debugPrint("Calling getLotNumberUserDetail with auctionId: $auctionId, previousAuctionId: $previousAuctionId, currentLotNumber: $currentLotNumber, codeMArk: $codeMArk");
        //  if(codeMArk != null && codeMArk.isNotEmpty && codeMArk == 'AuctionFavorite' && previousAuctionId == auctionId) {
        //   debugPrint(" Calling getLotNumberUserDetail with auctionId: $auctionId, previousAuctionId: $previousAuctionId, currentLotNumber: $currentLotNumber, codeMArk: $codeMArk");
        //   return;
        // }
        getLotNumbersDetailModel.value = GetLotNumbersDetailModel.fromJson(data);
        // debugPrint("Calling getLotNumberUserDetail with auctionId: $auctionId, currentLotNumber: $currentLotNumber, codeMArk: $codeMArk");
       
        var startDate = getLotNumbersDetailModel.value.data?.auction?.startTime;
        var endData = getLotNumbersDetailModel.value.data?.auction?.endTime;
        debugPrint("here--getLotNumbersDetailModel.value.data?.auction?.endTime: ${getLotNumbersDetailModel.value.data?.auction?.endTime}");
        String displayTime;
        if (getLotNumbersDetailModel.value.data?.auction?.status == 'confirmed') {
          displayTime = '$startDate';
          printMyLog('startTime 1=====>$displayTime');
        } else {
          displayTime = '$endData';
          printMyLog('endData 2=====>$displayTime');
        }

        description.value = "${getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.description}";
        printMyLog("1.description====$description");

        if (displayTime != null) {
          final newEndTime = DateTime.parse('$displayTime');

          // Updating the widget state
          endTime = newEndTime;
          endTimeValue = newEndTime.toIso8601String(); // Update widget with new endTime
          printMyLog("here print${endTimeValue}");
        } else {
          printMyLog("End time is null");
        }
        isLoading.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }finally {
    isFetchingLotDetails.value = false;
     print("API call ended, data: ${getLotNumbersDetailModel.value}");
  }

    if (getLotNumbersDetailModel.value.data != null) {
      printMyLog("lotNumbers next user ===>${getLotNumbersDetailModel.value.data?.auction?.id}");
      printMyLog("description=1===>${getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.description}");
      printMyLog("isFavorite===>${getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.isFavorite}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }
  
  Future<void> getHighlightRedirection() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    try {
      // https://asn-api-uat.shaeryldatatech.in/config?configName=highlightRedirection
// const String baseUri = "https://asn-api-uat.shaeryldatatech.in";
      var uri = "$baseUri/config?configName=highlightRedirection";
      var response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body 1: ${response.body}");
      printMyLog("uri: Rammmmm $uri");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        highlightRedirectionModel.value = HighlightRedirectionModel.fromJson(data);
        var redirectionUrl = highlightRedirectionModel.value.data?.value;
        Uri uri = Uri.parse(redirectionUrl!);
        redirectionScreen.value = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : "";
        printMyLog("redirectionScreen.valueredirectionScreen.value ${redirectionScreen.value}");
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (getLotNumbersDetailModel.value.data != null) {
      printMyLog("lotNumbers next user ===>${getLotNumbersDetailModel.value.data?.auction?.id}");
      printMyLog("description=1===>${getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.description}");
      printMyLog("isFavorite===>${getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.isFavorite}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Future<void> removeStatusValue(String? id) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool removed = await preferences.remove('status_$id');
    statusValue.value = '';
    if (removed) {
      printMyLog('Status value removed for ID: $id');
    } else {
      printMyLog('Failed to remove status value for ID: $id');
    }
  }

  void showOverlay(BuildContext context) {
    OverlayState? overlayState = Overlay.of(context);
    OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        // Adjust the position to be right below the icon
        top: MediaQuery.of(context).size.height * 0.5, // Adjust as needed
        left: MediaQuery.of(context).size.width * 0.5, // Adjust as needed
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: const Text(
              'All Prices are in USD',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );

    // Show the overlay
    overlayState.insert(overlayEntry);

    // Remove the overlay after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }
}
