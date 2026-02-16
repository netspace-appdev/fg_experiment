import 'dart:io';
import 'package:country_code_picker_plus/country_code_picker_plus.dart' hide Country;

import 'package:country_picker/country_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../../controller/profile_controller/profile_controller.dart';
import '../../model/get_user_address_model/get_user_address_model.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'package:get/get.dart' as getX;

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final ScrollController _scrollController = ScrollController();
  final MyProfileController myProfileController = Get.put(MyProfileController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  ImagePicker picker = ImagePicker();
  File? image;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
      myProfileController.isKycAccessRefresh.value = true;
      myProfileController.getKycAccessTokenApi();
      myProfileController.isActive.value = true;
      myProfileController.profileApi();
      myProfileController.getCompanyListData();
      myProfileController.getUserAddress();
    });
    super.initState();
  }

  void _startAnimating() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(10);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  final List<String> items = ['Item 1', 'Item 2', 'Item 3', 'Item 4'];
  String? selectedValue;
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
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
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Obx(
                () {
                  return (myProfileController.isActive.value)
                      ? Container(
                          padding: EdgeInsets.only(top: MediaQuery.of(context).size.height / 2.5),
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator(
                            color: Color(0xff4285F4),
                            strokeWidth: 1.5,
                          ),
                        )
                      : Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.0.h),
                              child: Obx(
                                () => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    verSpace(60.h),
                                    Center(
                                      child: InkWell(
                                        splashColor: Colors.transparent,
                                        onTap: () {
                                          showModalBottomSheet(
                                            backgroundColor: whiteColor,
                                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(15))),
                                            context: context,
                                            builder: (context) {
                                              return Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  ListTile(
                                                    title: Center(
                                                      child: getCustomText(
                                                        'Upload Photo',
                                                        18.sp,
                                                        black131313,
                                                      ),
                                                    ),
                                                    trailing: InkWell(
                                                      child: const Icon(Icons.close),
                                                      onTap: () {
                                                        Get.back();
                                                      },
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                                    child: Container(
                                                      width: double.infinity,
                                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: black131313.withOpacity(0.04)),
                                                      child: Column(
                                                        children: [
                                                          InkWell(
                                                            splashColor: Colors.transparent,
                                                            onTap: () async {
                                                              XFile? file = await picker.pickImage(source: ImageSource.camera);
                                                              image = File(file!.path);

                                                              printMyLog("IMAGE PATH ${file.path}");
                                                              setState(() {});
                                                              Get.back();

                                                              if (image != null) {
                                                                String fileExtension = file.path.split('.').last.toLowerCase();
                                                                if (fileExtension == 'jpeg' || fileExtension == 'jpg' || fileExtension == 'png' || fileExtension == 'pdf') {
                                                                  setState(() {
                                                                    myProfileController.uploadImage(image!);
                                                                    printMyLog("selectedImages====>${myProfileController.selectedImages}");
                                                                  });
                                                                } else {
                                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                                    const SnackBar(
                                                                      content: Text('Document must be in PDF, JPEG, or PNG format'),
                                                                      backgroundColor: Colors.red,
                                                                    ),
                                                                  );
                                                                }
                                                              }
                                                            },
                                                            child: Padding(
                                                              padding: const EdgeInsets.only(left: 12, right: 12, top: 15, bottom: 5),
                                                              child: Row(
                                                                children: [
                                                                  getCustomText(
                                                                    'Take Photo',
                                                                    18.sp,
                                                                    black131313,
                                                                  ),
                                                                  const Spacer(),
                                                                  Icon(
                                                                    Icons.camera_alt_outlined,
                                                                    color: Colors.grey.shade600,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                          const Divider(
                                                            color: Colors.grey,
                                                            endIndent: 10,
                                                            indent: 10,
                                                          ),
                                                          InkWell(
                                                            splashColor: Colors.transparent,
                                                            onTap: () async {
                                                              XFile? file = await picker.pickImage(source: ImageSource.gallery);
                                                              image = File(file!.path);
                                                              setState(() {});
                                                              Get.back();
                                                              if (image != null) {
                                                                String fileExtension = file.path.split('.').last.toLowerCase();
                                                                if (fileExtension == 'jpeg' || fileExtension == 'jpg' || fileExtension == 'png' || fileExtension == 'pdf') {
                                                                  setState(() {
                                                                    myProfileController.uploadImage(image!);
                                                                    printMyLog("selectedImages====>${myProfileController.selectedImages}");
                                                                  });
                                                                } else {
                                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                                    const SnackBar(
                                                                      content: Text('Document must be in PDF, JPEG, or PNG format'),
                                                                      backgroundColor: Colors.red,
                                                                    ),
                                                                  );
                                                                }
                                                              }
                                                              printMyLog("IMAGE PATH ${file.path}");
                                                            },
                                                            child: Padding(
                                                              padding: const EdgeInsets.only(left: 12, right: 12, top: 5, bottom: 15),
                                                              child: Row(
                                                                children: [
                                                                  getCustomText(
                                                                    'Choose Photo',
                                                                    18.sp,
                                                                    black131313,
                                                                  ),
                                                                  const Spacer(),
                                                                  Icon(
                                                                    Icons.photo,
                                                                    color: Colors.grey.shade600,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(height: MediaQuery.of(context).size.height * 0.03),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                        child: Container(
                                          height: 120,
                                          width: 120,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white,
                                          ),
                                          child: ClipOval(
                                            child: image == null
                                                ? (MyProfileController.to.profileModel.value.data?.profilePicUrl == null || MyProfileController.to.profileModel.value.data?.profilePicUrl == "")
                                                    ? const Icon(
                                                        Icons.camera_alt_outlined,
                                                        color: Colors.grey,
                                                        size: 50,
                                                      )
                                                    : Image.network(
                                                        "$imageUri/${MyProfileController.to.profileModel.value.data?.profilePicUrl}",
                                                        fit: BoxFit.cover,
                                                        loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                                          if (loadingProgress == null) return child;
                                                          return Center(
                                                            child: CircularProgressIndicator(
                                                              value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                                            ),
                                                          );
                                                        },
                                                      )
                                                : Image.file(image!, fit: BoxFit.cover),
                                          ),
                                        ),
                                      ),
                                    ),
                                    verSpace(20.h),
                                    Center(
                                      child: getIvyPrestoCustomText(
                                        StringFile.myProfile,
                                        45.sp,
                                        black131313,
                                        weight: FontWeight.w600,
                                        letterSpacing: 2.1,
                                      ),
                                    ),
                                    verSpace(70.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        getCustomText(
                                          StringFile.identityVerification,
                                          16.sp,
                                          black131313,
                                          weight: FontWeight.w500,
                                        ),
                                        getCustomText(
                                          myProfileController.customMessage.value,
                                          16.sp,
                                          black131313,
                                        ),
                                      ],
                                    ),
                                    verSpace(5.h),
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.black, width: 3),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: LinearProgressIndicator(
                                          value: (myProfileController.percentage.value) / 100,
                                          backgroundColor: Colors.black,
                                          valueColor: const AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                          borderRadius: BorderRadius.circular(12),
                                          minHeight: 8.h,
                                        ),
                                      ),
                                    ),
                                    verSpace(20.h),
                                    if ((MyProfileController.to.profileModel.value.data?.kycStatus) == "Pending")
                                      Column(
                                        children: [
                                          Center(
                                            child: InkWell(
                                              onTap:() => myProfileController.launchSDK(myProfileController.emailAddressNameController.text, myProfileController.myMobileNumberController.text),
                                              child: getCustomText(
                                                StringFile.completeNowToBid,
                                                14.sp,
                                                black131313,
                                                textDecoration: TextDecoration.underline,
                                                decorationColor: black131313,
                                                decorationThickness: 1,
                                              ),
                                            ),
                                          ),
                                          verSpace(10.h),
                                          Center(
                                            child: getCustomText(StringFile.completeMessage, 14.sp, black131313, textAlign: TextAlign.center),
                                          ),
                                          Center(
                                            child: GestureDetector(
                                              onTap: () {
                                                _launchMailClient(StringFile.inTheEvent1);
                                              },
                                              child: getCustomText(
                                                StringFile.inTheEvent1,
                                                14.sp,
                                                black131313,
                                                textAlign: TextAlign.center,
                                                textDecoration: TextDecoration.underline,
                                                decorationColor: black131313,
                                                decorationThickness: 1,
                                              ),
                                            ),
                                          ),
                                          verSpace(10.h),
                                        ],
                                      ),
                                    verSpace(50.h),
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: 160.w,
                                          child: getCustomText(
                                            StringFile.basicInfo,
                                            20.sp,
                                            black131313,
                                            weight: FontWeight.w500,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            showDialog(
                                              barrierDismissible: false,
                                              context: context,
                                              builder: (context) {
                                                return Dialog(
                                                  backgroundColor: whiteColor,
                                                  alignment: Alignment.center,
                                                  insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  child: Container(
                                                    width: double.infinity,
                                                    padding: const EdgeInsets.all(20),
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                    child: SingleChildScrollView(
                                                      child: Form(
                                                        key: formKey,
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                            verSpace(15.h),
                                                            Center(
                                                              child: getCustomText(
                                                                StringFile.basicInfo,
                                                                25.sp,
                                                                black131313,
                                                                weight: FontWeight.w600,
                                                              ),
                                                            ),
                                                            verSpace(25.h),
                                                            PersonalInfoTextField(
                                                              validator: (value) {
                                                                if (value?.isEmpty ?? true) {
                                                                  return "First Name is required";
                                                                }
                                                                bool firstNameValid = RegExp(r'^[a-zA-Z]+$').hasMatch(value!);

                                                                if (!firstNameValid) {
                                                                  return "First Name should not contain special characters or numbers";
                                                                }

                                                                return null;
                                                              },
                                                              height: 3.h,
                                                              hintText: '',
                                                              controller: myProfileController.firstNameController,
                                                              focusedBorderColor: true,
                                                              enabledBorder: true,
                                                              fontWeight: FontWeight.w400,
                                                              title: StringFile.firstName,
                                                              titleTextShow: false,
                                                            ),
                                                            verSpace(25.h),
                                                            PersonalInfoTextField(
                                                              validator: (value) {
                                                                if (value?.isEmpty ?? true) {
                                                                  return "Last Name is required";
                                                                }
                                                                bool lastNameValid = RegExp(r'^[a-zA-Z]+$').hasMatch(value!);

                                                                if (!lastNameValid) {
                                                                  return "Last Name should not contain special characters or numbers";
                                                                }

                                                                return null;
                                                              },
                                                              height: 3.h,
                                                              hintText: '',
                                                              controller: myProfileController.lastNameController,
                                                              focusedBorderColor: true,
                                                              enabledBorder: true,
                                                              fontWeight: FontWeight.w400,
                                                              title: StringFile.lastName,
                                                              titleTextShow: false,
                                                            ),
                                                            verSpace(25.h),
                                                            PersonalInfoTextField(
                                                              validator: (value) {
                                                                if (value == null || value.isEmpty) {
                                                                  return 'Username is required';
                                                                } else if (value.length < 4) {
                                                                  return 'Username must be at least 4 characters';
                                                                }
                                                                return null;
                                                              },
                                                              height: 3.h,
                                                              hintText: '',
                                                              controller: myProfileController.userNameController,
                                                              focusedBorderColor: true,
                                                              enabledBorder: true,
                                                              fontWeight: FontWeight.w400,
                                                              title: StringFile.username,
                                                              titleTextShow: false,
                                                            ),
                                                            verSpace(25.h),
                                                            PersonalInfoTextField(
                                                              validator: (value) => getEmailValidation(value),
                                                              height: 3.h,
                                                              hintText: '',
                                                              controller: myProfileController.emailAddressNameController,
                                                              focusedBorderColor: true,
                                                              enabledBorder: true,
                                                              fontWeight: FontWeight.w400,
                                                              title: StringFile.emailAddress,
                                                              titleTextShow: false,
                                                            ),
                                                            verSpace(25.h),
                                                            StreamBuilder(
                                                                stream: myProfileController.dialCode.stream,
                                                                builder: (context, snapshot) {
                                                                  return PersonalInfoTextField(
                                                                    validator: (value) {
                                                                      if (value == null || value.isEmpty) {
                                                                        return 'Mobile Number is required';
                                                                      }
                                                                      return null;
                                                                    },
                                                                    height: 3.h,
                                                                    hintText: '',
                                                                    controller: myProfileController.myMobileNumberController,
                                                                    focusedBorderColor: true,
                                                                    enabledBorder: true,
                                                                    fontWeight: FontWeight.w400,
                                                                    title: StringFile.phone,
                                                                    titleTextShow: false,
                                                                    prefixIcon: CountryCodePicker(
                                                                      padding: EdgeInsets.only(right: 10.w, left: 10.w, top: 2),
                                                                      textStyle: TextStyle(
                                                                        color: black131313,
                                                                        fontSize: 14.sp,
                                                                      ),
                                                                      onChanged: (value) {
                                                                        myProfileController.dialCode.value = value.toString();

                                                                        printMyLog("value===1=$value");
                                                                      },
                                                                      initialSelection: myProfileController.dialCode.value,
                                                                      showCountryOnly: false,
                                                                      showOnlyCountryWhenClosed: false,
                                                                    ),
                                                                  );
                                                                }),
                                                            verSpace(30.h),
                                                            Row(
                                                              mainAxisAlignment: MainAxisAlignment.end,
                                                              children: [
                                                                Expanded(
                                                                  child: CustomAppButton(
                                                                    text: StringFile.cancel,
                                                                    color: whiteColor,
                                                                    textColor: black131313,
                                                                    border: Border.all(color: black131313),
                                                                    buttonTapped: () {
                                                                      Get.back();
                                                                    },
                                                                  ),
                                                                ),
                                                                horSpace(20.w),
                                                                Expanded(
                                                                  child: Obx(() => CustomAppButton(
                                                                        text: myProfileController.isSubmitting.value ? 'Submitting...' : StringFile.submitNow,
                                                                        color: black131313,
                                                                        textColor: backgroundColor,
                                                                        border: Border.all(color: black131313),
                                                                        buttonTapped: () {
                                                                          if (!myProfileController.isSubmitting.value && formKey.currentState?.validate() == true) {
                                                                            myProfileController.upDateApi(context);
                                                                            Get.back();
                                                                          }
                                                                        },
                                                                      )),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                          child: getCustomText(
                                            StringFile.editProfile,
                                            15.sp,
                                            darkGray,
                                            decorationColor: darkGray,
                                            decorationThickness: 1.5,
                                            textDecoration: TextDecoration.underline,
                                          ),
                                        ),
                                      ],
                                    ),
                                    verSpace(15.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 160.w,
                                          child: getCustomText(
                                            StringFile.firstName,
                                            14.sp,
                                            darkGray,
                                          ),
                                        ),
                                        Expanded(
                                          child: getCustomText(
                                            myProfileController.firstNameController.text,
                                            16.sp,
                                            black131313,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    verSpace(7.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 160.w,
                                          child: getCustomText(
                                            StringFile.lastName,
                                            14.sp,
                                            darkGray,
                                          ),
                                        ),
                                        Expanded(
                                          child: getCustomText(
                                            myProfileController.lastNameController.text,
                                            16.sp,
                                            black131313,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    verSpace(7.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 160.w,
                                          child: getCustomText(
                                            StringFile.username,
                                            14.sp,
                                            darkGray,
                                          ),
                                        ),
                                        Expanded(
                                          child: getCustomText(
                                            myProfileController.userNameController.text,
                                            16.sp,
                                            black131313,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    verSpace(7.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 160.w,
                                          child: getCustomText(
                                            StringFile.emailAddress,
                                            14.sp,
                                            darkGray,
                                          ),
                                        ),
                                        Expanded(
                                          child: getCustomText(
                                            myProfileController.emailAddressNameController.text,
                                            16.sp,
                                            black131313,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    verSpace(7.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 160.w,
                                          child: getCustomText(
                                            StringFile.phoneNumber,
                                            14.sp,
                                            darkGray,
                                          ),
                                        ),
                                        Expanded(
                                          child: Row(
                                            children: [
                                              getCustomText(
                                                myProfileController.dialCode.value,
                                                16.sp,
                                                black131313,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              getCustomText(
                                                ' ${myProfileController.myMobileNumberController.text}',
                                                16.sp,
                                                black131313,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    verSpace(70.h),
                                    getCustomText(
                                      StringFile.accountSecurity,
                                      20.sp,
                                      black131313,
                                      weight: FontWeight.w500,
                                    ),
                                    verSpace(25.h),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 165.w,
                                          child: getCustomText(
                                            StringFile.password,
                                            14.sp,
                                            darkGray,
                                          ),
                                        ),
                                        getCustomText(
                                          StringFile.passwordHintText,
                                          16.sp,
                                          darkGray,
                                        ),
                                      ],
                                    ),
                                    verSpace(65.h),
                                    Row(
                                      children: [
                                        InkWell(
                                          onTap: () {},
                                          child: getCustomText(
                                            StringFile.addressBook,
                                            20.sp,
                                            black131313,
                                            weight: FontWeight.w500,
                                          ),
                                        ),
                                        const Spacer(),
                                        InkWell(
                                          onTap: () {
                                            showDialog(
                                              barrierDismissible: false,
                                              context: context,
                                              builder: (context) {
                                                return Dialog(
                                                  backgroundColor: whiteColor,
                                                  alignment: Alignment.center,
                                                  insetPadding: EdgeInsets.symmetric(horizontal: 15.w),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                  child: Container(
                                                    width: double.infinity,
                                                    padding: const EdgeInsets.all(20),
                                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
                                                    child: SingleChildScrollView(
                                                      child: Form(
                                                        key: formKey,
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                            SizedBox(height: 15.h),
                                                            Center(
                                                              child: getCustomText(
                                                                StringFile.addressBook,
                                                                25.sp,
                                                                black131313,
                                                                weight: FontWeight.w600,
                                                              ),
                                                            ),
                                                            SizedBox(height: 25.h),
                                                            getCustomText(
                                                              StringFile.chooseAddressBook,
                                                              15.sp,
                                                              black131313,
                                                              weight: FontWeight.w600,
                                                            ),
                                                            SizedBox(
                                                              height: 3.h,
                                                            ),
                                                            DropdownButtonFormField2<String>(
                                                              isExpanded: true,
                                                              decoration: InputDecoration(
                                                                isDense: true,
                                                                contentPadding: EdgeInsets.zero,
                                                                border: OutlineInputBorder(
                                                                  borderRadius: BorderRadius.circular(15),
                                                                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                                                                ),
                                                              ),
                                                              hint: Text(
                                                                StringFile.selectAddressBook,
                                                                style: const TextStyle(
                                                                  fontSize: 14,
                                                                  color: Colors.black,
                                                                ),
                                                              ),
                                                              items: myProfileController.addressBook1
                                                                  .map((item) => DropdownMenuItem<String>(
                                                                        value: item,
                                                                        child: Text(
                                                                          item,
                                                                          style: const TextStyle(
                                                                            fontSize: 14,
                                                                            color: Colors.black,
                                                                          ),
                                                                        ),
                                                                      ))
                                                                  .toList(),
                                                              validator: (value) => value == null ? 'Address Type is required' : null,
                                                              onChanged: (value) {
                                                                if (value != null) {
                                                                  myProfileController.selectedValue.value = value;
                                                                  printMyLog("Dropdown selected value: ${myProfileController.selectedValue.value}");
                                                                  formKey.currentState?.validate();

                                                                  if (value == 'PRIMARY_RESIDENTIAL') {
                                                                    final Datum? primaryResidentialAddress = myProfileController.getUserAddressModel.value.data?.firstWhere(
                                                                      (address) => address.addressType == 'PRIMARY_RESIDENTIAL',
                                                                      orElse: () => Datum(),
                                                                    );

                                                                    printMyLog("=====>$primaryResidentialAddress");
                                                                    printMyLog("=====>${primaryResidentialAddress?.country}");

                                                                    if (primaryResidentialAddress != null) {
                                                                      myProfileController.addressLine1Controller.text = primaryResidentialAddress.buildingName ?? '';
                                                                      myProfileController.addressLine2Controller.text = primaryResidentialAddress.addressLine2 ?? '';
                                                                      myProfileController.selectedCountry.value = primaryResidentialAddress.country ?? 'Select Country';
                                                                      myProfileController.userAddressId.value = primaryResidentialAddress.id ?? 0;
                                                                      printMyLog('userAddressId=====>${myProfileController.userAddressId.value}');
                                                                      printMyLog('countryValue=====>${myProfileController.selectedCountry}');
                                                                    } else {
                                                                      myProfileController.addressLine1Controller.clear();
                                                                      myProfileController.addressLine2Controller.clear();
                                                                      myProfileController.selectedCountry.value = '';
                                                                      myProfileController.userAddressId.value = 0;
                                                                    }
                                                                  } else if (value == 'PRIMARY_SHIPPING') {
                                                                    final Datum? primaryResidentialAddress = myProfileController.getUserAddressModel.value.data?.firstWhere(
                                                                      (address) => address.addressType == 'PRIMARY_SHIPPING',
                                                                      orElse: () => Datum(),
                                                                    );

                                                                    printMyLog("=====>$primaryResidentialAddress");
                                                                    printMyLog("=====>${primaryResidentialAddress?.country}");

                                                                    if (primaryResidentialAddress != null) {
                                                                      myProfileController.addressLine1Controller.text = primaryResidentialAddress.buildingName ?? '';
                                                                      myProfileController.addressLine2Controller.text = primaryResidentialAddress.addressLine2 ?? '';

                                                                      myProfileController.selectedCountry.value = primaryResidentialAddress.country ?? 'Select Country';
                                                                      myProfileController.userAddressId.value = primaryResidentialAddress.id ?? 0;
                                                                      printMyLog('userAddressId=====>${myProfileController.userAddressId.value}');
                                                                      printMyLog('countryValue=====>${myProfileController.selectedCountry}');
                                                                    } else {
                                                                      myProfileController.addressLine1Controller.clear();
                                                                      myProfileController.addressLine2Controller.clear();
                                                                      myProfileController.selectedCountry.value = '';
                                                                      myProfileController.userAddressId.value = 0;
                                                                    }
                                                                  } else if (value == 'PRIMARY_BILLING') {
                                                                    final Datum? primaryResidentialAddress = myProfileController.getUserAddressModel.value.data?.firstWhere(
                                                                      (address) => address.addressType == 'PRIMARY_BILLING',
                                                                      orElse: () => Datum(),
                                                                    );
                                                                    printMyLog("=====>$primaryResidentialAddress");
                                                                    printMyLog("=====>${primaryResidentialAddress?.country}");

                                                                    if (primaryResidentialAddress != null) {
                                                                      myProfileController.addressLine1Controller.text = primaryResidentialAddress.buildingName ?? '';
                                                                      myProfileController.addressLine2Controller.text = primaryResidentialAddress.addressLine2 ?? '';

                                                                      myProfileController.selectedCountry.value = primaryResidentialAddress.country ?? 'Select Country';
                                                                      myProfileController.userAddressId.value = primaryResidentialAddress.id ?? 0;
                                                                      printMyLog('userAddressId=====>${myProfileController.userAddressId.value}');
                                                                      printMyLog('countryValue=====>${myProfileController.selectedCountry}');
                                                                    } else {
                                                                      myProfileController.addressLine1Controller.clear();
                                                                      myProfileController.addressLine2Controller.clear();
                                                                      myProfileController.selectedCountry.value = '';
                                                                      myProfileController.userAddressId.value = 0;
                                                                    }
                                                                  }

                                                                  if (myProfileController.addressLine2Controller.text.isEmpty) {
                                                                    myProfileController.addressError.value = 'Address Line 2 is required';
                                                                  } else {
                                                                    myProfileController.addressError.value = "";
                                                                  }
                                                                }
                                                              },
                                                              onSaved: (value) {
                                                                myProfileController.selectedValue.value = value.toString();
                                                              },
                                                              buttonStyleData: ButtonStyleData(
                                                                height: 55,
                                                                padding: const EdgeInsets.only(right: 5),
                                                                decoration: BoxDecoration(
                                                                  color: Colors.white,
                                                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                                                  border: Border.all(color: Colors.black38),
                                                                ),
                                                              ),
                                                              dropdownStyleData: DropdownStyleData(
                                                                decoration: BoxDecoration(
                                                                  color: Colors.white,
                                                                  borderRadius: BorderRadius.circular(4),
                                                                  boxShadow: const [
                                                                    BoxShadow(
                                                                      color: Colors.black26,
                                                                      blurRadius: 4,
                                                                      offset: Offset(0, 2),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              iconStyleData: const IconStyleData(
                                                                icon: Icon(
                                                                  Icons.expand_more_rounded,
                                                                  color: Colors.black,
                                                                ),
                                                                iconSize: 30,
                                                              ),
                                                              menuItemStyleData: const MenuItemStyleData(
                                                                padding: EdgeInsets.symmetric(horizontal: 12),
                                                              ),
                                                            ),
                                                            SizedBox(height: 15.h),
                                                            Obx(() {
                                                              if (myProfileController.selectedValue.value == 'PRIMARY_BILLING') {
                                                                return Row(
                                                                  children: [
                                                                    InkWell(
                                                                      borderRadius: BorderRadius.circular(3.r),
                                                                      onTap: () {
                                                                        myProfileController.billingAddress.value = !myProfileController.billingAddress.value;
                                                                        printMyLog("billingAddress======>${myProfileController.billingAddress.value}");
                                                                        if (myProfileController.billingAddress.value) {
                                                                          final Datum? primaryResidentialAddress = myProfileController.getUserAddressModel.value.data?.firstWhere(
                                                                            (address) => address.addressType == 'PRIMARY_SHIPPING',
                                                                            orElse: () => Datum(),
                                                                          );

                                                                          printMyLog("=====>$primaryResidentialAddress");
                                                                          printMyLog("=====>${primaryResidentialAddress?.country}");

                                                                          if (primaryResidentialAddress != null) {
                                                                            myProfileController.addressLine1Controller.text = primaryResidentialAddress.buildingName ?? '';
                                                                            myProfileController.addressLine2Controller.text = primaryResidentialAddress.addressLine2 ?? '';

                                                                            myProfileController.selectedCountry.value = primaryResidentialAddress.country ?? 'Select Country';
                                                                            myProfileController.userAddressId.value = primaryResidentialAddress.id ?? 0;
                                                                            printMyLog('userAddressId=====>${myProfileController.userAddressId.value}');
                                                                            printMyLog('countryValue=====>${myProfileController.selectedCountry}');
                                                                          } else {
                                                                            myProfileController.addressLine1Controller.clear();
                                                                            myProfileController.addressLine2Controller.clear();
                                                                            myProfileController.selectedCountry.value = '';
                                                                            myProfileController.userAddressId.value = 0;
                                                                          }
                                                                        } else {
                                                                          myProfileController.addressLine1Controller.clear();
                                                                          myProfileController.addressLine2Controller.clear();
                                                                          myProfileController.selectedCountry.value = 'Select Country';
                                                                          myProfileController.userAddressId.value = 0;
                                                                        }
                                                                      },
                                                                      child: Container(
                                                                        height: 20.h,
                                                                        width: 20.w,
                                                                        decoration: BoxDecoration(color: myProfileController.billingAddress.value ? Colors.blue : Colors.transparent, borderRadius: BorderRadius.circular(3.r), border: Border.all(color: myProfileController.billingAddress.value ? Colors.blue : Colors.black38)),
                                                                        child: myProfileController.billingAddress.value
                                                                            ? Center(
                                                                                child: Icon(
                                                                                  Icons.check,
                                                                                  size: 18,
                                                                                  color: whiteColor,
                                                                                ),
                                                                              )
                                                                            : const SizedBox(),
                                                                      ),
                                                                    ),
                                                                    SizedBox(width: 10.w),
                                                                    getCustomText(
                                                                      'Same as Shipping Address',
                                                                      15.sp,
                                                                      black131313,
                                                                    ),
                                                                  ],
                                                                );
                                                              }
                                                              return Container();
                                                            }),
                                                            SizedBox(height: 20.h),
                                                            PersonalInfoTextField(
                                                              height: 3.h,
                                                              hintText: '',
                                                              controller: myProfileController.addressLine1Controller,
                                                              focusedBorderColor: false,
                                                              enabledBorder: true,
                                                              fontWeight: FontWeight.w400,
                                                              title: 'Address Line 1 ',
                                                              titleTextShow: false,
                                                            ),
                                                            SizedBox(height: 25.h),
                                                            Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Row(
                                                                  children: [
                                                                    getCustomText(
                                                                      "Address Line 2",
                                                                      15.sp,
                                                                      black131313,
                                                                      weight: FontWeight.w500,
                                                                    ),
                                                                  ],
                                                                ),
                                                                verSpace(
                                                                  10.h,
                                                                ),
                                                                Obx(
                                                                  () {
                                                                    print("fdf==${myProfileController.addressError.value}");
                                                                    return TextFormField(
                                                                      controller: myProfileController.addressLine2Controller,
                                                                      textInputAction: TextInputAction.done,
                                                                      decoration: InputDecoration(
                                                                        border: OutlineInputBorder(
                                                                          borderSide: const BorderSide(
                                                                            color: Colors.black38,
                                                                          ),
                                                                          borderRadius: BorderRadius.circular(5.5),
                                                                        ),
                                                                        focusedBorder: OutlineInputBorder(
                                                                          borderSide: const BorderSide(color: Colors.orange, width: 1.5),
                                                                          borderRadius: BorderRadius.circular(5.5),
                                                                        ),
                                                                        enabledBorder: const OutlineInputBorder(
                                                                          borderSide: BorderSide(
                                                                            color: Colors.black38,
                                                                          ),
                                                                        ),
                                                                        hintStyle: TextStyle(
                                                                          color: black131313,
                                                                          fontWeight: FontWeight.w400,
                                                                        ),
                                                                        errorText: myProfileController.addressError.value.isEmpty ? null : myProfileController.addressError.value,
                                                                      ),
                                                                      onChanged: (value) {
                                                                        myProfileController.isAddressSaved.value = false;
                                                                        if (value.isEmpty) {
                                                                          myProfileController.addressError.value = 'Address Line 2 is required';
                                                                        } else {
                                                                          myProfileController.addressError.value = "";
                                                                        }
                                                                      },
                                                                      onFieldSubmitted: (value) {
                                                                        if (value.isNotEmpty) {
                                                                          myProfileController.isAddressSaved.value = true;
                                                                          if (value.isEmpty) {
                                                                            myProfileController.addressError.value = 'Address Line 2 is required';
                                                                          } else {
                                                                            myProfileController.addressError.value = "";
                                                                          }
                                                                        }
                                                                      },
                                                                      onSaved: (value) {
                                                                        myProfileController.isAddressSaved.value = true;
                                                                        if (value!.isEmpty) {
                                                                          myProfileController.addressError.value = 'Address Line 2 is required';
                                                                        } else {
                                                                          myProfileController.addressError.value = "";
                                                                        }
                                                                      },
                                                                    );
                                                                  },
                                                                )
                                                              ],
                                                            ),
                                                            SizedBox(height: 25.h),
                                                            getCustomText(
                                                              StringFile.chooseCountry,
                                                              15.sp,
                                                              black131313,
                                                              weight: FontWeight.w600,
                                                            ),
                                                            SizedBox(
                                                              height: 3.h,
                                                            ),
                                                            StreamBuilder(
                                                                stream: myProfileController.selectedCountry.stream,
                                                                builder: (context, snapshot) {
                                                                  return InkWell(
                                                                    onTap: () {
                                                                      showCountryPicker(
                                                                        context: context,
                                                                        showPhoneCode: false,
                                                                        showSearch: true,
                                                                        onSelect: (Country country) {
                                                                          setState(() {
                                                                            myProfileController.selectedCountry.value = country.name;
                                                                          });
                                                                        },
                                                                      );
                                                                      setState(() {});
                                                                    },
                                                                    child: Container(
                                                                      height: 50.h,
                                                                      width: double.infinity,
                                                                      decoration: BoxDecoration(
                                                                        border: Border.all(color: Colors.black38),
                                                                      ),
                                                                      child: Padding(
                                                                        padding: EdgeInsets.symmetric(horizontal: 10.0.h),
                                                                        child: Row(
                                                                          children: [
                                                                            getCustomText(
                                                                              myProfileController.selectedCountry.value,
                                                                              15.sp,
                                                                              black131313,
                                                                            ),
                                                                            const Spacer(),
                                                                            const Icon(Icons.arrow_drop_down)
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  );
                                                                }),
                                                            const SizedBox(height: 20),
                                                            SizedBox(height: 30.h),
                                                            Row(
                                                              mainAxisAlignment: MainAxisAlignment.end,
                                                              children: [
                                                                Expanded(
                                                                  child: CustomAppButton(
                                                                    text: StringFile.cancel,
                                                                    color: whiteColor,
                                                                    textColor: black131313,
                                                                    border: Border.all(color: black131313),
                                                                    buttonTapped: () {
                                                                      myProfileController.addressLine1Controller.clear();
                                                                      myProfileController.addressLine2Controller.clear();
                                                                      myProfileController.selectedCountry.value = 'Select Country';
                                                                      myProfileController.selectedValue.value = '';
                                                                      myProfileController.billingAddress.value = false;
                                                                      myProfileController.addressError.value = '';
                                                                      Get.back();
                                                                    },
                                                                  ),
                                                                ),
                                                                SizedBox(width: 20.w),
                                                                Expanded(
                                                                  child: CustomAppButton(
                                                                    text: StringFile.submitNow,
                                                                    color: black131313,
                                                                    textColor: backgroundColor,
                                                                    border: Border.all(color: black131313),
                                                                    buttonTapped: () {
                                                                      bool isFormValid = formKey.currentState!.validate();

                                                                      if (myProfileController.addressLine2Controller.text.isEmpty) {
                                                                        printMyLog("====> Address Line 2 is empty");
                                                                        myProfileController.addressError.value = 'Address Line 2 is required';
                                                                      } else {
                                                                        printMyLog("====> Address Line 2 is valid");
                                                                        myProfileController.addressError.value = '';
                                                                      }

                                                                      if (myProfileController.addressLine2Controller.text.isEmpty || !isFormValid) {
                                                                        printMyLog("Form is invalid or Address Line 2 is emp.ty Submission blocked.");
                                                                        return;
                                                                      }

                                                                      if (!myProfileController.isAddressSaved.value) {
                                                                        myProfileController.upDateUserAddress(context);
                                                                      }
                                                                    },
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            SizedBox(height: 20.h),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                          child: getCustomText(StringFile.updateAddress, 16.sp, darkGray, decorationColor: darkGray, decorationThickness: 1.5, textDecoration: TextDecoration.underline),
                                        ),
                                      ],
                                    ),
                                    verSpace(25.h),
                                    Column(
                                      children: List.generate(
                                        myProfileController.addressBook.length,
                                        (index) {
                                          String buildingName = '';
                                          String addressLine2 = '';
                                          String country = '';
                                          if (index == 0) {
                                            if (myProfileController.addressBook[index] == 'PRIMARY RESIDENTIAL') {
                                              final Datum? primaryResidentialAddress = myProfileController.getUserAddressModel.value.data?.firstWhere(
                                                (address) => address.addressType == 'PRIMARY_RESIDENTIAL',
                                                orElse: () => Datum(),
                                              );

                                              printMyLog("=====>$primaryResidentialAddress");
                                              printMyLog("=====>${primaryResidentialAddress?.country}");

                                              if (primaryResidentialAddress != null) {
                                                buildingName = primaryResidentialAddress.buildingName ?? '';
                                                addressLine2 = primaryResidentialAddress.addressLine2 ?? '';
                                                country = primaryResidentialAddress.country ?? '';
                                                printMyLog('countryValue=====>${myProfileController.selectedCountry}');
                                              }
                                            }
                                          } else if (index == 1) {
                                            if (myProfileController.addressBook[index] == 'PRIMARY SHIPPING') {
                                              final Datum? primaryResidentialAddress = myProfileController.getUserAddressModel.value.data?.firstWhere(
                                                (address) => address.addressType == 'PRIMARY_SHIPPING',
                                                orElse: () => Datum(),
                                              );

                                              printMyLog("=====>$primaryResidentialAddress");
                                              printMyLog("=====>${primaryResidentialAddress?.country}");

                                              if (primaryResidentialAddress != null) {
                                                buildingName = primaryResidentialAddress.buildingName ?? '';
                                                addressLine2 = primaryResidentialAddress.addressLine2 ?? '';

                                                country = primaryResidentialAddress.country ?? '';
                                                printMyLog('countryValue=====>${myProfileController.selectedCountry}');
                                              }
                                            }
                                          } else if (index == 2) {
                                            if (myProfileController.addressBook[index] == 'PRIMARY BILLING') {
                                              final Datum? primaryResidentialAddress = myProfileController.getUserAddressModel.value.data?.firstWhere(
                                                (address) => address.addressType == 'PRIMARY_BILLING',
                                                orElse: () => Datum(),
                                              );

                                              printMyLog("=====>$primaryResidentialAddress");
                                              printMyLog("=====>${primaryResidentialAddress?.country}");

                                              if (primaryResidentialAddress != null) {
                                                buildingName = primaryResidentialAddress.buildingName ?? '';
                                                addressLine2 = primaryResidentialAddress.addressLine2 ?? '';

                                                country = primaryResidentialAddress.country ?? '';
                                                printMyLog('countryValue=====>${myProfileController.selectedCountry}');
                                              }
                                            }
                                          }

                                          return Column(
                                            children: [
                                              Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(
                                                    width: 180.w,
                                                    child: getCustomText(
                                                      myProfileController.addressBook[index],
                                                      14.sp,
                                                      darkGray,
                                                    ),
                                                  ),
                                                  (buildingName.isNotEmpty || addressLine2.isNotEmpty || country.isNotEmpty)
                                                      ? Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            if ((buildingName).isNotEmpty)
                                                              getCustomText(
                                                                buildingName,
                                                                16.sp,
                                                                black131313,
                                                              ),
                                                            if ((addressLine2).isNotEmpty)
                                                              getCustomText(
                                                                addressLine2,
                                                                16.sp,
                                                                black131313,
                                                              ),
                                                            if ((country).isNotEmpty)
                                                              getCustomText(
                                                                country,
                                                                16.sp,
                                                                black131313,
                                                              ),
                                                          ],
                                                        )
                                                      : getCustomText(
                                                          'No address available',
                                                          14.sp,
                                                          black131313,
                                                        ),
                                                ],
                                              ),
                                              verSpace(10.h),
                                              Divider(
                                                color: mediumGray,
                                              ),
                                              verSpace(10.h),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                    verSpace(65.h),
                                    getCustomText(
                                      StringFile.company,
                                      20.sp,
                                      black131313,
                                      weight: FontWeight.w500,
                                    ),
                                    verSpace(25.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(right: 00.0.w),
                                          child: InkWell(
                                            onTap: () {
                                              showDialog(
                                                barrierDismissible: false,
                                                context: context,
                                                builder: (context) {
                                                  return Dialog(
                                                    backgroundColor: whiteColor,
                                                    alignment: Alignment.center,
                                                    insetPadding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 25.h),
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                    child: Container(
                                                      width: double.infinity,
                                                      padding: const EdgeInsets.all(20),
                                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
                                                      child: SingleChildScrollView(
                                                        child: Form(
                                                          key: formKey,
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              verSpace(15.h),
                                                              Center(
                                                                child: getCustomText(
                                                                  StringFile.addCompany,
                                                                  20.sp,
                                                                  black131313,
                                                                  weight: FontWeight.w600,
                                                                ),
                                                              ),
                                                              verSpace(25.h),
                                                              PersonalInfoTextField(
                                                                onChanged: (p0) {
                                                                  myProfileController.nameFocusNode.addListener(() {
                                                                    if (!myProfileController.nameFocusNode.hasFocus) {
                                                                      formKey.currentState?.validate();
                                                                    }
                                                                  });
                                                                  formKey.currentState?.validate();
                                                                },
                                                                focusNode: myProfileController.nameFocusNode,
                                                                validator: (value) {
                                                                  if (value?.isEmpty ?? true) {
                                                                    return 'Name is required';
                                                                  } else if (value!.length < 4) {
                                                                    return 'Minimum 4 characters are required';
                                                                  }
                                                                  return null;
                                                                },
                                                                height: 3.h,
                                                                hintText: '',
                                                                controller: myProfileController.newNameController,
                                                                focusedBorderColor: true,
                                                                enabledBorder: true,
                                                                fontWeight: FontWeight.w400,
                                                                title: 'Name ',
                                                                titleTextShow: true,
                                                                fillColorCheck: false,
                                                              ),
                                                              verSpace(25.h),
                                                              PersonalInfoTextField(
                                                                onChanged: (p0) {
                                                                  myProfileController.emailFocusNode.addListener(() {
                                                                    if (!myProfileController.emailFocusNode.hasFocus) {
                                                                      formKey.currentState?.validate();
                                                                    }
                                                                  });
                                                                  formKey.currentState?.validate();
                                                                },
                                                                focusNode: myProfileController.emailFocusNode,
                                                                validator: (value) => getEmailValidation(value),
                                                                height: 3.h,
                                                                hintText: '',
                                                                controller: myProfileController.newEmailController,
                                                                focusedBorderColor: true,
                                                                enabledBorder: true,
                                                                fontWeight: FontWeight.w400,
                                                                title: 'Email ',
                                                                titleTextShow: true,
                                                                keyboardType: TextInputType.emailAddress,
                                                                fillColorCheck: false,
                                                              ),
                                                              verSpace(25.h),
                                                              PersonalInfoTextField(
                                                                onChanged: (p0) {
                                                                  myProfileController.registrationFocusNode.addListener(() {
                                                                    if (!myProfileController.registrationFocusNode.hasFocus) {
                                                                      formKey.currentState?.validate();
                                                                    }
                                                                  });
                                                                  formKey.currentState?.validate();
                                                                },
                                                                focusNode: myProfileController.registrationFocusNode,
                                                                validator: (value) {
                                                                  if (value?.isEmpty ?? true) {
                                                                    return 'Registration number is required';
                                                                  }
                                                                  return null;
                                                                },
                                                                height: 3.h,
                                                                hintText: '',
                                                                controller: myProfileController.newRegistrationController,
                                                                focusedBorderColor: true,
                                                                enabledBorder: true,
                                                                fontWeight: FontWeight.w400,
                                                                title: 'Registration Number',
                                                                titleTextShow: true,
                                                                fillColorCheck: false,
                                                              ),
                                                              verSpace(25.h),
                                                              PersonalInfoTextField(
                                                                validator: (value) {
                                                                  if (value?.isEmpty ?? true) {
                                                                    return 'Address is required';
                                                                  }
                                                                  return null;
                                                                },
                                                                onChanged: (p0) {
                                                                  myProfileController.addressFocusNode.addListener(() {
                                                                    if (!myProfileController.addressFocusNode.hasFocus) {
                                                                      formKey.currentState?.validate();
                                                                    }
                                                                  });
                                                                  formKey.currentState?.validate();
                                                                },
                                                                focusNode: myProfileController.addressFocusNode,
                                                                height: 3.h,
                                                                hintText: '',
                                                                controller: myProfileController.newAddressController,
                                                                focusedBorderColor: true,
                                                                enabledBorder: true,
                                                                fontWeight: FontWeight.w400,
                                                                title: 'Address',
                                                                titleTextShow: true,
                                                                fillColorCheck: false,
                                                              ),
                                                              verSpace(25.h),
                                                              PersonalInfoTextField(
                                                                validator: (value) {
                                                                  if (value?.isEmpty ?? true) {
                                                                    return 'UBO is required';
                                                                  }
                                                                  return null;
                                                                },
                                                                onChanged: (p0) {
                                                                  myProfileController.uboFocusNode.addListener(() {
                                                                    if (!myProfileController.uboFocusNode.hasFocus) {
                                                                      formKey.currentState?.validate();
                                                                    }
                                                                  });
                                                                  formKey.currentState?.validate();
                                                                },
                                                                focusNode: myProfileController.uboFocusNode,
                                                                height: 3.h,
                                                                hintText: '',
                                                                controller: myProfileController.newUBOController,
                                                                focusedBorderColor: true,
                                                                enabledBorder: true,
                                                                fontWeight: FontWeight.w400,
                                                                title: 'UBO (Ultimate beneficial Owner)',
                                                                titleTextShow: true,
                                                                fillColorCheck: false,
                                                              ),
                                                              verSpace(25.h),
                                                              PersonalInfoTextField(
                                                                validator: (value) {
                                                                  if (value?.isEmpty ?? true) {
                                                                    return 'Year is required';
                                                                  }

                                                                  final year = int.tryParse(value ?? '');
                                                                  if (year == null || year < 1900 || year > 2099 || value!.length != 4) {
                                                                    return 'Year must be a 4-digit number between\n1900 and 2099';
                                                                  }

                                                                  return null;
                                                                },
                                                                onChanged: (p0) {
                                                                  myProfileController.yearFocusNode.addListener(() {
                                                                    if (!myProfileController.yearFocusNode.hasFocus) {
                                                                      formKey.currentState?.validate();
                                                                    }
                                                                  });
                                                                  formKey.currentState?.validate();
                                                                },
                                                                focusNode: myProfileController.yearFocusNode,
                                                                height: 3.h,
                                                                hintText: '',
                                                                controller: myProfileController.newYearController,
                                                                focusedBorderColor: true,
                                                                enabledBorder: true,
                                                                fontWeight: FontWeight.w400,
                                                                title: 'Year',
                                                                titleTextShow: true,
                                                                keyboardType: TextInputType.number,
                                                                fillColorCheck: false,
                                                              ),
                                                              verSpace(25.h),
                                                              Row(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  getCustomText(
                                                                    StringFile.uploadDocumentPhoto,
                                                                    16.sp,
                                                                    black131313,
                                                                    weight: FontWeight.w500,
                                                                  ),
                                                                  horSpace(1.w),
                                                                  getCustomText(
                                                                    '*',
                                                                    15.sp,
                                                                    Colors.red,
                                                                  ),
                                                                ],
                                                              ),
                                                              verSpace(5.h),
                                                              DottedBorder(
                                                                color: colorBlack54,
                                                                borderType: BorderType.RRect,
                                                                radius: const Radius.circular(3),
                                                                padding: const EdgeInsets.all(6),
                                                                child: ClipRRect(
                                                                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                                                                  child: InkWell(
                                                                    onTap: () {
                                                                      showModalBottomSheet(
                                                                        backgroundColor: whiteColor,
                                                                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(15))),
                                                                        context: context,
                                                                        builder: (context) {
                                                                          return Column(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            children: [
                                                                              ListTile(
                                                                                title: Center(
                                                                                  child: getCustomText(
                                                                                    'Upload document photo',
                                                                                    18.sp,
                                                                                    black131313,
                                                                                  ),
                                                                                ),
                                                                                trailing: InkWell(
                                                                                  child: const Icon(Icons.close),
                                                                                  onTap: () {
                                                                                    Get.back();
                                                                                  },
                                                                                ),
                                                                              ),
                                                                              Padding(
                                                                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                                                                child: Column(
                                                                                  children: [
                                                                                    InkWell(
                                                                                      onTap: () async {
                                                                                        XFile? file = await myProfileController.picker.pickImage(source: ImageSource.camera);
                                                                                        if (file != null) {
                                                                                          String fileExtension = file.path.split('.').last.toLowerCase();
                                                                                          if (fileExtension == 'jpeg' || fileExtension == 'jpg' || fileExtension == 'png') {
                                                                                            setState(() {
                                                                                              myProfileController.selectedImages.add(File(file.path));
                                                                                              printMyLog("selectedImages====>${myProfileController.selectedImages}");
                                                                                            });
                                                                                            Navigator.pop(context);
                                                                                          } else {
                                                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                                                              const SnackBar(
                                                                                                content: Text('Document must be in JPEG or PNG format'),
                                                                                                backgroundColor: Colors.red,
                                                                                              ),
                                                                                            );
                                                                                          }
                                                                                        }
                                                                                      },
                                                                                      child: Padding(
                                                                                        padding: const EdgeInsets.all(15),
                                                                                        child: Row(
                                                                                          children: [
                                                                                            const Text('Take Photo', style: TextStyle(fontSize: 18)),
                                                                                            const Spacer(),
                                                                                            Icon(Icons.camera_alt_outlined, color: Colors.grey.shade600),
                                                                                          ],
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                    const Divider(),
                                                                                    InkWell(
                                                                                      onTap: () async {
                                                                                        XFile? file = await myProfileController.picker.pickImage(source: ImageSource.gallery);
                                                                                        if (file != null) {
                                                                                          String fileExtension = file.path.split('.').last.toLowerCase();
                                                                                          if (fileExtension == 'jpeg' || fileExtension == 'jpg' || fileExtension == 'png' || fileExtension == 'pdf') {
                                                                                            setState(() {
                                                                                              myProfileController.selectedImages.add(File(file.path));
                                                                                              printMyLog("selectedImages====>${myProfileController.selectedImages}");
                                                                                            });
                                                                                            Navigator.pop(context);
                                                                                          } else {
                                                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                                                              const SnackBar(
                                                                                                content: Text('Document must be in PDF, JPEG, or PNG format'),
                                                                                                backgroundColor: Colors.red,
                                                                                              ),
                                                                                            );
                                                                                          }
                                                                                        }
                                                                                      },
                                                                                      child: Padding(
                                                                                        padding: const EdgeInsets.all(15),
                                                                                        child: Row(
                                                                                          children: [
                                                                                            const Text('Choose Photo', style: TextStyle(fontSize: 18)),
                                                                                            const Spacer(),
                                                                                            Icon(Icons.photo, color: Colors.grey.shade600),
                                                                                          ],
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                              verSpace(MediaQuery.of(context).size.height * 0.03),
                                                                            ],
                                                                          );
                                                                        },
                                                                      );
                                                                    },
                                                                    child: SizedBox(
                                                                      height: 270.h,
                                                                      width: double.infinity,
                                                                      child: Column(
                                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                                        children: [
                                                                          SvgPicture.asset(
                                                                            'assets/svg_image/sell_img_upload.svg',
                                                                            height: 60.h,
                                                                            width: 60.w,
                                                                          ),
                                                                          SizedBox(
                                                                            height: 20.h,
                                                                          ),
                                                                          getCustomText(
                                                                            StringFile.uploadYourPhotos,
                                                                            15.sp,
                                                                            black131313,
                                                                          ),
                                                                          getCustomText(
                                                                            StringFile.orDragAndDrop,
                                                                            15.sp,
                                                                            colorBlack26,
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              verSpace(5.h),
                                                              getCustomText(
                                                                StringFile.documentMust,
                                                                14.sp,
                                                                black131313,
                                                              ),
                                                              Obx(
                                                                () {
                                                                  return myProfileController.isImageErrorVisible.value ? SizedBox() : SizedBox(height: 20);
                                                                },
                                                              ),
                                                              Obx(() => myProfileController.isImageErrorVisible.value
                                                                  ? Text(
                                                                      'At least one company document is required',
                                                                      style: TextStyle(color: Colors.red, fontSize: 16.sp),
                                                                    )
                                                                  : const SizedBox()),
                                                              StreamBuilder(
                                                                  stream: myProfileController.selectedImages.stream,
                                                                  builder: (context, snapshot) {
                                                                    return myProfileController.selectedImages.isNotEmpty
                                                                        ? ListView.builder(
                                                                            shrinkWrap: true,
                                                                            physics: const NeverScrollableScrollPhysics(),
                                                                            itemCount: myProfileController.selectedImages.length,
                                                                            itemBuilder: (context, index) {
                                                                              return Padding(
                                                                                padding: const EdgeInsets.all(8.0),
                                                                                child: Row(
                                                                                  children: [
                                                                                    SizedBox(
                                                                                      height: 110.h,
                                                                                      width: 110.h,
                                                                                      child: Image.file(
                                                                                        myProfileController.selectedImages[index],
                                                                                        fit: BoxFit.cover,
                                                                                        height: 200,
                                                                                        width: double.infinity,
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              );
                                                                            },
                                                                          )
                                                                        : const SizedBox();
                                                                  }),
                                                              verSpace(50.h),
                                                              Row(
                                                                mainAxisAlignment: MainAxisAlignment.end,
                                                                children: [
                                                                  Expanded(
                                                                    child: CustomAppButton(
                                                                      text: StringFile.cancel,
                                                                      color: whiteColor,
                                                                      textColor: black131313,
                                                                      border: Border.all(color: black131313),
                                                                      buttonTapped: () {
                                                                        myProfileController.newNameController.clear();
                                                                        myProfileController.newEmailController.clear();
                                                                        myProfileController.newRegistrationController.clear();
                                                                        myProfileController.newUBOController.clear();
                                                                        myProfileController.newYearController.clear();
                                                                        myProfileController.newAddressController.clear();
                                                                        myProfileController.clearSelectedImages();
                                                                        myProfileController.isImageErrorVisible.value = false;
                                                                        Get.back();
                                                                      },
                                                                    ),
                                                                  ),
                                                                  SizedBox(width: 20.w),
                                                                  Expanded(
                                                                    child: CustomAppButton(
                                                                      text: StringFile.submitNow,
                                                                      color: black131313,
                                                                      textColor: backgroundColor,
                                                                      border: Border.all(color: black131313),
                                                                      buttonTapped: () {
                                                                        if (formKey.currentState!.validate() && myProfileController.selectedImages.isNotEmpty) {
                                                                          myProfileController.addNewCompanyApi(context);
                                                                        } else {
                                                                          myProfileController.isImageErrorVisible.value = true;
                                                                        }
                                                                      },
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(width: 20.w),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                            child: getCustomText(
                                              StringFile.addNewCompany,
                                              16.sp,
                                              darkGray,
                                              decorationColor: darkGray,
                                              decorationThickness: 1.5,
                                              textDecoration: TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 180.h,
                                      width: 190.w,
                                      child: ListView.builder(
                                        itemCount: myProfileController.getCompanyListDataModel.value.data?.companies?.length ?? 0,
                                        itemBuilder: (context, index) {
                                          return Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              getCustomText(
                                                "${index + 1}. ${myProfileController.getCompanyListDataModel.value.data!.companies?[index].name ?? ''}",
                                                15.sp,
                                                taupeGray,
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                    verSpace(40.h),
                                  ],
                                ),
                              ),
                            ),
                            const FooterBarMobile(),
                          ],
                        );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _launchMailClient(String targetEmail) async {
    String mailUrl = 'mailto:$targetEmail';
    try {
      await launchUrlString(mailUrl);
    } catch (e) {}
  }
}
