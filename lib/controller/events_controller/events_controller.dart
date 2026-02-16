import 'dart:convert';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:toastification/toastification.dart';
import '../../model/events_details_model/events_details_model.dart';
import '../../model/events_list_model/events_list_model.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;

import '../../utils/theme_data/color_util.dart';

class EventsController extends GetxController {
  static EventsController get to => Get.find();

  RxBool isActive = false.obs;

  // List<String> select = [
  //   "past",
  //   "live",
  //   "upcoming",
  // ];

  List<String> select = [
    "results",
    "calendar",
  ];

  RxString selectedText = 'past'.obs;

  RxInt selected = 0.obs;
  // List<String> eventsList = [
  //   StringFile.past,
  //   StringFile.current,
  //   StringFile.upcoming,
  // ];

  List<String> eventsList = [
    StringFile.results,
    StringFile.current,
    StringFile.calendar,
  ];

  List<Map<String, dynamic>> ourFacilities = [
    {
      'image': AppImages.venueSpace,
      'text': 'VENUE SPACE FOR UPTO\n80 PAX',
      'text1': StringFile.ourVenue,
    },
    {
      'image': AppImages.privateGuided,
      'text': 'PRIVATE GUIDED TOUR\nOF THE MUSEUM',
      'text1': StringFile.ourTeamCan,
    },
    {
      'image': AppImages.drinksAndFoods,
      'text': 'DRINKS & FOODS',
      'text1': StringFile.aSelection,
    },
    {
      'image': AppImages.audioAndVisual,
      'text': 'AUDIO & VISUAL',
      'text1': StringFile.surroundSound,
    },
    {
      'image': AppImages.comprehensiveImage,
      'text': 'COMPREHENSIVE EVENT\nMANAGEMENT',
      'text1': StringFile.comprehensiveEvent,
    },
    {
      'image': AppImages.bespokeBusiness,
      'text': 'BESPOKE BUSINESS\nDEVELOPMENT',
      'text1': StringFile.expandYour,
    },
  ];
  TextEditingController emailController = TextEditingController();

  List<Map<String, dynamic>> connectWithUsList = [
    {
      "title": StringFile.generalInquiries,
      "emailId": StringFile.emailId,
    },
    {
      "title": StringFile.consignment,
      "emailId": StringFile.salesEmailId,
    },
    {
      "title": StringFile.auction,
      "emailId": StringFile.inTheEvent1,
    },
    {
      "title": StringFile.watchServicing,
      "emailId": StringFile.emailId,
    },
    {
      "title": StringFile.events,
      "emailId": StringFile.eventsEmailId,
    },
  ];

  // You can only add up to two additional date/time fields.

  TextEditingController emailAddressController = TextEditingController();
  TextEditingController fullNameController = TextEditingController();
  TextEditingController companyNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();

  // TextEditingController preferredDateController = TextEditingController();
  RxString preferredDate = ''.obs;
  TextEditingController preferredTimeController = TextEditingController();
  RxString preferredTime = ''.obs;

  // TextEditingController preferredDateController1 = TextEditingController();
  RxString preferredDate1 = ''.obs;
  TextEditingController preferredTimeController1 = TextEditingController();
  RxString preferredTime1 = ''.obs;

  // TextEditingController preferredDateController2 = TextEditingController();
  RxString preferredDate2 = ''.obs;
  TextEditingController preferredTimeController2 = TextEditingController();
  RxString preferredTime2 = ''.obs;

  TextEditingController participantCountController = TextEditingController();
  TextEditingController otherNoteController = TextEditingController();

  // TextEditingController currentDateController = TextEditingController();
  TextEditingController currentTimeController = TextEditingController();

  RxString currentTime = ''.obs;
  RxString currentDate = ''.obs;
  List<Widget> fieldsList = [];

  int fieldCounter = 0;
  int maxAdditionalFields = 3;

  RxBool selectDrinkValue = false.obs;

  RxBool selectFoodValue = false.obs;

  RxBool selectPrivateGuidedValue = false.obs;

  RxBool selectOnSiteDjValue = false.obs;

  RxBool selectBackgroundValue = false.obs;

  RxBool selectPersonalizedValue = false.obs;

  RxBool selectProjectorValue = false.obs;

  List selectTypeList = ['Yes', 'No'];

  var isYesSelected = false.obs;
  var isNoSelected = false.obs;

  // Function to handle Yes selection
  void selectYes() {
    if (!isYesSelected.value) {
      isYesSelected.value = true;
      isNoSelected.value = false; // Deselect No
    }
  }

  // Function to handle No selection
  void selectNo() {
    if (!isNoSelected.value) {
      isNoSelected.value = true;
      isYesSelected.value = false; // Deselect Yes
    }
  }

  String formatDateRange(String? startDateString, String? endDateString) {
    // Default format strings
    const String dayFormat = 'd';
    const String monthYearFormat = 'MMM yyyy';

    // Handle invalid date cases
    const String invalidDate = 'Invalid date';

    // Function to safely parse and format a date string
    String parseDateString(String? dateString, bool isStartDate) {
      if (dateString == null || dateString.isEmpty) {
        return invalidDate;
      }

      try {
        DateTime dateTime = DateTime.parse(dateString).toLocal();
        if (isStartDate) {
          return DateFormat(dayFormat).format(dateTime);
        } else {
          return DateFormat(dayFormat).format(dateTime);
        }
      } catch (e) {
        return invalidDate;
      }
    }

    // Parse and format both start and end dates
    String formattedStartDate = parseDateString(startDateString, true);
    String formattedEndDate = parseDateString(endDateString, false);

    // Extract month and year from the start date
    DateTime? startDate = startDateString != null ? DateTime.tryParse(startDateString) : null;
    String formattedMonthYear = startDate != null ? DateFormat(monthYearFormat).format(startDate) : '';
    if (startDateString == endDateString || formattedStartDate == formattedEndDate) {
      return '$formattedStartDate $formattedMonthYear';
    }

    // Format the date range
    return startDate != null && endDateString != null ? '$formattedStartDate - ${DateFormat(dayFormat).format(DateTime.parse(endDateString).toLocal())} $formattedMonthYear' : invalidDate;
  }

  //--------------------------api call----------------------

  Rx<EventsListModel> eventsListModel = EventsListModel().obs;
  Future<void> getEventsListCall(String? type) async {
    try {
      var url = "$baseUri/event?page=1&items=100&type=$type";
      var response = await http.get(
        Uri.parse(url),
        headers: {},
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        eventsListModel.value = EventsListModel.fromJson(data);
        isActive.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (eventsListModel.value.data!.list != null && eventsListModel.value.data!.list!.isNotEmpty) {
      printMyLog("Get EventsList First Data ID: ${eventsListModel.value.data!.list!.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Rx<EventsDetailsModel> eventsDetailsModel = EventsDetailsModel().obs;
  Future<void> getEventsDetailsCall(int? id) async {
    try {
      var url = "$baseUri/event/$id";
      var response = await http.get(
        Uri.parse(url),
        headers: {},
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("url: $baseUri/event/$id");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        eventsDetailsModel.value = EventsDetailsModel.fromJson(data);
        isActive.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (eventsDetailsModel.value.data != null) {
      printMyLog("Get EventsList First Data ID: ${eventsDetailsModel.value.data?.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Future<void> subscribeApi(BuildContext context) async {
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
        });

    try {
      var uri = "$baseUri/subscriber";
      var response = await http.post(Uri.parse(uri), headers: {
        "Accept": "application/json"
      }, body: {
        "email": emailController.text,
      });

      printMyLog("StatusCode=====${response.statusCode}");
      printMyLog("body=====${response.body}");
      printMyLog("uri=====$uri");

      // Close the loading dialog
      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        printMyLog("object=====>${data["message"]}");
        printMyLog("subscribe=====${response.body}");
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Success'),
          description: Text('${data["message"]}'),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: const BorderSide(color: Colors.green, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: Colors.green, linearMinHeight: 4.h),
          icon: const Icon(
            Icons.check_circle,
            color: Colors.green,
          ),
        );
        emailController.clear();
      } else {
        // Handle error response
        final data = json.decode(response.body);
        printMyLog('Error====>${data["message"]}');
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Error'),
          description: Text('${data["error"]['message']}'),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: const BorderSide(color: Colors.orange, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: Colors.orange, linearMinHeight: 4.h),
          icon: const Icon(
            Icons.warning_rounded,
            color: Colors.orange,
          ),
        );
      }
    } catch (e) {
      printMyLog('error=====');
      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.flatColored,
        title: const Text('Error'),
        description: const Text('Something went wrong!'),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.topLeft,
        borderSide: const BorderSide(color: Colors.orange, width: 2),
        foregroundColor: mediumGray,
        backgroundColor: whiteColor,
        progressBarTheme: ProgressIndicatorThemeData(color: Colors.orange, linearMinHeight: 4.h),
        icon: const Icon(
          Icons.warning_rounded,
          color: Colors.orange,
        ),
      );
    }
  }

  Future<void> hostAnEventApi(BuildContext context) async {
    // Show a loading dialog
    showDialog(
      context: context,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(
            color: Color(0xff384DAA),
            strokeWidth: 1.5,
          ),
        );
      },
    );

    try {
      var uri = Uri.parse("$baseUri/event/submission");

      // Create the headers
      Map<String, String> headers = {"Accept": "application/json", "Content-Type": "application/json"};

      // Create the body
      Map<String, dynamic> body = {
        "name": fullNameController.text,
        "email": emailAddressController.text,
        "phone": phoneNumberController.text,
        "company": companyNameController.text,
        "preferredDate": preferredDate.value,
        "preferredTime": preferredTime.value,
        "participantCount": participantCountController.text,
        "drinks": selectDrinkValue.value,
        "food": selectFoodValue.value,
        "dj": selectOnSiteDjValue.value,
        "backgroundLoungeMusic": selectBackgroundValue.value,
        "projector": selectProjectorValue.value,
        "personalizedBranding": selectPersonalizedValue.value,
        "privateGuidedTourFGMuseum": selectPrivateGuidedValue.value,
        "otherNotes": otherNoteController.text,
      };

      // Conditionally add fields if they are not null or empty
      if (preferredDate1.value.isNotEmpty) {
        body["preferredDate2"] = preferredDate1.value;
      }
      if (preferredTime1.value.isNotEmpty) {
        body["preferredTime2"] = preferredTime1.value;
      }
      if (preferredDate2.value.isNotEmpty) {
        body["preferredDate3"] = preferredDate2.value;
      }
      if (preferredTime2.value.isNotEmpty) {
        body["preferredTime3"] = preferredTime2.value;
      }

      printMyLog("uri=====>$uri");
      printMyLog("body=====>${json.encode(body)}");

      // Make the PATCH request
      final response = await http.post(
        uri,
        headers: headers,
        body: json.encode(body),
      );
      Navigator.of(context).pop();

      // Handle the response
      if (response.statusCode == 200) {
        printMyLog("hostAnEvent==${response.body}");
        var data = json.decode(response.body);

        if (context.mounted) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.flatColored,
            title: const Text('Success'),
            description: Text("${data['message']}"),
            autoCloseDuration: const Duration(seconds: 4),
            alignment: Alignment.topLeft,
            borderSide: const BorderSide(color: Colors.green, width: 2),
            foregroundColor: mediumGray,
            backgroundColor: whiteColor,
            progressBarTheme: ProgressIndicatorThemeData(color: Colors.green, linearMinHeight: 4.h),
            icon: const Icon(
              Icons.check_circle,
              color: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        }

        printMyLog('message===>${data['message']}');
        fullNameController.clear();
        emailAddressController.clear();
        phoneNumberController.clear();
        companyNameController.clear();
        preferredDate.value = '';
        preferredTime.value = '';
        participantCountController.clear();
        selectDrinkValue.value = false;
        selectFoodValue.value = false;
        selectOnSiteDjValue.value = false;
        selectBackgroundValue.value = false;
        selectProjectorValue.value = false;
        selectPersonalizedValue.value = false;
        selectPrivateGuidedValue.value = false;
        otherNoteController.clear();
        preferredDate1.value = '';
        preferredTime1.value = '';
        preferredDate2.value = '';
        preferredTime2.value = '';
      } else {
        var errorMessage = json.decode(response.body);
        if (context.mounted) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.flatColored,
            title: const Text('Error'),
            description: Text("${errorMessage["error"]["message"]}"),
            autoCloseDuration: const Duration(seconds: 4),
            alignment: Alignment.topLeft,
            borderSide: const BorderSide(color: Colors.orange, width: 2),
            foregroundColor: mediumGray,
            backgroundColor: whiteColor,
            progressBarTheme: ProgressIndicatorThemeData(color: Colors.orange, linearMinHeight: 4.h),
            icon: const Icon(
              Icons.warning_rounded,
              color: Colors.orange,
            ),
          );
        } // Close the loading dialog
        printMyLog('Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      if (context.mounted) {
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Error'),
          description: Text("$e"),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: const BorderSide(color: Colors.orange, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: Colors.orange, linearMinHeight: 4.h),
          icon: const Icon(
            Icons.warning_rounded,
            color: Colors.orange,
          ),
        );
        printMyLog('Error 1: $e');
      } // Close the loading dialog in case of error
      printMyLog('Error: $e');
    }
  }

  /// todo : 14/11/2024 new code commit addField function
  var currentDates1 = <RxString>[].obs;
  var currentTimes1 = <RxString>[].obs;
  int maxAdditionalFields1 = 2;
  int fieldCounter1 = 0;

  void addNewDateAndTimeField() {
    currentDates1.add(''.obs);
    currentTimes1.add(''.obs);
  }

  void removeDateAndTimeField(int index) {
    if (index < currentDates1.length && index < currentTimes1.length) {
      currentDates1.removeAt(index);
      currentTimes1.removeAt(index);
    }
  }
}
