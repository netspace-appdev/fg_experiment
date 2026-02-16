import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:toastification/toastification.dart';
import '../../controller/events_controller/events_controller.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'package:get/get.dart' as getX;

class HostAnEventScreen extends StatefulWidget {
  const HostAnEventScreen({super.key});

  @override
  State<HostAnEventScreen> createState() => _HostAnEventScreenState();
}

class _HostAnEventScreenState extends State<HostAnEventScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final EventsController eventsController = Get.find();
  final formKey = GlobalKey<FormState>();
  DateTime selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    if (eventsController.fieldsList.isEmpty) {
      addField(context); // Call to add the first field
    }
    eventsController.currentDate.value;
    eventsController.currentTime.value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
    });
    super.initState();
  }

  /// todo : 14/11/2024 code commit date and time function
  // void _selectDate(
  //     BuildContext context, RxString controller) async {
  //   final DateTime? picked = await showDatePicker(
  //     context: context,
  //     initialDate: selectedDate,
  //     firstDate: DateTime(2000),
  //     lastDate: DateTime(2101),
  //   );
  //   if (picked != null && picked != selectedDate) {
  //     selectedDate = picked;
  //     setState(() {
  //       // Update the specific controller with the selected date
  //       controller.value = DateFormat('dd/MM/yyyy').format(selectedDate);
  //       printMyLog('text===>$controller');
  //     });
  //   }
  // }
  //
  // Future<void> _selectTime(
  //     BuildContext context, RxString time) async {
  //   final TimeOfDay? picked = await showTimePicker(
  //     context: context,
  //     initialTime: _selectedTime,
  //   );
  //   if (picked != null && picked != _selectedTime) {
  //     _selectedTime = picked;
  //     setState(() {
  //       // Update the specific controller with the formatted time
  //       time.value = _formatTime(picked);
  //       printMyLog('time=======>$time');
  //     });
  //   }
  // }

  /// todo : 14/11/2024 new code commit date and time function
  // void _selectDate(BuildContext context, int index) async {
  //   final DateTime? picked = await showDatePicker(
  //     context: context,
  //     initialDate: selectedDate,
  //     firstDate: DateTime(2000),
  //     lastDate: DateTime(2101),
  //   );
  //   if (picked != null) {
  //     selectedDate = picked;
  //     setState(() {
  //       eventsController.currentDates1[index].value = DateFormat('dd/MM/yyyy').format(selectedDate);
  //       printMyLog('currentDates1===>${eventsController.currentDates1[index].value}');
  //     });
  //   }
  // }
  void _selectDate(BuildContext context, int index) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      selectedDate = picked;
      String formattedDate = DateFormat('MM/dd/yyyy').format(selectedDate);

      // Store in the appropriate RxString based on the index
      if (index == 0) {
        eventsController.preferredDate.value = formattedDate;
        printMyLog('date 0===>${eventsController.preferredDate.value}');
      } else if (index == 1) {
        eventsController.preferredDate1.value = formattedDate;
        printMyLog('date 1===>${eventsController.preferredDate1.value}');
      } else if (index == 2) {
        eventsController.preferredDate2.value = formattedDate;
        printMyLog('date 2===>${eventsController.preferredDate2.value}');
      }

      setState(() {}); // Only if setState is needed; otherwise, it can be omitted if you're using `Obx`.
    }
  }

  // Future<void> _selectTime(BuildContext context, int index) async {
  //   final TimeOfDay? picked = await showTimePicker(
  //     context: context,
  //     initialTime: _selectedTime,
  //   );
  //   if (picked != null) {
  //     _selectedTime = picked;
  //     setState(() {
  //       eventsController.currentTimes1[index].value = _formatTime(picked);
  //     });
  //   }
  // }
  Future<void> _selectTime(BuildContext context, int index) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      _selectedTime = picked;

      // String formattedDate = _formatTime(_selectedTime);
      String formattedDate = formatTimeOfDay(_selectedTime);
      if (index == 0) {
        eventsController.preferredTime.value = formattedDate;
        printMyLog('time 0===>${eventsController.preferredTime.value}');
      } else if (index == 1) {
        eventsController.preferredTime1.value = formattedDate;
        printMyLog('time 1===>${eventsController.preferredTime1.value}');
      } else if (index == 2) {
        eventsController.preferredTime2.value = formattedDate;
        printMyLog('time 2===>${eventsController.preferredTime2.value}');
      }
      setState(() {});
    }
  }

  // String _formatTime(TimeOfDay time) {
  //   final hour = time.hour.toString().padLeft(2, '0');
  //   final minute = time.minute.toString().padLeft(2, '0');
  //   return '$hour:$minute';
  //
  // }

  String formatTimeOfDay(TimeOfDay tod) {
    final now = new DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    final format = DateFormat.jm(); //"6:00 AM"
    return format.format(dt);
  }

  //scroll code
  void _startAnimating() {
    // Method to reset scroll position if called later
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(10); // Reset scroll position to top
    }
  }

  //scroll code
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void addField(BuildContext context) {
    if (eventsController.fieldCounter < eventsController.maxAdditionalFields) {
      eventsController.addNewDateAndTimeField();
      eventsController.fieldCounter++;
    } else {
      // Show toast
      printMyLog('date 00===>${eventsController.preferredDate.value}');
      printMyLog('date 01===>${eventsController.preferredDate1.value}');
      printMyLog('date 02===>${eventsController.preferredDate2.value}');

      printMyLog('time 0===>${eventsController.preferredTime.value}');
      printMyLog('time 0===>${eventsController.preferredTime1.value}');
      printMyLog('time 0===>${eventsController.preferredTime2.value}');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        toastification.show(
          type: ToastificationType.warning,
          style: ToastificationStyle.flatColored,
          description: const Text('You can only add up to two additional date/time fields.'),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: const BorderSide(color: Colors.orange, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(
            color: Colors.orange,
            linearMinHeight: 4.h,
          ),
          icon: const Icon(Icons.warning_rounded, color: Colors.orange),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Do any cleanup if necessary
        // If you need to prevent any action when back is pressed, return false
        return true; // Allow the back action
      },
      child: Scaffold(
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
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                verSpace(30.h),
                InkWell(
                  onTap: () {},
                  child: Container(
                    width: double.infinity,
                    height: 471.h,
                    color: black131313,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        getCustomText(
                          StringFile.hostAnEvent,
                          35.sp,
                          whiteColor,
                          weight: FontWeight.w500,
                        ),
                        verSpace(10.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14.0.h),
                          child: getCustomText(
                            StringFile.see.toUpperCase(),
                            30.sp,
                            whiteColor,
                            textAlign: TextAlign.center,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                verSpace(40.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      getCustomText(
                        StringFile.personalInfo,
                        20.sp,
                        black131313,
                      ),
                      verSpace(20.h),
                      PersonalInfoTextField(
                        validator: (value) => getEmailValidation(value),
                        title: StringFile.emailAddress,
                        hintText: StringFile.enterEmailAddress,
                        controller: eventsController.emailAddressController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      verSpace(40.h),
                      PersonalInfoTextField(
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'first Name is required';
                          }
                          return null;
                        },
                        title: StringFile.fullName,
                        hintText: StringFile.fullNameHintText,
                        controller: eventsController.fullNameController,
                        keyboardType: TextInputType.name,
                      ),
                      verSpace(40.h),
                      PersonalInfoTextField(
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'company is required';
                          }
                          return null;
                        },
                        title: StringFile.company,
                        hintText: StringFile.companyNameHintText,
                        controller: eventsController.companyNameController,
                      ),
                      verSpace(40.h),
                      PersonalInfoTextField(
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'phone is required';
                          }
                          return null;
                        },
                        title: StringFile.phone,
                        hintText: StringFile.phoneNumberHintText,
                        controller: eventsController.phoneNumberController,
                        keyboardType: TextInputType.phone,
                      ),
                      verSpace(50.h),
                      getCustomText(
                        StringFile.dateAndTime1,
                        20.sp,
                        black131313,
                      ),
                      verSpace(20.h),
                      // ...eventsController.fieldsList,
                      Column(
                        children: List.generate(
                          eventsController.fieldCounter,
                          (index) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                getCustomText(
                                  '${StringFile.preferredTitleDate} ${index + 1}',
                                  15.sp,
                                  black131313,
                                  weight: FontWeight.w500,
                                ),
                                verSpace(10.h),
                                InkWell(
                                  onTap: () => _selectDate(context, index),
                                  child: Obx(() {
                                    // Display the correct date based on index
                                    String dateText = '';
                                    if (index == 0) {
                                      dateText = eventsController.preferredDate.value;
                                    } else if (index == 1) {
                                      dateText = eventsController.preferredDate1.value;
                                    } else if (index == 2) {
                                      dateText = eventsController.preferredDate2.value;
                                    }
                                    return Container(
                                      padding: EdgeInsets.symmetric(horizontal: 10.0.w),
                                      height: 50.h,
                                      width: 180.w,
                                      color: Colors.grey.shade200,
                                      child: Row(
                                        children: [
                                          Text(dateText.isEmpty ? '' : dateText),
                                          Spacer(),
                                          Icon(Icons.keyboard_arrow_down_rounded),
                                        ],
                                      ),
                                    );
                                  }),
                                ),
                                verSpace(40.h),
                                getCustomText(
                                  '${StringFile.preferredTitleTime} ${index + 1}',
                                  15.sp,
                                  black131313,
                                  weight: FontWeight.w500,
                                ),
                                verSpace(10.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => _selectTime(context, index),
                                        child: Obx(() {
                                          String dateText = '';
                                          if (index == 0) {
                                            dateText = eventsController.preferredTime.value;
                                          } else if (index == 1) {
                                            dateText = eventsController.preferredTime1.value;
                                          } else if (index == 2) {
                                            dateText = eventsController.preferredTime2.value;
                                          }
                                          return Container(
                                            padding: EdgeInsets.symmetric(horizontal: 10.0.w),
                                            height: 50.h,
                                            width: double.infinity.w,
                                            color: Colors.grey.shade200,
                                            child: Row(
                                              children: [
                                                Text(dateText.isEmpty ? '' : dateText),
                                                Spacer(),
                                                Icon(Icons.keyboard_arrow_down_rounded),
                                              ],
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                    horSpace(10.w),
                                    if (index > 0)
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            eventsController.removeDateAndTimeField(index);
                                            eventsController.fieldCounter--;
                                          });
                                        },
                                        child: Icon(
                                          Icons.close,
                                          size: 20,
                                        ),
                                      ),
                                    // IconButton(
                                    //   icon: Icon(Icons.close),
                                    //   onPressed: () {
                                    //     setState(() {
                                    //       eventsController.removeDateAndTimeField(index);
                                    //       eventsController.fieldCounter--;
                                    //     });
                                    //   },
                                    // ),
                                  ],
                                ),
                                verSpace(40.h),
                              ],
                            );
                          },
                        ),
                      ),
                      verSpace(10.h),
                      CustomAppButton(
                        text: StringFile.addMore,
                        color: black131313,
                        textColor: backgroundColor,
                        buttonTapped: () {
                          setState(() {
                            addField(context);
                          });
                        },
                      ),
                      verSpace(40.h),
                      PersonalInfoTextField(
                        validator: (value) {
                          // Check if the value is empty
                          if (value?.isEmpty ?? true) {
                            return 'Participant count is required';
                          }

                          // Check if the value is a valid number
                          final number = num.tryParse(value!);
                          if (number == null) {
                            return 'participantCount must be a `number` type, but the final value\nwas: `NaN` (cast from the value `"${eventsController.participantCountController.text}"`).';
                          }

                          return null; // Return null if the input is valid
                        },
                        title: StringFile.participantCount,
                        hintText: StringFile.participantCountHintText,
                        controller: eventsController.participantCountController,
                        keyboardType: TextInputType.number,
                      ),
                      verSpace(50.h),
                      getCustomText(
                        StringFile.facility,
                        22.sp,
                        black131313,
                        weight: FontWeight.w500,
                      ),
                      verSpace(20.h),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                      child: commonText(StringFile.drinks, FontWeight.w600),
                    ),
                    Row(
                      children: [
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: true,
                            groupValue: eventsController.selectDrinkValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectDrinkValue.value = value!;
                              });
                            }),
                        commonText(StringFile.yes, FontWeight.w400),
                        horSpace(10.w),
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: false,
                            groupValue: eventsController.selectDrinkValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectDrinkValue.value = value!;
                              });
                            }),
                        commonText(StringFile.no, FontWeight.w400),
                      ],
                    ),
                    verSpace(5.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                      child: commonText(StringFile.food, FontWeight.w600),
                    ),
                    Row(
                      children: [
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: true,
                            groupValue: eventsController.selectFoodValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectFoodValue.value = value!;
                              });
                            }),
                        commonText(StringFile.yes, FontWeight.w400),
                        horSpace(10.w),
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: false,
                            groupValue: eventsController.selectFoodValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectFoodValue.value = value!;
                              });
                            }),
                        commonText(StringFile.no, FontWeight.w400),
                      ],
                    ),
                    verSpace(5.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                      child: commonText(StringFile.privateGuided, FontWeight.w600),
                    ),
                    Row(
                      children: [
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: true,
                            groupValue: eventsController.selectPrivateGuidedValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectPrivateGuidedValue.value = value!;
                              });
                            }),
                        commonText(StringFile.yes, FontWeight.w400),
                        horSpace(10.w),
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: false,
                            groupValue: eventsController.selectPrivateGuidedValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectPrivateGuidedValue.value = value!;
                              });
                            }),
                        commonText(StringFile.no, FontWeight.w400),
                      ],
                    ),
                    verSpace(5.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                      child: commonText(StringFile.onSiteDj, FontWeight.w600),
                    ),
                    Row(
                      children: [
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: true,
                            groupValue: eventsController.selectOnSiteDjValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectOnSiteDjValue.value = value!;
                              });
                            }),
                        commonText(StringFile.yes, FontWeight.w400),
                        horSpace(10.w),
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: false,
                            groupValue: eventsController.selectOnSiteDjValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectOnSiteDjValue.value = value!;
                              });
                            }),
                        commonText(StringFile.no, FontWeight.w400),
                      ],
                    ),
                    verSpace(5.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                      child: commonText(StringFile.backgroundLoungeMusic, FontWeight.w600),
                    ),
                    Row(
                      children: [
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: true,
                            groupValue: eventsController.selectBackgroundValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectBackgroundValue.value = value!;
                              });
                            }),
                        commonText(StringFile.yes, FontWeight.w400),
                        horSpace(10.w),
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: false,
                            groupValue: eventsController.selectBackgroundValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectBackgroundValue.value = value!;
                              });
                            }),
                        commonText(StringFile.no, FontWeight.w400),
                      ],
                    ),
                    verSpace(5.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                      child: commonText(StringFile.personalized, FontWeight.w600),
                    ),
                    Row(
                      children: [
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: true,
                            groupValue: eventsController.selectPersonalizedValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectPersonalizedValue.value = value!;
                              });
                            }),
                        commonText(StringFile.yes, FontWeight.w400),
                        horSpace(10.w),
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: false,
                            groupValue: eventsController.selectPersonalizedValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectPersonalizedValue.value = value!;
                              });
                            }),
                        commonText(StringFile.no, FontWeight.w400),
                      ],
                    ),
                    verSpace(5.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                      child: commonText(StringFile.projector, FontWeight.w600),
                    ),
                    Row(
                      children: [
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: true,
                            groupValue: eventsController.selectProjectorValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectProjectorValue.value = value!;
                              });
                            }),
                        commonText(StringFile.yes, FontWeight.w400),
                        horSpace(10.w),
                        Radio<bool>(
                            activeColor: colorBlue,
                            value: false,
                            groupValue: eventsController.selectProjectorValue.value,
                            onChanged: (value) {
                              setState(() {
                                eventsController.selectProjectorValue.value = value!;
                              });
                            }),
                        commonText(StringFile.no, FontWeight.w400),
                      ],
                    ),
                  ],
                ),
                verSpace(50.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PersonalInfoTextField(
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'other Notes is required';
                          }
                          return null;
                        },
                        title: StringFile.otherNote,
                        hintText: StringFile.otherNoteHintText,
                        controller: eventsController.otherNoteController,
                      ),
                      verSpace(30.h),
                      CustomAppButton(
                        text: StringFile.submit.toUpperCase(),
                        color: black131313,
                        textColor: backgroundColor,
                        buttonTapped: () {
                          printMyLog("date====>${eventsController.preferredDate.value}");
                          printMyLog("time====>${eventsController.preferredTime.value}");

                          printMyLog("date1====>${eventsController.preferredDate1.value}");
                          printMyLog("time1====>${eventsController.preferredTime1.value}");

                          printMyLog("date2====>${eventsController.preferredDate2.value}");
                          printMyLog("time2====>${eventsController.preferredTime2.value}");
                          if (formKey.currentState?.validate() ?? false) {
                            eventsController.hostAnEventApi(context);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                verSpace(40.h),
                const FooterBarMobile(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget commonText(String title, FontWeight weight) {
    return getCustomText(
      title,
      17.sp,
      black131313,
      weight: weight,
    );
  }
}
