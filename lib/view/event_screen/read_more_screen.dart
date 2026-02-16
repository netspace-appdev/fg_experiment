import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/utils/widgets/button.dart';
import '../../controller/events_controller/events_controller.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';

class ReadMoreScreen extends StatefulWidget {
  const ReadMoreScreen({super.key});

  @override
  State<ReadMoreScreen> createState() => _ReadMoreScreenState();
}

class _ReadMoreScreenState extends State<ReadMoreScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final EventsController eventsController = Get.put(EventsController());
  final ScrollController _scrollController = ScrollController();
  int? eventId;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      eventsController.isActive.value = true;
      eventId = Get.arguments['eventId'];
      printMyLog("eventId===>$eventId");
      eventsController.getEventsDetailsCall(eventId);
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
    });
  }

  //scroll code
  void _startAnimating() {
    // Method to reset scroll position if called later
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(10); // Reset scroll position to top
    }
  }

  String dateDifference = '';
  //scroll code
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Retrieve the startDate from the model
    String formatDate(String dateString) {
      DateTime dateTime = DateTime.parse(dateString).toLocal(); // Convert to local time if needed
      return DateFormat('MMMM d, yyyy \'at\' h:mm a').format(dateTime);
    }

    String formatTime(String dateString, String endTime) {
      DateTime dateTime = DateTime.parse(dateString).toLocal();
      DateTime endDateTime = DateTime.parse(endTime).toLocal();
      return "${DateFormat('h:mm a').format(dateTime)} - ${DateFormat('h:mm a').format(endDateTime)}";
    }

    // Function to calculate the difference in days between two dates
    String calculateDateDifference(DateTime startDate, DateTime endDate) {
      int diffInDays = endDate.difference(startDate).inDays;
      return '$diffInDays days';
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      key: _scaffoldKey,
      appBar: CommonAppBar1(
        scaffoldKey: _scaffoldKey,
        scrollController: _scrollController,
      ),
      drawer: Drawer(
        width: double.infinity,
        backgroundColor: black131313,
        child: const DrawerOpen(),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Obx(
          () {
            String? startDateString = EventsController.to.eventsDetailsModel.value.data?.startDate;
            String? endDateString = EventsController.to.eventsDetailsModel.value.data?.endDate;

            // Format the start and end dates
            String formattedStartDate = startDateString != null ? formatDate(startDateString) : '';

            printMyLog("dateAndTime======>$formattedStartDate");

            String timeStartEnd = '';
            if (startDateString != null && endDateString != null) {
              DateTime startDate = DateTime.parse(startDateString).toLocal();
              DateTime endDate = DateTime.parse(endDateString).toLocal();
              dateDifference = calculateDateDifference(startDate, endDate);
              timeStartEnd = formatTime(startDateString, endDateString);
            }
            return (eventsController.isActive.value)
                ? Container(
                    height: 600.h,
                    alignment: Alignment.center,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: colorBlue,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            verSpace(20.h),
                            // InkWell(
                            //   onTap: () {
                            //     Get.back();
                            //     // Get.to(const DateScreen());
                            //   },
                            //   child: const Icon(
                            //     Icons.arrow_back_sharp,
                            //   ),
                            // ),
                            Row(
                              children: [
                                CustomAppButton(
                                  text: StringFile.back,
                                  color: backgroundColor,
                                  horizontal: 30.w,
                                  height: 35.h,
                                  textColor: black131313,
                                  buttonTapped: () {
                                    Get.back();
                                  },
                                  checkVertical: true,
                                  border: Border.all(color: lightBlack),
                                ),
                              ],
                            ),
                            verSpace(30.h),
                            getCustomText(
                              EventsController.to.eventsDetailsModel.value.data?.title ?? '',
                              18.sp,
                              black131313,
                              weight: FontWeight.w600,
                            ),
                            verSpace(15.h),
                            getCustomText(
                              "$formattedStartDate / ${EventsController.to.eventsDetailsModel.value.data?.location}",
                              18.sp,
                              black131313,
                              // weight: FontWeight.w500,
                            ),
                            verSpace(40.h),
                            SizedBox(
                              width: double.infinity,
                              height: 215.h,
                              child: Image.network(
                                "$imageUri/${EventsController.to.eventsDetailsModel.value.data?.image}",
                                fit: BoxFit.cover,
                              ),
                            ),
                            verSpace(40.h),

                            getCustomText(
                              EventsController.to.eventsDetailsModel.value.data?.description ?? '',
                              16.sp,
                              black131313,
                              // weight: FontWeight.w500,
                              textAlign: TextAlign.start,
                            ),
                            verSpace(40.h),
                            getCustomText(
                              StringFile.eventsDetails,
                              23.sp,
                              black131313,
                            ),
                            verSpace(15.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                getCustomText(StringFile.hostName, 17.sp, black131313, weight: FontWeight.w600, textAlign: TextAlign.start),
                                Expanded(
                                  child: getCustomText(
                                    EventsController.to.eventsDetailsModel.value.data?.hostname ?? '',
                                    17.sp,
                                    black131313,
                                    textAlign: TextAlign.start,
                                    maxLines: 2, // Limit to 2 lines
                                    overflow: TextOverflow.ellipsis, // Add ellipsis if text exceeds
                                  ),
                                ),
                              ],
                            ),
                            verSpace(10.h),
                            Row(
                              children: [
                                getCustomText(
                                  StringFile.timeTitle,
                                  17.sp,
                                  black131313,
                                  weight: FontWeight.w600,
                                ),
                                getCustomText(
                                  timeStartEnd,
                                  16.sp,
                                  black131313,
                                  // weight: FontWeight.w500,
                                ),
                              ],
                            ),
                            verSpace(10.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                getCustomText(
                                  StringFile.location,
                                  17.sp,
                                  black131313,
                                  weight: FontWeight.w600,
                                ),
                                Expanded(
                                  child: getCustomText(
                                    EventsController.to.eventsDetailsModel.value.data?.location ?? '',
                                    17.sp,
                                    maxLines: 5,
                                    black131313,
                                  ),
                                ),
                              ],
                            ),
                            verSpace(10.h),
                            Row(
                              children: [
                                getCustomText(
                                  StringFile.tickets,
                                  17.sp,
                                  black131313,
                                  weight: FontWeight.w600,
                                ),
                                getCustomText(
                                  "${EventsController.to.eventsDetailsModel.value.data?.availableTickets ?? 0}",
                                  17.sp,
                                  black131313,
                                  // weight: FontWeight.w500,
                                ),
                              ],
                            ),
                            verSpace(10.h),
                            Row(
                              children: [
                                getCustomText(
                                  "${StringFile.price}: ",
                                  17.sp,
                                  black131313,
                                  weight: FontWeight.w600,
                                ),
                                getCustomText(
                                  EventsController.to.eventsDetailsModel.value.data?.prize ?? '',
                                  17.sp,
                                  black131313,
                                ),
                              ],
                            ),
                            verSpace(10.h),
                            Row(
                              children: [
                                getCustomText(
                                  "${StringFile.additionalInfo}: ",
                                  17.sp,
                                  black131313,
                                  weight: FontWeight.w600,
                                ),
                                Expanded(
                                  child: getCustomText(
                                    EventsController.to.eventsDetailsModel.value.data?.additionalInfo ?? '',
                                    17.sp,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    black131313,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      verSpace(150.h),
                      const FooterBarMobile(),
                    ],
                  );
          },
        ),
      ),
    );
  }
}
