import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/api_service/v1_service/museum_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../api_service/v1_service/buy_service.dart';
import '../../api_service/v1_service/event_service.dart';
import '../../model/events_list_model/events_list_model.dart';
import '../../model/museum_count_model/museum_count_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/theme_data/string_file.dart';
import '../buy_controller/buy_controller_v1.dart';
class EventControllerV1 extends GetxController {

  var isFullScreenMain = false.obs;
  var isSubscribeLoading = false.obs;
  late YoutubePlayerController youtubeController;

  List<String> eventsList = [
    StringFile.results,
    StringFile.current,
    StringFile.calendar,
  ];
  RxString selectedText = 'past'.obs;
  RxInt selected = 0.obs;

  RxBool isActive = false.obs;
  Rx<EventsListModel> eventsListModel = EventsListModel().obs;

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
  @override
  void onInit() {
    super.onInit();
    print("🎥 EventControllerV1 onInit");
    youtubeController = YoutubePlayerController.fromVideoId(
      videoId: 'bEBo8Ve14MU', // replace with your museum video ID
      autoPlay: false,
      params: const YoutubePlayerParams(
        showFullscreenButton: false,
        enableKeyboard: true,
        enableCaption: false,
        strictRelatedVideos: false,
        showControls: false,

        playsInline: false,
      ),
    );


    /// 🔥 Add fullscreen listener
    youtubeController.setFullScreenListener((isFullScreen) {
      print("inside ==>isFullScreen");
      print("isFullScreen==>${isFullScreen}");
      isFullScreenMain.value=isFullScreen;
      if (isFullScreen) {
        // When entering fullscreen → force landscape
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        // When exiting fullscreen → reset back to portrait
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
        ]);
      }
    });
    emailController.clear();
    getEventsListCall(type: selectedText.value);
  }
  @override
  void onClose() {
    print("🛑 MuseumController onClose");
    // Reset orientation when leaving screen
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    youtubeController.pauseVideo();
    youtubeController.close();
    super.onClose();
  }

  void toggleFullScreen(bool enter) {
    if (enter) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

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
  Future<void> getEventsListCall({required String type}) async {
    isActive.value = true;

    try {
      // Call service instead of writing HTTP code here
      final responseMap = await EventService.getEventsListCall(type: type);

      final newData = EventsListModel.fromJson(responseMap);

      if (newData.data?.list != null && newData.data!.list!.isNotEmpty) {
        eventsListModel.value = newData;

        // Example: iterate and log IDs
        for (var ele in newData.data!.list!) {
          print("Event ID => ${ele.id}");
        }

        print("First Event ID => ${newData.data!.list!.first.id}");
      } else {
        print("Events list is null or empty.");
      }
    } catch (e) {
      print("Error occurred while fetching events data: $e");
    } finally {
      isActive.value = false;
    }
  }

/*  Future<void> subscribe({required String email}) async {
    if (email.isEmpty) {
      toastification.show(
        type: ToastificationType.warning,
        title: const Text('Error'),
        description: const Text('Email cannot be empty'),
      );
      return;
    }

    try {
      isSubscribeLoading.value = true;

      final response = await EventService.subscribeApi(email:email);

      final statusCode = response["statusCode"] as int;
      final data = response["data"];
      print("response.statusCode in controller==>${statusCode}");
      if (statusCode == 200) {
        toastification.show(
          type: ToastificationType.success,
          title: const Text('Success'),
          description: Text('${data["message"]}'),
          borderSide: const BorderSide(color: Colors.green, width: 2),
          icon: const Icon(Icons.check_circle, color: Colors.green),
        );
        emailController.clear();
      } else {
        toastification.show(
          type: ToastificationType.error,
          title: const Text('Error'),
          description: Text('${data["error"]['message']}'),
          borderSide: const BorderSide(color: Colors.orange, width: 2),
          icon: const Icon(Icons.warning_rounded, color: Colors.orange),
        );
      }
    } catch (e) {
      toastification.show(
        type: ToastificationType.error,
        title: const Text('Error'),
        description: const Text('Something went wrong!'),
        borderSide: const BorderSide(color: Colors.red, width: 2),
        icon: const Icon(Icons.error, color: Colors.red),
      );
    } finally {
      isSubscribeLoading.value = false;
    }
  }*/

  void subscribeApi({
    required String email

  }) async {
    print("getLotNumberUserDetail");
    isSubscribeLoading(true);
    try {
      final data = await EventService.subscribeApi(
        email: email,

      );


      final statusCode = data["statusCode"];
      final body = data["data"];

      print("body-->${ body}");
      print("body data-->${ body["data"]}");
      print("body message-->${ body["message"]}");


      //I need to check if its status code 200 and datvalue is not empty
      if (statusCode == 200 && body["data"] != null) {
        toastification.show(
          type: ToastificationType.success,
          title: const Text('Success'),
          description: Text('${body["message"]}'),
          borderSide: const BorderSide(color: Colors.green, width: 2),
          icon: const Icon(Icons.check_circle, color: Colors.green),
          autoCloseDuration: const Duration(seconds: 4),
        );
        emailController.clear();
      } else {
        // ❌ Error case
        toastification.show(
          type: ToastificationType.error,
          title: const Text('Error'),
          description: Text('${body["error"]["message"]}'),
          borderSide: const BorderSide(color: Colors.orange, width: 2),
          icon: const Icon(Icons.warning_rounded, color: Colors.orange),
          autoCloseDuration: const Duration(seconds: 4),
        );
      }
      isSubscribeLoading(false);
    } catch (e) {
      toastification.show(
        type: ToastificationType.error,
        title: const Text('Error'),
        description: const Text('Something went wrong!'),
        borderSide: const BorderSide(color: Colors.red, width: 2),
        icon: const Icon(Icons.error, color: Colors.red),
        autoCloseDuration: const Duration(seconds: 4),
      );
    } finally {

      isSubscribeLoading.value = false;
    }
  }


}