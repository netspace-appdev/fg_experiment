import 'dart:convert';
import 'dart:io';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/model/get_company_list_data_model/get_company_list_data_model.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:http/http.dart' as http;
import 'package:shaerylproject/utils/widgets/custom_widgets.dart';
import 'package:toastification/toastification.dart';

import '../../utils/theme_data/color_util.dart';

class SellPageController extends GetxController {
  static SellPageController get to => Get.find();

  final formKey = GlobalKey<FormState>();

  RxBool isWatchRemoved = false.obs;

  List<FieldData> fieldsList = [];

  RxBool isNextPage = false.obs;

  TextEditingController fullNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController companyNameController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  String? selectedValue;
  Company? selectedCompany;
  String? selectedCompanyId;

  //-------------------api call---------------

  TextEditingController subscribeEmailController = TextEditingController();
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
      var response = await http.post(Uri.parse("$baseUri/subscriber"), headers: {
        "Accept": "application/json"
      }, body: {
        "email": subscribeEmailController.text,
      });

      printMyLog("StatusCode=====${response.statusCode}");
      printMyLog("body=====${response.body}");

      // Close the loading dialog
      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        printMyLog("object=====>${data["message"]}");
        printMyLog("subscribe=====${response.body}");
        showCustomToast(
          title: 'Success',
          description: '${data["message"]}',
          type: ToastificationType.success,
          borderColor: greenColor,
          progressColor: greenColor,
          icon: Icons.check_circle,
        );
        emailController.clear();
      } else {
        final data = json.decode(response.body);

        printMyLog('Error====>${data["error"]['message']}');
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
}

class FieldData extends GetxController {
  TextEditingController brandController = TextEditingController();
  TextEditingController modelController = TextEditingController();
  TextEditingController referenceNumberController = TextEditingController();
  TextEditingController conditionController = TextEditingController();
  TextEditingController enterOtherTypesController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController commentsController = TextEditingController();
  var isSelected = <bool>[].obs;

  final checkList = [
    StringFile.originalBox,
    StringFile.originalPapers,
    StringFile.extract,
    StringFile.others,
  ].obs;

  FieldData() {
    isSelected.value = List.filled(checkList.length, false);
  }

  void toggleSelection(int index) {
    isSelected[index] = !isSelected[index];
  }

  ImagePicker picker = ImagePicker();
  File? image;

  bool showValidationMessage = false;
  bool imageUpdated = false;
  final List<Map<String, String>> staticImages = [
    {
      'url': 'https://asn-uat-design.shaeryldatatech.in/front.jpg',
      'title': 'Front Image',
      'g_image': '',
    },
    {
      'url': 'https://asn-uat-design.shaeryldatatech.in/back.jpg',
      'title': 'Back Image',
      'g_image': '',
    },
    {
      'url': 'https://asn-uat-design.shaeryldatatech.in/side.jpg',
      'title': 'Side Image',
      'g_image': '',
    },
    {
      'url': 'https://asn-uat-design.shaeryldatatech.in/boxandpaper.png',
      'title': 'Box and Papers',
      'g_image': '',
    },
  ];
  // final List<String> sImages = [].obs;
  final RxList<String> sImages = <String>[].obs;
  final RxList<Map<String, String>> addedImages = <Map<String, String>>[].obs;

  void updateImageInList(String imagePath) {
    bool imageUpdated = true;
    // bool imageUpdated = false;

    sImages.add(imagePath);
    if (imageUpdated) {
      addedImages.add({'url': imagePath, 'title': 'New Image', 'g_image': ''});
    }
  }

  void removeImage(int index) {
    if (sImages.length > index) {
      sImages.remove(sImages[index]);
    }
  }

  Future<void> pickImage(ImageSource source) async {
    XFile? file = await picker.pickImage(source: source);
    if (file != null) {
      // updateImageInList(fileKey);
      String fileKey = 'blob:https://asn-uat-design.shaeryldatatech.in/${file.path.split('/').last}';
      updateImageInList(file.path);
      printMyLog("IMAGE PATH $fileKey");
      printMyLog('selectedImages ====> $sImages');
      selectedImages.add(fileKey);
      printMyLog('selectedImages ====> $selectedImages');
    }
    printMyLog('path===>${file?.path}');
    Get.back();
  }

  List selectedImages = [];
}
