import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/controller/events_controller/event_controller_v1.dart';
import 'package:shaerylproject/controller/events_controller/events_controller.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/view/video_player_screen/video_player_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'dart:ui' as ui;
import '../../controller/museum_controller/museum_controller_v1.dart';
import '../../utils/constants/constants.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'package:get/get.dart' as getX;


class EventScreen extends StatefulWidget {
  const EventScreen({super.key});

  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final EventsController eventsController = Get.put(EventsController());
  final ScrollController _scrollController = ScrollController();


  final EventControllerV1 eventControllerV1 =Get.find();
  double getTextWidth(String text, TextStyle style) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: ui.TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity);

    return textPainter.size.width;
  }

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    // eventsController.getEventsListCall(eventsController.selectedText.value);
    //   eventsController.isActive.value = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      stopActivity();
      eventsController.isActive.value = true;
      eventsController.getEventsListCall(eventsController.selectedText.value);
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
    });

    super.initState();
  }

  //scroll code
  void _startAnimating() {
    // Method to reset scroll position if called later
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(10); // Reset scroll position to top
    }
  }

  void stopActivity() {
    // Your activity stop logic here
    /*setState(() {
      final videoController = museumController.videoPlayerController;
      if (videoController != null && videoController.value.isInitialized) {
        if (videoController.value.isPlaying) {
          videoController.pause();
        } else {}
      } else {
        // Handle the case where the controller is null or not initialized
        printMyLog('VideoPlayerController is either null or not initialized.');
      }
    });*/
  }

  //scroll code
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        stopActivity();
        return true;
      },
      child: Obx((){
        return Scaffold(
          backgroundColor: backgroundColor,
          key: _scaffoldKey,
          appBar:eventControllerV1.isFullScreenMain.value?null:  CommonAppBar1(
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
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                 Visibility(
                   visible: eventControllerV1.isFullScreenMain.value?false:true,
                   child: Column(
                     children: [
                       verSpace(30.h),
                       Container(
                         width: double.infinity,
                         height: 425.h,
                         color: black131313,
                         child: Column(
                           mainAxisAlignment: MainAxisAlignment.center,
                           children: [
                             getCustomText(
                               StringFile.events.toUpperCase(),
                               35.sp,
                               whiteColor,
                               // weight: FontWeight.w500,
                             ),
                             verSpace(10.h),
                             getCustomText(
                               StringFile.theFutureGrailExperience,
                               35.sp,
                               whiteColor,
                               textAlign: TextAlign.center,
                               // weight: FontWeight.w500,
                             ),
                           ],
                         ),
                       ),
                       verSpace(30.h),
                       Padding(
                         padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                         child: Obx(
                               () => Row(
                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                             children: List.generate(
                               eventsController.eventsList.length,
                                   (index) {
                                 final String text = eventsController.eventsList[index];
                                 final TextStyle textStyle = TextStyle(
                                   fontSize: 18.sp,
                                   color: eventsController.selected.value == index ? black131313 : taupeGray,
                                 );
                                 final double textWidth = getTextWidth(text, textStyle);
                                 return InkWell(
                                   // onTap: () {
                                   //   eventsController.selected.value = index;
                                   //   eventsController.selectedText.value =
                                   //       eventsController.select[index];
                                   //   printMyLog("EventsValue=====>${eventsController.selectedText.value}");
                                   //   eventsController.getEventsListCall(eventsController.selectedText.value);
                                   //     eventsController.isActive.value = true;
                                   //
                                   // },
                                   onTap: () {
                                     // Update the selected index and text
                                     eventsController.selected.value = index;
                                     eventsController.selectedText.value = eventsController.select[index];
                                     printMyLog("EventsValue=====>${eventsController.selectedText.value}");

                                     // Set loading state to true
                                     eventsController.isActive.value = true;

                                     // Call the API to get events
                                     eventsController.getEventsListCall(eventsController.selectedText.value).then((_) {
                                       // Once the API call is completed, you can set isActive to false if needed
                                       eventsController.isActive.value = false; // Set to false after the API call completes
                                     }).catchError((error) {
                                       // Handle any errors here
                                       eventsController.isActive.value = false; // Ensure loading is stopped even on error
                                       printMyLog("Error fetching events: $error");
                                     });
                                   },
                                   child: Column(
                                     children: [
                                       getCustomText(
                                         text,
                                         18.sp,
                                         eventsController.selected.value == index ? black131313 : taupeGray,
                                       ),
                                       Container(
                                         color: eventsController.selected.value == index ? Colors.black : Colors.transparent,
                                         width: textWidth,
                                         height: 2.h,
                                       )
                                     ],
                                   ),
                                 );
                               },
                             ),
                           ),
                         ),
                       ),
                       Container(
                         color: colorBlack26,
                         width: double.infinity.w,
                         height: 1.h,
                       ),
                       verSpace(30.h),
                       Obx(
                             () {
                           return (eventsController.isActive.value)
                               ? Container(
                             height: 300.h,
                             alignment: Alignment.center,
                             child: CircularProgressIndicator(
                               color: colorBlue,
                               strokeWidth: 2,
                             ),
                           )
                               : SizedBox(
                             height: (EventsController.to.eventsListModel.value.data?.list?.isEmpty ?? true) ? 200.h : 450.h,
                             width: double.infinity,
                             child: (EventsController.to.eventsListModel.value.data?.list?.isEmpty ?? true)
                                 ? SizedBox(
                               height: 250.h,
                               child: Center(
                                 child: getCustomText(
                                   StringFile.noDataAvailable,
                                   18.sp,
                                   black131313,
                                 ),
                               ),
                             )
                                 : Padding(
                               padding: EdgeInsets.only(left: 16.w, right: 00.w),
                               child: PageView.builder(
                                 itemCount: EventsController.to.eventsListModel.value.data?.list?.length,
                                 scrollDirection: Axis.horizontal,
                                 itemBuilder: (context, index) {
                                   // String? startDateString =
                                   //     "${EventsController.to.eventsListModel.value.data?.list?[index].startDate}";
                                   String? startDateString = "${EventsController.to.eventsListModel.value.data?.list?[index].startDate}";
                                   String? endDateString = "${EventsController.to.eventsListModel.value.data?.list?[index].endDate}";

                                   // Format the date range
                                   String formattedDateRange = eventsController.formatDateRange(startDateString, endDateString);
                                   return Padding(
                                     padding: const EdgeInsets.only(right: 16.0),
                                     child: SizedBox(
                                       height: 450.h,
                                       width: double.infinity,
                                       child: Column(
                                         crossAxisAlignment: CrossAxisAlignment.start,
                                         children: [
                                           SizedBox(
                                             width: double.infinity,
                                             height: 215.h,
                                             child: Image.network(
                                               "$imageUri/${EventsController.to.eventsListModel.value.data?.list?[index].image}",
                                               fit: BoxFit.cover,
                                               loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                                 if (loadingProgress == null) return child;
                                                 return Center(
                                                   child: CircularProgressIndicator(
                                                     color: colorBlue,
                                                     value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                                   ),
                                                 );
                                               },
                                               errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                                                 return SizedBox(
                                                   height: 297.h,
                                                   width: 297.w,
                                                   child: Column(
                                                     mainAxisAlignment: MainAxisAlignment.center,
                                                     children: [
                                                       Row(
                                                         mainAxisAlignment: MainAxisAlignment.center,
                                                         children: [
                                                           Image.asset(
                                                             AppImages.brokenImage,
                                                             height: 40.h,
                                                             width: 40.w,
                                                           ),
                                                           horSpace(6.w),
                                                           const Text(
                                                             'Watch',
                                                             style: TextStyle(fontSize: 20),
                                                           ),
                                                         ],
                                                       ),
                                                     ],
                                                   ),
                                                 );
                                               },
                                             ),
                                           ),
                                           verSpace(15.h),
                                           getCustomText(
                                             formattedDateRange,
                                             // formatDate(startDateString),
                                             16.sp,
                                             black131313,
                                             weight: FontWeight.w500,
                                           ),
                                           verSpace(10.h),
                                           getCustomText(
                                             "${EventsController.to.eventsListModel.value.data?.list?[index].title}",
                                             18.sp,
                                             black131313,
                                             weight: FontWeight.w600,
                                             maxLines: 1,
                                             overflow: TextOverflow.ellipsis,
                                           ),
                                           verSpace(10.h),
                                           Expanded(
                                             child: getCustomText(
                                               "${EventsController.to.eventsListModel.value.data?.list?[index].description}",
                                               16.sp,
                                               taupeGray,
                                               weight: FontWeight.w500,
                                               maxLines: 3,
                                               overflow: TextOverflow.ellipsis,
                                             ),
                                           ),
                                           CustomAppButton(
                                             text: StringFile.readMore,
                                             color: black131313,
                                             textColor: backgroundColor,
                                             buttonTapped: () {
                                               Get.toNamed(
                                                 Pages.routeEventsReadMoreScreen,
                                                 arguments: {
                                                   'eventId': EventsController.to.eventsListModel.value.data?.list?[index].id,
                                                 },
                                               );
                                               stopActivity();
                                             },
                                           ),
                                         ],
                                       ),
                                     ),
                                   );
                                 },
                               ),
                             ),
                           );
                         },
                       ),
                       verSpace(50.h),
                     ],
                   ),
                 ),
                  Visibility(
                    visible: eventControllerV1.isFullScreenMain.value?false:true,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: Column(
                        children: [
                          getIvyPrestoCustomText(StringFile.venue.toUpperCase(), 35.sp, black131313, weight: FontWeight.w300),
                          verSpace(10.h),
                          getCustomText(StringFile.venueText, 15.sp, black131313, textAlign: TextAlign.center),
                          verSpace(50.h),
                          Container(
                            height: 520.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4.r),
                              image: DecorationImage(
                                image: AssetImage(AppImages.venueImage),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          verSpace(10.h),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal:eventControllerV1.isFullScreenMain.value?0.0: 16.0.w),
                    child: Column(
                      children: [

                        /*Container(
                        height: 200.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: VideoScreen(
                          height: 200.h,
                          url: 'https://d3uwo5oqixn6qw.cloudfront.net/Skype_Video.mp4',
                        ),
                      ),*/
                        Stack(
                          children: [
                            SizedBox(
                              height: eventControllerV1.isFullScreenMain.value
                                  ? MediaQuery.of(context).size.height
                                  : 200.h, // normal height
                              width: eventControllerV1.isFullScreenMain.value
                                  ? MediaQuery.of(context).size.width
                                  : double.infinity,
                              child: YoutubePlayerScaffold(
                                controller: eventControllerV1.youtubeController,
                                aspectRatio: 16 / 9,
                                builder: (context, player) {
                                  return player;
                                },
                              ),
                            ),
                            Positioned(
                              bottom: 30,
                              //right: 160,
                              //left: 10,
                              right: 00,

                              child: IconButton(
                                icon: Icon(
                                  eventControllerV1.isFullScreenMain.value
                                      ? Icons.fullscreen_exit
                                      : Icons.fullscreen,
                                  color: Colors.white70,
                                  size: 28,
                                ),
                                onPressed: () {
                                  if (eventControllerV1.isFullScreenMain.value) {
                                    eventControllerV1.youtubeController.exitFullScreen();
                                  } else {
                                    eventControllerV1.youtubeController.enterFullScreen();
                                  }
                                },
                              ),
                            ),
                          ],
                        ),

                      ],
                    ),
                  ),
                 Visibility(
                   visible: eventControllerV1.isFullScreenMain.value?false:true,
                   child: Padding(
                       padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                       child:Column(
                         children: [
                           verSpace(10.h),
                           Container(
                             height: 310.h,
                             width: double.infinity,
                             decoration: BoxDecoration(
                               borderRadius: BorderRadius.circular(4.r),
                               image: DecorationImage(
                                 image: AssetImage(AppImages.venueImage1),
                                 fit: BoxFit.cover,
                               ),
                             ),
                           ),
                           verSpace(10.h),
                           Container(
                             height: 340.h,
                             width: double.infinity,
                             decoration: BoxDecoration(
                               borderRadius: BorderRadius.circular(4.r),
                               image: DecorationImage(
                                 image: AssetImage(AppImages.venueImage1),
                                 fit: BoxFit.cover,
                               ),
                             ),
                           ),
                           verSpace(10.h),
                           Container(
                             height: 158.h,
                             width: double.infinity,
                             decoration: BoxDecoration(
                               borderRadius: BorderRadius.circular(4.r),
                               image: DecorationImage(
                                 image: AssetImage(AppImages.venueImage1),
                                 fit: BoxFit.fill,
                               ),
                             ),
                           ),
                         ],
                       )
                   ),
                 ),
                 Visibility(
                   visible: eventControllerV1.isFullScreenMain.value?false:true,
                   child: Column(
                     children: [
                       verSpace(60.h),
                       Container(
                         width: double.infinity,
                         color: black131313,
                         child: Padding(
                           padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                           child: Column(
                             children: [
                               verSpace(30.h),
                               getCustomText(StringFile.ourFacilities, 30.sp, whiteColor, weight: FontWeight.w500),
                               verSpace(10.h),
                               getCustomText(StringFile.discoverAUnique, 20.sp, whiteColor, weight: FontWeight.w300),
                               verSpace(40.h),
                               Column(
                                 children: List.generate(
                                   6,
                                       (index) {
                                     return Container(
                                       margin: EdgeInsets.only(bottom: 45.h),
                                       width: double.infinity,
                                       decoration: BoxDecoration(
                                         borderRadius: BorderRadius.circular(2.r),
                                         border: Border.all(
                                           color: whiteColor,
                                         ),
                                       ),
                                       child: Column(
                                         children: [
                                           verSpace(25.h),
                                           Center(
                                             child: Image.asset(
                                               "${eventsController.ourFacilities[index]["image"]}",
                                               height: 65.h,
                                               width: 65.w,
                                             ),
                                           ),
                                           verSpace(15.h),
                                           getCustomText('${eventsController.ourFacilities[index]["text"]}', 19.sp, whiteColor, weight: FontWeight.w400, textAlign: TextAlign.center),
                                           verSpace(15.h),
                                           Padding(
                                             padding: EdgeInsets.symmetric(horizontal: 40.0.w),
                                             child: getCustomText('${eventsController.ourFacilities[index]["text1"]}', 15.sp, whiteColor, textAlign: TextAlign.center),
                                           ),
                                           verSpace(20.h),
                                         ],
                                       ),
                                     );
                                   },
                                 ),
                               )
                             ],
                           ),
                         ),
                       ),
                       verSpace(150.h),
                       Padding(
                         padding: EdgeInsets.symmetric(horizontal: 16.w),
                         child: Column(
                           children: [
                             getCustomText(
                               StringFile.customizeYour,
                               20.sp,
                               black131313,
                               weight: FontWeight.w500,
                             ),
                             verSpace(20.h),
                             Padding(
                               padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                               child: getCustomText(StringFile.tailoredToPerfection, 15.sp, dimGray, textAlign: TextAlign.center),
                             ),
                             verSpace(35.h),
                             CustomAppButton(
                               width: 280.w,
                               height: 50.h,
                               text: StringFile.hostAnEvent,
                               color: black131313,
                               textColor: backgroundColor,
                               buttonTapped: () {
                                 Get.toNamed(Pages.routeHostAnEventScreen);
                                 stopActivity();
                               },
                             ),
                           ],
                         ),
                       ),
                       verSpace(150.h),
                       Container(
                         width: double.infinity,
                         color: black131313,
                         child: Padding(
                           padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                           child: Column(
                             children: [
                               verSpace(100.h),
                               getIvyPrestoCustomText(StringFile.followOurJourney, 30.sp, whiteColor, weight: FontWeight.w600, letterSpacing: 2.3),
                               verSpace(10.h),
                               Center(
                                 child: getIvyPrestoCustomText(
                                   StringFile.stayConnected.toUpperCase(),
                                   17.sp,
                                   backgroundColor,
                                   weight: FontWeight.w400,
                                 ),
                               ),
                               verSpace(40.h),
                               TextFormField(
                                 controller: eventsController.emailController,
                                 validator: (value) => getEmailValidation(value),
                                 style: TextStyle(color: backgroundColor, fontSize: 14.sp, fontWeight: FontWeight.w400),
                                 keyboardType: TextInputType.emailAddress,
                                 decoration: InputDecoration(
                                   border: OutlineInputBorder(
                                     borderSide: BorderSide(
                                       color: whiteColor,
                                     ),
                                   ),
                                   errorBorder: OutlineInputBorder(
                                     borderSide: BorderSide(
                                       color: whiteColor,
                                     ),
                                   ),
                                   enabledBorder: OutlineInputBorder(
                                     borderSide: BorderSide(
                                       color: whiteColor,
                                     ),
                                   ),
                                   focusedBorder: OutlineInputBorder(
                                     borderSide: BorderSide(
                                       color: whiteColor,
                                     ),
                                   ),
                                   hintText: StringFile.enterYourEmail,
                                   hintStyle: TextStyle(
                                     color: Colors.white70,
                                     fontSize: 14.sp,
                                   ),
                                 ),
                               ),
                               verSpace(20.h),
                               CustomAppButton(
                                 height: 60.h,
                                 text: StringFile.subscribe.toUpperCase(),
                                 color: Colors.transparent,
                                 checkVertical: true,
                                 border: Border.all(color: whiteColor),
                                 textColor: backgroundColor,
                                 buttonTapped: () {
                                   if (formKey.currentState?.validate() ?? false) {
                                     eventsController.subscribeApi(context);
                                   }
                                 },
                               ),
                               verSpace(100.h),
                             ],
                           ),
                         ),
                       ),
                       verSpace(30.h),
                       Padding(
                         padding: EdgeInsets.symmetric(
                           horizontal: 16.w,
                         ),
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Center(
                               child: getIvyPrestoCustomText(
                                 StringFile.connectWithUs,
                                 32.sp,
                                 black131313,
                               ),
                             ),
                             verSpace(
                               20.h,
                             ),
                             getCustomText(
                               '${StringFile.email} : ',
                               18.sp,
                               black131313,
                               weight: FontWeight.w600,
                             ),
                             verSpace(15.h),
                             Column(
                               children: List.generate(
                                 eventsController.connectWithUsList.length,
                                     (index) {
                                   void email() async {
                                     final Uri emailUri = Uri(
                                       scheme: 'mailto',
                                       path: eventsController.connectWithUsList[index]['emailId'],
                                     );
                                     if (await canLaunch(emailUri.toString())) {
                                       await launch(emailUri.toString());
                                     } else {
                                       throw 'Could not launch $emailUri';
                                     }
                                   }

                                   return Padding(
                                     padding: EdgeInsets.only(bottom: 10.0.h),
                                     child: Row(
                                       crossAxisAlignment: CrossAxisAlignment.end,
                                       children: [
                                         SizedBox(
                                           width: 140.w,
                                           child: getCustomText(
                                             '${eventsController.connectWithUsList[index]['title']} : ',
                                             15.sp,
                                             black131313,
                                           ),
                                         ),
                                         InkWell(
                                           onTap: () => email(),
                                           child: getCustomText(
                                             eventsController.connectWithUsList[index]['emailId'],
                                             15.sp,
                                             black131313,
                                           ),
                                         ),
                                       ],
                                     ),
                                   );
                                 },
                               ),
                             ),
                             InkWell(
                               onTap: () {
                                 Get.toNamed(Pages.routeAboutUsPage);
                               },
                               child: getCustomText(
                                 StringFile.expertContacts,
                                 16.sp,
                                 black131313,
                                 weight: FontWeight.w500,
                                 textDecoration: TextDecoration.underline,
                                 decorationColor: black131313,
                                 decorationThickness: 1.5,
                               ),
                             ),
                             verSpace(
                               30.h,
                             ),
                             getCustomText(
                               StringFile.contactUs,
                               18.sp,
                               black131313,
                               weight: FontWeight.w600,
                             ),
                             verSpace(15.h),
                             Row(
                               children: [
                                 getCustomText(
                                   StringFile.phoneAndWhatsApp,
                                   15.sp,
                                   black131313,
                                 ),
                                 getCustomText(
                                   '+65 8803 2217',
                                   15.sp,
                                   black131313,
                                 ),
                               ],
                             ),
                             verSpace(10.h),
                             Text.rich(
                               textAlign: TextAlign.start,
                               TextSpan(
                                 children: [
                                   TextSpan(
                                     text: '${StringFile.address} : ',
                                     style: TextStyle(
                                       fontSize: 15.sp,
                                       color: black131313,
                                       fontWeight: FontWeight.w400,
                                     ),
                                   ),
                                   TextSpan(
                                     text: '100E Pasir Panjang Road B&D Building, #03-01/03-02 Singapore 118521',
                                     style: TextStyle(
                                       fontSize: 15.sp,
                                       color: black131313,
                                       fontWeight: FontWeight.w400,
                                     ),
                                   ),
                                 ],
                               ),
                             ),
                             verSpace(5.h),
                             getCustomText(
                               'Free Parking Available at Our Carpark',
                               13.sp,
                               black131313,
                             ),
                             verSpace(10.h),
                             InkWell(
                               onTap: () {
                                 Get.toNamed(Pages.routeAboutUsPage);
                               },
                               child: getCustomText(
                                 StringFile.expertContacts,
                                 16.sp,
                                 black131313,
                                 weight: FontWeight.w500,
                                 textDecoration: TextDecoration.underline,
                                 decorationColor: black131313,
                                 decorationThickness: 1.5,
                               ),
                             ),
                             verSpace(
                               30.h,
                             ),
                             getCustomText(
                               StringFile.visitUs,
                               18.sp,
                               black131313,
                               weight: FontWeight.w600,
                             ),
                             verSpace(10.h),
                             getCustomText(
                               StringFile.museumTours,
                               15.sp,
                               black131313,
                             ),
                             verSpace(10.h),
                             Row(
                               children: [
                                 getCustomText(
                                   StringFile.appointmentBooking,
                                   15.sp,
                                   black131313,
                                 ),
                                 horSpace(10.w),
                                 CustomAppButton(
                                   height: 36.h,
                                   horizontal: 15.w,
                                   checkVertical: true,
                                   text: StringFile.planYourVisit,
                                   color: black131313,
                                   textColor: backgroundColor,
                                   buttonTapped: () async {
                                     final url = StringFile.planYourVisitOpenLink;
                                     if (await canLaunch(url)) {
                                       await launch(url, forceWebView: true, enableJavaScript: true);
                                     } else {
                                       throw 'Could not launch $url';
                                     }
                                   },
                                 ),
                               ],
                             ),
                             verSpace(
                               30.h,
                             ),
                             getCustomText(
                               StringFile.officeHours,
                               18.sp,
                               black131313,
                               weight: FontWeight.w600,
                             ),
                             verSpace(10.h),
                             getCustomText(
                               StringFile.time,
                               15.sp,
                               black131313,
                             ),
                             verSpace(30.h),
                             getCustomText(
                               StringFile.duringLiveAuctions,
                               18.sp,
                               black131313,
                               weight: FontWeight.w600,
                             ),
                             verSpace(10.h),
                             getCustomText(
                               StringFile.time1,
                               15.sp,
                               black131313,
                             ),
                             verSpace(35.h),
                             Padding(
                               padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                               child: CustomAppButton(
                                 text: StringFile.goToOur,
                                 color: black131313,
                                 textColor: backgroundColor,
                                 buttonTapped: () {
                                   Get.toNamed(Pages.routeFaqPage);
                                 },
                               ),
                             ),
                           ],
                         ),
                       ),
                       verSpace(80.h),
                       const FooterBarMobile(),
                     ],
                   ),
                 )
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
