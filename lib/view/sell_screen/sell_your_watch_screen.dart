import 'dart:convert';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shaerylproject/controller/profile_controller/profile_controller.dart';
import 'package:shaerylproject/controller/sell_controller/sell_controller.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;
import 'package:shaerylproject/model/get_company_list_data_model/get_company_list_data_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import '../../model/get_user_address_model/get_user_address_model.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';

class SellYourWatchScreen extends StatefulWidget {
  const SellYourWatchScreen({super.key});

  @override
  State<SellYourWatchScreen> createState() => _SellYourWatchScreenState();
}

class _SellYourWatchScreenState extends State<SellYourWatchScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final SellPageController sellPageController = Get.put(SellPageController());
  final MyProfileController myProfileController = Get.put(MyProfileController());
  String? token;
  Future<String?> _getToken() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    token = preferences.getString("token");
    printMyLog("token=====>${token ?? ''}");
    return token;
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      sellPageController.isNextPage.value = false;
      Future.delayed(const Duration(milliseconds: 100), () {
        myProfileController.getCompanyListData();
        _getToken();
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
      if (sellPageController.fieldsList.isEmpty) {
        sellPageController.fieldsList.add(FieldData());
        printMyLog("Initialized fieldsList with 1 item.");
      }
      _initializeVideo();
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

  //scroll code
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String firstName = preferences.getString("firstName") ?? '';
    String userName = preferences.getString("userName") ?? '';

    // If both firstName and userName are empty or null, set an empty string
    if (firstName.isEmpty && userName.isEmpty) {
      sellPageController.fullNameController.text = '';
    } else {
      // Set the combined full name, trimmed to avoid leading/trailing spaces
      sellPageController.fullNameController.text = "$firstName $userName".trim();
    }

    // Set other user profile details from shared preferences
    sellPageController.emailController.text = preferences.getString("email") ?? '';
    sellPageController.phoneNumberController.text = preferences.getString("phone") ?? '';

    // Fetch user address from the API
    await myProfileController.getUserAddress();
    printMyLog('Addresses fetched successfully.');

    // Access the list of addresses from the profile controller
    var addresses = myProfileController.getUserAddressModel.value.data;

    if (addresses == null || addresses.isEmpty) {
      printMyLog('No addresses available. The list is either null or empty.');
    } else {
      // Log each address to debug and check for the 'PRIMARY_RESIDENTIAL' type
      for (var address in addresses) {
        printMyLog('Address Type: ${address.addressType}');
      }

      // Attempt to find the 'PRIMARY_RESIDENTIAL' address
      final Datum primaryResidentialAddress = addresses.firstWhere(
        (address) => address.addressType?.trim() == 'PRIMARY_RESIDENTIAL',
        orElse: () => Datum(), // Return a default Datum object if not found
      );
      if (primaryResidentialAddress.addressType == 'PRIMARY_RESIDENTIAL') {
        printMyLog("=====> Address Found: $primaryResidentialAddress");
        printMyLog("=====> Country: ${primaryResidentialAddress.country}");
        // Set the addressLine2 value in the controller
        sellPageController.addressController.text = primaryResidentialAddress.addressLine2 ?? ''; // Use null-aware operator

        printMyLog('addressLine2=====>${sellPageController.addressController.text}');
      } else {
        printMyLog('=====> No address found with type PRIMARY_RESIDENTIAL');
      }
    }

    await myProfileController.getCompanyListData();
    sellPageController.selectedValue = myProfileController.getCompanyListDataModel.value.data?.companies?.first.name;
    printMyLog("companiesName====>${sellPageController.selectedValue}");
  }

  void addField() {
    setState(() {
      FieldData model = FieldData();
      sellPageController.fieldsList.add(model);
      printMyLog("fieldsList 1=====>${sellPageController.fieldsList.length}");
    });
  }

  FieldData? model;

  List<Map<String, dynamic>>? sellRequestsList;
  bool _showValidationMessage = false;

  Widget buildField(BuildContext context, FieldData model, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            getCustomText(
              'Watch No. ${index + 1}',
              24.sp,
              black131313,
            ),
            const Spacer(),
            // Show the remove button only if this is the last field and there is more than one field
            if (index == (sellPageController.fieldsList.length - 1))
              CustomAppButton(
                horizontal: 12.w,
                checkVertical: true,
                height: 45.h,
                text: StringFile.remove,
                textColor: black131313,
                border: Border.all(color: backgroundColor, width: 1),
                buttonTapped: () {
                  sellPageController.fieldsList.removeAt(index);
                  setState(() {});
                  printMyLog("index===>$index");
                },
                color: color,
              ),
          ],
        ),
        verSpace(30.h),
        getCustomText(
          StringFile.yourWatch,
          22.sp,
          black131313,
          weight: FontWeight.w500,
        ),
        verSpace(25.h),
        SizedBox(
          height: 260.h,
          width: 260.w,
          child: Image.asset(AppImages.yourWatch),
        ),
        verSpace(25.h),
        getCustomText(
          StringFile.imageNot,
          15.sp,
          black131313,
        ),
        verSpace(
          60.h,
        ),
        PersonalInfoTextField(
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Brand is required';
            }
            return null;
          },
          onTap: () {},
          title: '${StringFile.brand} ',
          hintText: StringFile.brandHintText,
          controller: model.brandController,
          focusedBorderColor: true,
          titleTextShow: true,
          fontWeight: FontWeight.w400,
        ),
        verSpace(40.h),
        PersonalInfoTextField(
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Model is required';
            }
            return null;
          },
          onTap: () {},
          title: '${StringFile.model} ',
          hintText: StringFile.modelHintText,
          controller: model.modelController,
          focusedBorderColor: true,
          titleTextShow: true,
          fontWeight: FontWeight.w400,
        ),
        verSpace(40.h),
        PersonalInfoTextField(
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Reference number is required';
            }
            return null;
          },
          onTap: () {},
          title: StringFile.referenceNumber,
          hintText: StringFile.referenceNumberHintText,
          controller: model.referenceNumberController,
          focusedBorderColor: true,
          titleTextShow: true,
          fontWeight: FontWeight.w400,
        ),
        verSpace(40.h),
        PersonalInfoTextField(
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Watch condition is required';
            }
            return null;
          },
          onTap: () {},
          title: StringFile.condition,
          hintText: StringFile.conditionHintText,
          controller: model.conditionController,
          focusedBorderColor: true,
          titleTextShow: true,
          fontWeight: FontWeight.w400,
        ),
        verSpace(
          40.h,
        ),
        Divider(
          color: black131313,
          thickness: 0.5,
        ),
        verSpace(
          20.h,
        ),
        getCustomText(
          StringFile.doYouHave,
          15.sp,
          black131313,
        ),
        verSpace(
          20.h,
        ),
        Obx(
          () {
            return Column(
              children: [
                // Generate the checklist items
                ...List.generate(
                  model.checkList.length,
                  (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Theme(
                            data: ThemeData(
                              checkboxTheme: const CheckboxThemeData(
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, // Reduce tap target size if needed
                              ),
                            ),
                            child: Checkbox(
                              value: model.isSelected[index],
                              onChanged: (bool? value) {
                                model.toggleSelection(index);
                              },
                              activeColor: Colors.blue,
                              side: BorderSide(color: colorBlack54),
                            ),
                          ),
                          getCustomText(
                            model.checkList[index],
                            16.sp,
                            black131313,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                if (model.isSelected.isNotEmpty && model.isSelected.last) // Check if the last item is selected
                  PersonalInfoTextField(
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'other types of package is required';
                      }
                      return null;
                    },
                    onTap: () {},
                    title: '',
                    titleText: false,
                    hintText: StringFile.enterOtherTypes,
                    controller: model.enterOtherTypesController,
                    focusedBorderColor: true,
                    fontWeight: FontWeight.w400,
                  ),
              ],
            );
          },
        ),
        Divider(
          color: black131313,
          thickness: 0.5,
        ),
        // if (model.sImages.length > 4) verSpace(30.h),
        StreamBuilder(
            stream: model.sImages.stream,
            builder: (context, snapshot) {
              return model.sImages.length > 4 ? verSpace(30.h) : SizedBox();
            }),
        StreamBuilder(
            stream: model.sImages.stream,
            builder: (context, snapshot) {
              return model.sImages.length > 4
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 50.h,
                          // width: 150.w,
                          padding: EdgeInsets.symmetric(horizontal: 15.w),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: black131313,
                            ),
                          ),
                          child: Center(
                            child: getCustomText(
                              '+${model.sImages.length - 4} more images',
                              15.sp,
                              black131313,
                            ),
                          ),
                        ),
                      ],
                    )
                  : SizedBox();
            }),

        verSpace(50.h),
        Center(
          child: getCustomText(
            StringFile.examplePhotos,
            22.sp,
            black131313,
            weight: FontWeight.w500,
          ),
        ),
        verSpace(20.h),
        SizedBox(
          height: 400.h,
          child: StreamBuilder(
              stream: model.sImages.stream,
              builder: (context, snapshot) {
                return GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.9,
                  ),
                  // itemCount: model.images.length,
                  // itemCount: model.images.length > 4 ? 4 : model.images.length,
                  itemCount: model.staticImages.length > 4 ? 4 : model.staticImages.length,
                  itemBuilder: (context, index) {
                    // final image = model.staticImages[index];
                    // final imageUrl = image['url']!;
                    // printMyLog('imageUrl=======>${image['url']!}');
                    final image = model.staticImages[index];
                    final imageUrl = image['url']!;
                    String gUrl = '';
                    // final gUrl = image['g_image']!;
                    printMyLog('gUrl====$gUrl');
                    printMyLog('imageUrl====$imageUrl');

                    if (model.sImages.length > index) {
                      gUrl = model.sImages[index];
                    }
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              // onTap: () {
                              //   if (!imageUrl.startsWith('http')) {
                              //     setState(() {
                              //       print('Removing blob image: $imageUrl');
                              //       model.images.removeAt(
                              //           index); // Remove the blob image from the list
                              //     });
                              //   } else {
                              //     print(
                              //         'Cannot remove HTTP image: $imageUrl'); // Log if it's an HTTP image
                              //   }
                              // },
                              onTap: () => model.removeImage(index),
                              child: Container(
                                height: 20.h,
                                width: 20.w,
                                decoration: BoxDecoration(
                                  border: Border.all(color: colorBlack54),
                                  borderRadius: BorderRadius.circular(3.r),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // imageUrl.startsWith('blob:')
                        //     ? Image.network(
                        //         imageUrl,
                        //         height: 130.h,
                        //         width: 130.w,
                        //         fit: BoxFit.cover,
                        //         errorBuilder: (BuildContext context, Object exception,
                        //             StackTrace? stackTrace) {
                        //           return SizedBox(
                        //             height: 130.h,
                        //             width: 130.w,
                        //             child: const Center(
                        //                 child: CircularProgressIndicator()),
                        //           );
                        //         },
                        //       )
                        //     : (imageUrl.startsWith('http') ||
                        //             imageUrl.startsWith('https'))
                        //         ? Image.network(
                        //             imageUrl,
                        //             height: 130.h,
                        //             width: 130.w,
                        //             fit: BoxFit.cover,
                        //             errorBuilder: (BuildContext context,
                        //                 Object exception, StackTrace? stackTrace) {
                        //               return SizedBox(
                        //                 height: 130.h,
                        //                 width: 130.w,
                        //                 child: const Center(
                        //                     child: CircularProgressIndicator()),
                        //               );
                        //             },
                        //           )
                        //         : Image.file(
                        //   File(gUrl),
                        //             height: 120.h,
                        //             width: 120.w,
                        //             fit: BoxFit.cover,
                        //             errorBuilder: (BuildContext context,
                        //                 Object exception, StackTrace? stackTrace) {
                        //               return SizedBox(
                        //                 height: 120.h,
                        //                 width: 120.w,
                        //                 child: const Center(
                        //                     child: CircularProgressIndicator()),
                        //               );
                        //             },
                        //           ),
                        gUrl.isEmpty
                            // imageUrl.startsWith('http')
                            ? Image.network(
                                imageUrl,
                                height: 130.h,
                                width: 130.w,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return SizedBox(
                                    height: 130.h,
                                    width: 130.w,
                                    child: const Center(child: CircularProgressIndicator()),
                                  );
                                },
                              )
                            : Image.file(
                                File(gUrl),
                                height: 120.h,
                                width: 120.w,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return SizedBox(
                                    height: 120.h,
                                    width: 120.w,
                                    child: const Center(child: CircularProgressIndicator()),
                                  );
                                },
                              ),
                        verSpace(10.h),
                        Text("${image['title']}"),
                      ],
                    );
                  },
                );
              }),
        ),
        verSpace(20.h),
        Row(
          children: [
            getCustomText(
              'Add photo ',
              15.sp,
              black131313,
              weight: FontWeight.w600,
            ),
            getCustomText(
              '*',
              15.sp,
              Colors.red,
            ),
          ],
        ),
        if (model.showValidationMessage)
          const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(
              'At least one image is required',
              style: TextStyle(color: Colors.red), // Customize the style as needed
            ),
          ),
        verSpace(10.h),
        getCustomText(
          StringFile.theMorePhotos,
          16.sp,
          black131313,
        ),
        verSpace(30.h),
        if (_showValidationMessage)
          const Text(
            'At least one image is required',
            style: TextStyle(color: Colors.red),
          ),
        verSpace(10.h),
        verSpace(20.h),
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
                                  // onTap: () async {
                                  //   XFile? file = await model.picker
                                  //       .pickImage(source: ImageSource.camera);
                                  //   if (file != null) {
                                  //     model.updateImageInList(file.path);
                                  //
                                  //     String fileKey =
                                  //         'blob:https://asn-uat-design.shaeryldatatech.in/${file.path.split('/').last}';
                                  //     printMyLog("IMAGE PATH $fileKey");
                                  //     model.sImages.add(fileKey);
                                  //     printMyLog(
                                  //         'selectedImages ====> ${model.selectedImages}');
                                  //   }
                                  //
                                  //   printMyLog('path===>${file?.path}');
                                  //   Get.back();
                                  // },
                                  onTap: () => model.pickImage(ImageSource.camera),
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
                                  // onTap: () async {
                                  //   XFile? file = await model.picker
                                  //       .pickImage(source: ImageSource.gallery);
                                  //
                                  //   if (file != null) {
                                  //     model.updateImageInList(file.path);
                                  //     String fileKey =
                                  //         'blob:https://asn-uat-design.shaeryldatatech.in/${file.path.split('/').last}';
                                  //     printMyLog("IMAGE PATH $fileKey");
                                  //     model.selectedImages.add(fileKey);
                                  //     printMyLog(
                                  //         'selectedImages ====> ${model.selectedImages}');
                                  //     setState(() {});
                                  //   }
                                  //
                                  //   printMyLog('path===>${file!.path}');
                                  //   Get.back();
                                  // },
                                  onTap: () => model.pickImage(ImageSource.gallery),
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
              child: SizedBox(
                height: 270.h,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      AppImages.sellImageUpload,
                      height: 60.h,
                      width: 60.w,
                    ),
                    verSpace(20.h),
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
        model.image != null
            ? Image.file(
                model.image!,
                fit: BoxFit.cover,
                width: 120,
                height: 120,
              )
            : const SizedBox(),
        verSpace(30.h),
        Divider(
          color: black131313,
          thickness: 0.5,
        ),
        verSpace(20.h),
        PersonalInfoTextField(
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Price is required';
            }
            return null;
          },
          onTap: () {},
          title: StringFile.whatIsYour,
          hintText: StringFile.priceHintText,
          controller: model.priceController,
          focusedBorderColor: true,
          titleTextShow: true,
          fontWeight: FontWeight.w400,
          keyboardType: TextInputType.number,
        ),
        verSpace(40.h),
        PersonalInfoTextField(
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Description is required';
            }
            return null;
          },
          onTap: () {},
          title: StringFile.description,
          hintText: StringFile.descriptionHintText,
          controller: model.descriptionController,
          focusedBorderColor: true,
          titleTextShow: true,
          fontWeight: FontWeight.w400,
          maxLines: 2,
        ),
        verSpace(40.h),
        PersonalInfoTextField(
          onTap: () {},
          title: StringFile.comments,
          hintText: StringFile.commentsHintText,
          controller: model.commentsController,
          focusedBorderColor: true,
          titleTextShow: false,
          fontWeight: FontWeight.w400,
          maxLines: 3,
        ),
        verSpace(10.h),
        Divider(
          color: black131313,
          thickness: 0.5,
        ),
      ],
    );
  }

  List<Widget> getFieldWidgets() {
    return List.generate(
      sellPageController.fieldsList.length,
      (index) {
        return buildField(context, sellPageController.fieldsList[index], index);
      },
    );
  }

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
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Form(
          key: sellPageController.formKey,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    verSpace(30.h),
                    Center(
                      child: getCustomText(
                        StringFile.sellYourWatch,
                        30.sp,
                        black131313,
                        weight: FontWeight.w500,
                      ),
                    ),
                    verSpace(10.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                      child: Center(
                        child: getCustomText(
                          textAlign: TextAlign.start,
                          StringFile.getAQuote,
                          25.sp,
                          black131313,
                        ),
                      ),
                    ),
                    verSpace(60.h),
                    Obx(
                      () {
                        return sellPageController.isNextPage.value
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  getCustomText(
                                    StringFile.userDetails,
                                    20.sp,
                                    black131313,
                                  ),
                                  Divider(
                                    color: black131313,
                                    thickness: 2,
                                  ),
                                  verSpace(20.h),
                                  PersonalInfoTextField(
                                    validator: (value) {
                                      if (value?.isEmpty ?? true) {
                                        return 'fullName is required';
                                      }
                                      return null;
                                    },
                                    onTap: () {},
                                    title: StringFile.fullName,
                                    hintText: StringFile.fullNameHintText,
                                    controller: sellPageController.fullNameController,
                                    focusedBorderColor: true,
                                    enabledBorder: true,
                                    readOnly: sellPageController.fullNameController.text.isEmpty ? false : true,
                                    titleTextShow: true,
                                    fontWeight: FontWeight.w300,
                                  ),
                                  verSpace(20.h),
                                  PersonalInfoTextField(
                                    validator: (value) {
                                      if (value?.isEmpty ?? true) {
                                        return 'email is required';
                                      }
                                      return null;
                                    },
                                    onTap: () {},
                                    title: StringFile.email,
                                    hintText: StringFile.enterYourEmail,
                                    controller: sellPageController.emailController,
                                    focusedBorderColor: true,
                                    enabledBorder: true,
                                    fontWeight: FontWeight.w300,
                                    readOnly: sellPageController.emailController.text.isEmpty ? false : true,
                                    titleTextShow: true,
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  verSpace(20.h),
                                  (token == null || token!.isEmpty || myProfileController.getCompanyListDataModel.value.data?.companies == null || myProfileController.getCompanyListDataModel.value.data!.companies!.isEmpty)
                                      ? const SizedBox()
                                      : getCustomText(
                                          'Name or Company Name',
                                          15.sp,
                                          black131313,
                                          weight: FontWeight.w600,
                                        ),
                                  (token == null || token!.isEmpty || myProfileController.getCompanyListDataModel.value.data?.companies == null || myProfileController.getCompanyListDataModel.value.data!.companies!.isEmpty) ? const SizedBox() : verSpace(10.h),
                                  (token == null || token!.isEmpty || myProfileController.getCompanyListDataModel.value.data?.companies == null || myProfileController.getCompanyListDataModel.value.data!.companies!.isEmpty)
                                      ? PersonalInfoTextField(
                                          validator: (value) {
                                            if (value?.isEmpty ?? true) {
                                              return 'company Name is required';
                                            }
                                            return null;
                                          },
                                          onTap: () {},
                                          title: StringFile.companyName,
                                          hintText: StringFile.companyNameHintText,
                                          controller: sellPageController.companyNameController,
                                          focusedBorderColor: true,
                                          enabledBorder: true,
                                          readOnly: sellPageController.companyNameController.text.isEmpty ? false : true,
                                          titleTextShow: true,
                                          fontWeight: FontWeight.w300,
                                        )
                                      : Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white, // Background color of the container
                                            border: Border.all(
                                              color: Colors.black38, // Border color
                                              width: 1.0, // Border width
                                            ),
                                            borderRadius: BorderRadius.circular(5.5.r), // Rounded corners
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton2<String>(
                                              isExpanded: true,
                                              hint: Text(
                                                // 'Select Company',
                                                sellPageController.selectedValue ?? 'Select Company',
                                                style: TextStyle(
                                                  color: taupeGray,
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              items: (myProfileController.getCompanyListDataModel.value.data?.companies == null || myProfileController.getCompanyListDataModel.value.data!.companies!.isEmpty)
                                                  ? [
                                                      DropdownMenuItem<String>(
                                                        value: null,
                                                        child: Text(
                                                          'No Company Data',
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            color: black131313,
                                                          ),
                                                        ),
                                                      ),
                                                    ]
                                                  : myProfileController.getCompanyListDataModel.value.data!.companies!.map((company) {
                                                      return DropdownMenuItem<String>(
                                                        value: company.name,
                                                        child: Text(
                                                          company.name ?? '',
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            color: black131313,
                                                          ),
                                                        ),
                                                      );
                                                    }).toList(),
                                              value: sellPageController.selectedValue,
                                              onChanged: (String? value) {
                                                // Find the selected company by name
                                                final selectedCompany = myProfileController.getCompanyListDataModel.value.data!.companies!.firstWhere(
                                                  (company) => company.name == value,
                                                  orElse: () => Company(id: '', name: ''), // Default value in case not found
                                                );

                                                setState(() {
                                                  sellPageController.selectedValue = value;
                                                  sellPageController.selectedCompanyId = selectedCompany.id;
                                                  printMyLog('selectedValue=====>${sellPageController.selectedValue}');
                                                  printMyLog('id=====>${sellPageController.selectedCompanyId}');
                                                });
                                              },
                                              buttonStyleData: ButtonStyleData(
                                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                                height: 43.h,
                                                width: double.infinity,
                                              ),
                                              menuItemStyleData: MenuItemStyleData(
                                                height: 43.h,
                                              ),
                                              dropdownStyleData: const DropdownStyleData(
                                                maxHeight: 300,
                                              ),
                                            ),
                                          ),
                                        ),
                                  verSpace(20.h),
                                  PersonalInfoTextField(
                                    titleTextShow: true,
                                    validator: (value) {
                                      if (value?.isEmpty ?? true) {
                                        return 'address is required';
                                      }
                                      return null;
                                    },
                                    onTap: () {},
                                    title: StringFile.address,
                                    hintText: StringFile.enterYourAddress,
                                    controller: sellPageController.addressController,
                                    focusedBorderColor: true,
                                    readOnly: sellPageController.addressController.text.isEmpty ? false : true,
                                    enabledBorder: true,
                                    fontWeight: FontWeight.w300,
                                  ),
                                  verSpace(20.h),
                                  PersonalInfoTextField(
                                    validator: (value) {
                                      if (value?.isEmpty ?? true) {
                                        return 'phone is required';
                                      }
                                      return null;
                                    },
                                    onTap: () {},
                                    titleTextShow: true,
                                    title: StringFile.phone,
                                    hintText: StringFile.enterYourPhoneNumber,
                                    controller: sellPageController.phoneNumberController,
                                    focusedBorderColor: true,
                                    enabledBorder: true,
                                    readOnly: sellPageController.phoneNumberController.text.isEmpty ? false : true,
                                    fontWeight: FontWeight.w300,
                                    keyboardType: TextInputType.phone,
                                  ),
                                  verSpace(20.h),
                                  // CustomAppButton(
                                  //   width: 100.h,
                                  //   text: StringFile.submit,
                                  //   textColor: backgroundColor,
                                  //   border: Border.all(
                                  //       color: backgroundColor, width: 1),
                                  //   buttonTapped: () {
                                  //     FieldData model = FieldData();
                                  //     if (sellPageController
                                  //             .formKey.currentState!
                                  //             .validate() &&
                                  //         model.selectedImages.isEmpty) {
                                  //       sellApiCall(context);
                                  //       printMyLog('isNextPage==1');
                                  //     }
                                  //   },
                                  //   color: black131313,
                                  // ),
                                  CustomAppButton(
                                    width: 100.h,
                                    text: StringFile.submit,
                                    textColor: backgroundColor,
                                    border: Border.all(color: backgroundColor, width: 1),
                                    buttonTapped: () {
                                      FieldData model = FieldData();
                                      // Validate the form first
                                      if (sellPageController.formKey.currentState!.validate()) {
                                        sellApiCall(context);
                                        printMyLog('isNextPage==1');
                                      }
                                    },
                                    color: black131313,
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  getCustomText(
                                    StringFile.watchDetails,
                                    20.sp,
                                    black131313,
                                  ),
                                  Divider(
                                    color: black131313,
                                    thickness: 2,
                                  ),
                                  verSpace(10.h),
                                  ...getFieldWidgets(),
                                  verSpace(10.h),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      verSpace(10.h),
                                      getCustomText(
                                        'Have more than one watch to sell?',
                                        20.sp,
                                        black131313,
                                        weight: FontWeight.w500,
                                        textAlign: TextAlign.center,
                                      ),
                                      verSpace(10.h),
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            addField();
                                          });
                                        },
                                        child: getCustomText(
                                          'Add Additional Watch',
                                          16.sp,
                                          black131313,
                                          textDecoration: TextDecoration.underline,
                                          decorationColor: black131313,
                                          decorationThickness: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  verSpace(10.h),
                                  Divider(
                                    color: black131313,
                                    thickness: 0.5,
                                  ),
                                  verSpace(15.h),
                                  sellPageController.fieldsList.isEmpty
                                      ? const SizedBox()
                                      : CustomAppButton(
                                          width: 100.h,
                                          text: StringFile.next,
                                          textColor: backgroundColor,
                                          border: Border.all(color: backgroundColor, width: 1),
                                          buttonTapped: () {
                                            bool hasEmptyImageList = sellPageController.fieldsList.any(
                                              (model) => model.sImages.isEmpty,
                                            );

                                            setState(() {
                                              // Reset the validation message visibility initially
                                              _showValidationMessage = false;

                                              if (hasEmptyImageList) {
                                                // Show validation message
                                                _showValidationMessage = true;
                                                getX.Get.snackbar(
                                                  "Error",
                                                  'Please select at least one image for all fields.',
                                                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                                                  colorText: black131313,
                                                  backgroundColor: colorBlack26,
                                                );

                                                return; // Stop further execution if any image list is empty
                                              }
                                            });

                                            // Proceed to validate the form only if there are no empty image lists
                                            if (sellPageController.formKey.currentState != null && sellPageController.formKey.currentState!.validate() && !hasEmptyImageList) {
                                              // Set isNextPage to true only if form validation passes and image lists are not empty
                                              sellPageController.isNextPage.value = true;
                                              printMyLog('isNextPage set to true');
                                            } else {
                                              printMyLog('Form state is null or validation failed');
                                            }
                                          },
                                          color: black131313,
                                        ),
                                ],
                              );
                      },
                    ),
                    verSpace(40.h),
                  ],
                ),
              ),
              const FooterBarMobile(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> sellApiCall(BuildContext context) async {
    // Show a loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(
            color: Color(0xff384DAA),
            strokeWidth: 1.5,
          ),
        );
      },
    );
    SharedPreferences preferences = await SharedPreferences.getInstance();
    try {
      var uri = Uri.parse("$baseUri/sell");

      // Create headers
      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
        'Authorization': 'Bearer ${preferences.getString("token")}',
      };
      List<Map<String, dynamic>> sellRequestsList = sellPageController.fieldsList.map((model) {
        return {"name": model.brandController.text, "supportAssetUrl": model.selectedImages, "price": model.priceController.text, "refNo": model.referenceNumberController.text, "model": model.modelController.text, "watchCondition": model.conditionController.text, "comments": model.commentsController.text, "isOriginalPapers": model.isSelected[0], "isOriginalBox": model.isSelected[1], "extact": model.isSelected[2], "others": model.isSelected[3], if (model.isSelected[3]) "otherPackage": model.enterOtherTypesController.text, "description": model.descriptionController.text, "mainAssetUrl": model.selectedImages[0]};
      }).toList();
      // Create the body
      Map<String, dynamic> body = {
        "sellRequests": sellRequestsList,
        "userDetails": {
          "fullName": sellPageController.fullNameController.text,
          "email": sellPageController.emailController.text,
          "address": sellPageController.addressController.text,
          "phone": sellPageController.phoneNumberController.text,
          "companyName": sellPageController.selectedValue,
        }
      };

      // Log the request for debugging
      printMyLog('Request Body: ${json.encode(body)}');

      final response = await http.post(
        uri,
        headers: headers, // Include headers
        body: json.encode(body),
      );
      Navigator.of(context).pop();
      if (response.statusCode == 200) {
        printMyLog("Response: ${response.body}");
        printMyLog("statusCode: ${response.statusCode}");
        printMyLog("Response: $uri");
        var data = json.decode(response.body);

        if (data is Map<String, dynamic> && data.containsKey('data') && data['data'] is List) {
          // Access the first item in the data list
          var firstItem = (data['data'] as List).first;

          if (firstItem is Map<String, dynamic>) {
            printMyLog('Status: ${firstItem['status']}');
            // Print other fields as needed
            printMyLog('ID: ${firstItem['id']}');
            Navigator.of(context).pop();
            showCustomToast(
              title: 'Success',
              description: '${data["message"]}',
              type: ToastificationType.success,
              borderColor: greenColor,
              progressColor: greenColor,
              icon: Icons.check_circle,
            );
            clearFields();
          } else {
            throw Exception('Unexpected item format in data list');
          }
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        var errorMessage = json.decode(response.body);
        showCustomToast(
          title: 'Error',
          description: '${errorMessage["error"]["message"]}',
          type: ToastificationType.error,
          borderColor: orangeColor,
          progressColor: orangeColor,
          icon: Icons.warning_rounded,
        );
        printMyLog('Error: ${response.statusCode} - ${response.reasonPhrase}');
        printMyLog('Response Body: ${response.body}'); // Log the error details
      }
    } catch (e) {
      showCustomToast(
        title: 'Error',
        description: '$e',
        type: ToastificationType.error,
        borderColor: orangeColor,
        progressColor: orangeColor,
        icon: Icons.warning_rounded,
      );
      printMyLog('Error 1: $e');
    }
  }

  void clearFields() {
    for (var model in sellPageController.fieldsList) {
      model.brandController.clear();
      model.sImages.clear();
      model.priceController.clear();
      model.referenceNumberController.clear();
      model.modelController.clear();
      model.conditionController.clear();
      model.commentsController.clear();
      model.isSelected.assignAll([false, false, false, false]);
      model.enterOtherTypesController.clear();
      model.descriptionController.clear();
    }
    printMyLog('All fields cleared after API call.');
  }
}
