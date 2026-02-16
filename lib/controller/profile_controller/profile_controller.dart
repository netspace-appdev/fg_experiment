import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;
import 'package:flutter_idensic_mobile_sdk_plugin/flutter_idensic_mobile_sdk_plugin.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/state_manager.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/model/kyc_access_token_model/kyc_access_token_model.dart';
import 'package:shaerylproject/model/profile_model/profile_model.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import '../../model/get_company_list_data_model/get_company_list_data_model.dart';
import '../../model/get_user_address_model/get_user_address_model.dart';
import 'package:flutter/material.dart';

import '../../utils/theme_data/color_util.dart';
import '../../utils/widgets/custom_widgets.dart';

class MyProfileController extends GetxController {
  static MyProfileController get to => Get.find();
  Rx<ProfileModel> profileModel = ProfileModel().obs;

  Rx<GetCompanyListDataModel> getCompanyListDataModel = GetCompanyListDataModel().obs;
  Rx<GetUserAddressModel> getUserAddressModel = GetUserAddressModel().obs;

  List<Map<String, dynamic>> basicInfoList = [
    {
      "title": StringFile.firstName,
      "name": StringFile.yasmine,
    },
    {
      "title": StringFile.lastName,
      "name": StringFile.sakr,
    },
    {
      "title": StringFile.username,
      "name": StringFile.yasmineSakr,
    },
    {
      "title": StringFile.emailAddress,
      "name": StringFile.emailId1,
    },
    {
      "title": StringFile.phoneNumber,
      "name": StringFile.number1,
    },
  ];

  List<Map<String, dynamic>> drawerList = [{}, {}];

  List<String> addressBook = [
    StringFile.primaryResidential,
    StringFile.primaryShipping,
    StringFile.primaryBilling,
  ];

  List<String> addressBook1 = [
    'PRIMARY_RESIDENTIAL',
    'PRIMARY_SHIPPING',
    'PRIMARY_BILLING',
  ];
  RxString selectedValue = ''.obs;
  RxBool editData = false.obs;
  RxString dialCode = '+91'.obs;

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController emailAddressNameController = TextEditingController();
  TextEditingController myMobileNumberController = TextEditingController();
  RxString shippingAddress = ''.obs;

  TextEditingController addressLine1Controller = TextEditingController();
  TextEditingController addressLine2Controller = TextEditingController();
  RxString selectedCountry = "Select Country".obs;
  RxInt userAddressId = 0.obs;
  RxBool showError = false.obs;

  TextEditingController newNameController = TextEditingController();
  TextEditingController newEmailController = TextEditingController();
  TextEditingController newRegistrationController = TextEditingController();
  TextEditingController newAddressController = TextEditingController();
  TextEditingController newUBOController = TextEditingController();
  TextEditingController newYearController = TextEditingController();

  final nameFocusNode = FocusNode();
  final emailFocusNode = FocusNode();
  final registrationFocusNode = FocusNode();
  final addressFocusNode = FocusNode();
  final uboFocusNode = FocusNode();
  final yearFocusNode = FocusNode();

  final ImagePicker picker = ImagePicker();
  var selectedImages = <File>[].obs;
  RxBool isImageErrorVisible = false.obs;

  void clearSelectedImages() {
    selectedImages.clear();
  }

  RxBool billingAddress = false.obs;
  final isAddressSaved = false.obs;
  RxString addressError = "".obs;
  //-------------------api call----------------------

  RxBool isActive = false.obs;
  RxBool isKycAccessRefresh = false.obs;
  RxString kycToken = "".obs;

  RxBool isSubmitting = false.obs;

  RxDouble percentage = 0.0.obs;
  RxString kycStatus = ''.obs;
  RxString customMessage = "0% Complete".obs;

  Future<void> profileApi() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    var userId = preferences.getString("UserID");
    var response = await http.get(
      Uri.parse("$baseUri/user/profile"),
      headers: {
        'Authorization': 'Bearer ${preferences.getString("token")}',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      printMyLog("UID==${response.body} token${preferences.getString("token")} UID $userId");

      firstNameController.text = data["data"]["firstName"] ?? "";
      lastNameController.text = data["data"]["lastName"] ?? "";
      userNameController.text = data["data"]["userName"] ?? "";
      emailAddressNameController.text = data["data"]["email"] ?? "";
      myMobileNumberController.text = data["data"]["phone"] ?? "";
      dialCode.value = data["data"]["countryCode"] ?? "";
      kycStatus.value = data["data"]["kycStatus"] ?? "";

      // Set percentage based on kycStatus
      if (kycStatus.value == "Completed") {
        percentage.value = 100; // 100% for completed
        customMessage.value = "100% Complete";
      } else if (kycStatus.value == "Pending") {
        percentage.value = 80; // 80% for pending
        customMessage.value = "80% Complete";
      }

      MyProfileController.to.profileModel.value = ProfileModel.fromJson(data);
      printMyLog("firstName===>${MyProfileController.to.profileModel.value.data?.firstName}");
      isActive.value = false;

      await preferences.setString("address", '${MyProfileController.to.profileModel.value.data?.addresses?[0].addressLine2}');
      String saveAddress = preferences.getString("address") ?? '';
      printMyLog("g===$saveAddress");
    }
  }

  Future<void> upDateApi(BuildContext context) async {
    isSubmitting.value = true;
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
      SharedPreferences preferences = await SharedPreferences.getInstance();

      var uri = Uri.parse("$baseUri/user/profile");

      // Create the headers
      Map<String, String> headers = {"Accept": "application/json", 'Authorization': 'Bearer ${preferences.getString("token")}', "Content-Type": "application/json"};

      // Create the body
      Map<String, dynamic> body = {"firstName": firstNameController.text, "lastName": lastNameController.text, "userName": userNameController.text, "email": emailAddressNameController.text, "countryCode": dialCode.value, "phone": myMobileNumberController.text};

      // Make the PATCH request
      final response = await http.patch(
        uri,
        headers: headers,
        body: json.encode(body),
      );

      // Handle the response
      if (response.statusCode == 200) {
        printMyLog("editUserProfile==${response.body}");
        var data = json.decode(response.body);

        if (context.mounted) {
          profileModel.value = ProfileModel.fromJson(data);
          Navigator.of(context).pop();
        }
        showCustomToast(
          title: 'Success',
          description: '${data["message"]}',
          type: ToastificationType.success,
          borderColor: greenColor,
          progressColor: greenColor,
          icon: Icons.check_circle,
        );
        // editData.value = false;
        printMyLog('UpDateId===>${data['data']['id']}');
      } else {
        if (context.mounted) {
          Navigator.of(context).pop();
        } // Close the loading dialog
        printMyLog('Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      printMyLog('Error: $e');
    } finally {
      isSubmitting.value = false; // End loading
    }
  }

  Future<void> uploadImage(File imageFile) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${preferences.getString("token")}'};

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('https://asn-api-uat.shaeryldatatech.in/user/profile/image'),
    );

    // Adding the file to the request
    String fileName = basename(imageFile.path);
    String mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';

    printMyLog("mimeType====>$mimeType");

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        filename: fileName,
        contentType: MediaType.parse(mimeType),
      ),
    );

    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      // printMyLog("response=====>${await response.stream.bytesToString()}");
      String responseString = await response.stream.bytesToString();
      var jsonResponse = jsonDecode(responseString);

      // Log the response
      printMyLog("Response: $responseString");

      // Extract and display the "message"
      if (jsonResponse.containsKey('message')) {
        String message = jsonResponse['message'];
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Success'),
          description: Text(message),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: BorderSide(color: greenColor, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: greenColor, linearMinHeight: 4.h),
          icon: Icon(
            Icons.check_circle_rounded,
            color: greenColor,
          ),
        );
      } else {
        printMyLog("Message key not found in response");
      }
    } else {
      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.flatColored,
        title: const Text('Error'),
        description: Text("${response.reasonPhrase}"),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.topLeft,
        borderSide: BorderSide(color: orangeColor, width: 2),
        foregroundColor: mediumGray,
        backgroundColor: whiteColor,
        progressBarTheme: ProgressIndicatorThemeData(color: orangeColor, linearMinHeight: 4.h),
        icon: Icon(
          Icons.warning_rounded,
          color: orangeColor,
        ),
      );
      printMyLog('Error: ${response.reasonPhrase}');
    }
  }

  Future<String> uploadFile(File file) async {
    // Simulate a file upload and return a valid file key
    String fileKey = 'company/${file.path.split('/').last}'; // You can replace this with actual upload logic

    // Log the file path and key for debugging
    printMyLog("File Path: ${file.path}, Generated File Key: $fileKey");

    return fileKey;
  }

  Future<void> addNewCompanyApi(BuildContext context) async {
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
      SharedPreferences preferences = await SharedPreferences.getInstance();
      var uri = Uri.parse("$baseUri/company");

      // Create the headers
      Map<String, String> headers = {"Accept": "application/json", 'Authorization': 'Bearer ${preferences.getString("token")}', "Content-Type": "application/json"};

      // Upload selected images and prepare the companyDocuments array
      List<Map<String, String>> companyDocuments = [];

      printMyLog("Selected images: $selectedImages");

      for (var image in selectedImages) {
        String fileKey = await uploadFile(image);
        String mimeType = lookupMimeType(fileKey) ?? 'image/jpeg';
        printMyLog("mimeType====>$mimeType");
        companyDocuments.add({
          "fileType": "${MediaType.parse(mimeType)}",
          // You can dynamically set the file type
          "key": fileKey
        });

        printMyLog("Uploaded fileKey: $fileKey");
        printMyLog("Updated companyDocuments: $companyDocuments");
      }

      printMyLog("Final companyDocuments: $companyDocuments");

      // Create the body
      Map<String, dynamic> body = {"name": newNameController.text, "email": newEmailController.text, "registrationNumber": newRegistrationController.text, "ubo": newUBOController.text, "year": newYearController.text, "address": newAddressController.text, "companyDocuments": companyDocuments};
      printMyLog("body=====>$body");
      final response = await http.post(
        uri,
        headers: headers,
        body: json.encode(body),
      );
      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        printMyLog("editUserProfile==${response.body}");
        var data = json.decode(response.body);

        if (context.mounted) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.flatColored,
            title: const Text('successfully'),
            description: Text("${data['message']}"),
            autoCloseDuration: const Duration(seconds: 4),
            alignment: Alignment.topLeft,
            borderSide: BorderSide(color: greenColor, width: 2),
            foregroundColor: mediumGray,
            backgroundColor: whiteColor,
            progressBarTheme: ProgressIndicatorThemeData(color: greenColor, linearMinHeight: 4.h),
            icon: Icon(
              Icons.check_circle,
              color: greenColor,
            ),
          );
          Navigator.of(context).pop();
        }
        newNameController.clear();
        newEmailController.clear();
        newRegistrationController.clear();
        newUBOController.clear();
        newYearController.clear();
        newAddressController.clear();

        selectedImages.clear();
        companyDocuments.clear();
        await getCompanyListData();
        printMyLog('UpDateId===>${data['data']['id']}');
      } else {
        var data = json.decode(response.body);
        if (context.mounted) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.flatColored,
            title: const Text('Error'),
            description: Text("${data['error']['message']}"),
            autoCloseDuration: const Duration(seconds: 4),
            alignment: Alignment.topLeft,
            borderSide: BorderSide(color: orangeColor, width: 2),
            foregroundColor: mediumGray,
            backgroundColor: whiteColor,
            progressBarTheme: ProgressIndicatorThemeData(color: orangeColor, linearMinHeight: 4.h),
            icon: Icon(
              Icons.warning_rounded,
              color: orangeColor,
            ),
          );
        }
        printMyLog('Error: ${response.statusCode} - ${response.reasonPhrase}');
        printMyLog('Error: ${response.body}');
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
          borderSide: BorderSide(color: orangeColor, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(color: orangeColor, linearMinHeight: 4.h),
          icon: Icon(
            Icons.warning_rounded,
            color: orangeColor,
          ),
        );
      }
      printMyLog('Error: $e');
    }
  }

  Future<void> getCompanyListData() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();

    try {
      var uri = "$baseUri/company?page=1&items=50";
      var response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );
      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("uri 1 : $uri");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        getCompanyListDataModel.value = GetCompanyListDataModel.fromJson(data);
        isActive.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (getCompanyListDataModel.value.data?.companies != null && getCompanyListDataModel.value.data!.companies!.isNotEmpty) {
      printMyLog("company name First Data ID: ${getCompanyListDataModel.value.data!.companies!.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  Future<void> getUserAddress() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();

    try {
      var uri = "$baseUri/userAddress";
      var response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");
      printMyLog("user address uri : $uri");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        getUserAddressModel.value = GetUserAddressModel.fromJson(data);
        isActive.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (getUserAddressModel.value.data != null && getUserAddressModel.value.data!.isNotEmpty) {
      printMyLog("user address First Data ID: ${getUserAddressModel.value.data!.first.id}");
    } else {
      printMyLog("Detail model or data is null or empty");
    }
  }

  // Future<void> upDateUserAddress(BuildContext context) async {
  //   // Show a loading dialog
  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return const Center(
  //         child: CircularProgressIndicator(
  //           color: Color(0xff384DAA),
  //           strokeWidth: 1.5,
  //         ),
  //       );
  //     },
  //   );
  //
  //   try {
  //     SharedPreferences preferences = await SharedPreferences.getInstance();
  //     var uri = Uri.parse("$baseUri/userAddress/${userAddressId.value}");
  //
  //     // Create the headers
  //     Map<String, String> headers = {
  //       "Accept": "application/json",
  //       'Authorization': 'Bearer ${preferences.getString("token")}',
  //       "Content-Type": "application/json"
  //     };
  //
  //     // Create the body
  //     Map<String, dynamic> body = {
  //       "addressType": selectedValue.value,
  //       "buildingName": addressLine1Controller.text,
  //       "addressLine2": addressLine2Controller.text,
  //       "country": selectedCountry.value
  //     };
  //
  //     printMyLog("uri=====>$uri");
  //     printMyLog("body=====>${json.encode(body)}");
  //
  //     final response = await http.patch(
  //       uri,
  //       headers: headers,
  //       body: json.encode(body),
  //     );
  //     Navigator.of(context).pop();
  //     if (response.statusCode == 200) {
  //       printMyLog("editUserAddress==${response.body}");
  //       var data = json.decode(response.body);
  //
  //       if (context.mounted) {
  //         Navigator.of(context).pop();
  //       }
  //       getUserAddress();
  //       printMyLog('UpDateId===>${data['data']['id']}');
  //     } else {
  //       if (context.mounted) {
  //         toastification.show(
  //           type: ToastificationType.success,
  //           style: ToastificationStyle.flatColored,
  //           title: const Text('Error'),
  //           description:
  //           Text("${response.statusCode} - ${response.reasonPhrase}"),
  //           autoCloseDuration: const Duration(seconds: 4),
  //           alignment: Alignment.topLeft,
  //           borderSide:  BorderSide(color: orangeColor, width: 2),
  //           foregroundColor: mediumGray,
  //           backgroundColor: whiteColor,
  //           progressBarTheme: ProgressIndicatorThemeData(
  //               color: orangeColor, linearMinHeight: 4.h),
  //           icon:  Icon(
  //             Icons.warning_rounded,
  //             color: orangeColor,
  //           ),
  //         );
  //       } // Close the loading dialog
  //       printMyLog('Error: ${response.statusCode} - ${response.reasonPhrase}');
  //     }
  //   } catch (e) {
  //     if (context.mounted) {
  //       toastification.show(
  //         type: ToastificationType.success,
  //         style: ToastificationStyle.flatColored,
  //         title: const Text('Error'),
  //         description: Text("$e"),
  //         autoCloseDuration: const Duration(seconds: 4),
  //         alignment: Alignment.topLeft,
  //         borderSide:  BorderSide(color: orangeColor, width: 2),
  //         foregroundColor: mediumGray,
  //         backgroundColor: whiteColor,
  //         progressBarTheme: ProgressIndicatorThemeData(
  //             color: orangeColor, linearMinHeight: 4.h),
  //         icon:  Icon(
  //           Icons.warning_rounded,
  //           color: orangeColor,
  //         ),
  //       );
  //       printMyLog('Error 1: $e');
  //     }
  //     printMyLog('Error: $e');
  //   }
  // }

  Future<void> upDateUserAddress(BuildContext context) async {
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
      SharedPreferences preferences = await SharedPreferences.getInstance();

      // Determine if the request should be POST (new address) or PATCH (update address)
      var isNewAddress = userAddressId.value == 0;

      var uri = Uri.parse(isNewAddress
              ? "$baseUri/userAddress" // POST to create a new address
              : "$baseUri/userAddress/${userAddressId.value}" // PATCH to update an existing address
          );

      // Create the headers
      Map<String, String> headers = {"Accept": "application/json", 'Authorization': 'Bearer ${preferences.getString("token")}', "Content-Type": "application/json"};

      // Create the body
      Map<String, dynamic> body = {"addressType": selectedValue.value, "buildingName": addressLine1Controller.text, "addressLine2": addressLine2Controller.text, "country": selectedCountry.value};

      printMyLog("uri=====>$uri");
      printMyLog("body=====>${json.encode(body)}");

      // Make the appropriate HTTP request (POST or PATCH)
      final response = isNewAddress
          ? await http.post(uri, headers: headers, body: json.encode(body)) // POST request
          : await http.patch(uri, headers: headers, body: json.encode(body)); // PATCH request

      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        printMyLog("editUserAddress==${response.body}");
        var data = json.decode(response.body);

        if (context.mounted) {
          Navigator.of(context).pop();
        }

        getUserAddress(); // Refresh the addresses after success
        printMyLog('UpDateId===>${data['data']['id']}');

        addressLine1Controller.clear();
        addressLine2Controller.clear();
        selectedCountry.value = '';
        userAddressId.value = 0;
      } else {
        // Handle errors
        if (context.mounted) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.flatColored,
            title: const Text('Error'),
            description: Text("${response.statusCode} - ${response.reasonPhrase}"),
            autoCloseDuration: const Duration(seconds: 4),
            alignment: Alignment.topLeft,
            borderSide: BorderSide(color: orangeColor, width: 2),
            foregroundColor: mediumGray,
            backgroundColor: whiteColor,
            progressBarTheme: ProgressIndicatorThemeData(
              color: orangeColor,
              linearMinHeight: 4.h,
            ),
            icon: Icon(
              Icons.warning_rounded,
              color: orangeColor,
            ),
          );
        }

        printMyLog('Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      // Handle any exceptions
      if (context.mounted) {
        toastification.show(
          type: ToastificationType.success,
          style: ToastificationStyle.flatColored,
          title: const Text('Error'),
          description: Text("$e"),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topLeft,
          borderSide: BorderSide(color: orangeColor, width: 2),
          foregroundColor: mediumGray,
          backgroundColor: whiteColor,
          progressBarTheme: ProgressIndicatorThemeData(
            color: orangeColor,
            linearMinHeight: 4.h,
          ),
          icon: Icon(
            Icons.warning_rounded,
            color: orangeColor,
          ),
        );
      }
      printMyLog('Error 1: $e');
    }
  }

  Rx<KycAccessTokenModel> kycAccessTokenModel = KycAccessTokenModel().obs;
  Future<void> getKycAccessTokenApi() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();

    try {
      var response = await http.get(
        Uri.parse("$baseUri/kyc/accessToken"),
        headers: {
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
      );

      printMyLog("Response Status Code: ${response.statusCode}");
      printMyLog("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        kycAccessTokenModel.value = KycAccessTokenModel.fromJson(data);
        kycToken.value = kycAccessTokenModel.value.data?.token ?? '';
        printMyLog("kycToken 2====>${kycToken.value}");
        isKycAccessRefresh.value = false;
      } else {
        printMyLog('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      printMyLog('Error occurred: $e');
    }

    if (kycAccessTokenModel.value.data != null) {
      printMyLog("kyc token: ${kycAccessTokenModel.value.data?.token}");
    } else {
      printMyLog("kyc accessToken model or data is null or empty");
    }
  }

//----------------------------------------------

  @override
  Future<void> onInit() async {
    super.onInit();
    // Call the API and await its completion before proceeding
    await getKycAccessTokenApi();
    // Now, these values should be updated after the API call completes
    printMyLog("kycToken 1====>${kycToken.value}");
    printMyLog("kycToken 3====>${kycAccessTokenModel.value.data?.token}");

    // Update the UI or the state after values are set
    update();
  }

  //----------kyc code------

  var useDismissTimer = false;
  var useApplicantConf = false;
  var usePreferredDocumentDefinitions = false;
  var useDisableAnalytics = false;
  var useCustomStrings = false;
  var useCustomTheme = false;
  var useDisableAutoCloseOnApprove = false;
  SNSMobileSDK? snsMobileSDK;
///Satya start
/*  void launchSDK(String email, String phone) async {
    final String accessToken = "$kycToken";

    onTokenExpiration() async {
      // call your backend to fetch a new access token (this is just an example)
      return Future<String>.delayed(const Duration(seconds: 2), () => "$kycToken");
    }

    final builder = SNSMobileSDK.init(accessToken, onTokenExpiration);

    setupOptionalHandlers(builder, email, phone);
    setupTheme(builder);

    snsMobileSDK = builder
        .withLocale(Locale("en")) // https://api.flutter.dev/flutter/dart-ui/Locale-class.html
        .withDebug(true) // set debug mode if required
        .build();

    final result = await snsMobileSDK!.launch();

    printMyLog("Completed with result: $result");
  }

  void setupOptionalHandlers(SNSMobileSDKBuilder builder, String email, String phone) {
    if (useApplicantConf) {
      builder.withApplicantConf({"email": "test@test.com", "phone": "123456789"});
    }

    if (usePreferredDocumentDefinitions) {
      builder.withPreferredDocumentDefinitions({
        "IDENTITY": {"idDocType": "PASSPORT", "country": "USA"},
        "IDENTITY2": {"idDocType": "DRIVERS", "country": "FRA"}
      });
    }

    if (useDisableAnalytics) {
      builder.withAnalyticsEnabled(false);
    }

    if (useCustomStrings) {
      builder.withStrings({"sns_general_poweredBy": "Custom watermark"});
    }

    if (useDisableAutoCloseOnApprove) {
      builder.withAutoCloseOnApprove(0);
    }

    onStatusChanged(SNSMobileSDKStatus newStatus, SNSMobileSDKStatus prevStatus) {
      printMyLog("onStatusChanged: $prevStatus -> $newStatus");

      // just to show how dismiss() method works
      if (useDismissTimer && prevStatus == SNSMobileSDKStatus.Ready) {
        Timer(const Duration(seconds: 10), () {
          snsMobileSDK?.dismiss();
        });
      }
    }

    onEvent(SNSMobileSDKEvent event) {
      printMyLog("onEvent: $event");
    }

    onActionResult(SNSMobileSDKActionResult result) {
      printMyLog("onActionResult: $result");

      // you must return a `Future` that in turn should be completed with a value of `SNSActionResultHandlerReaction` type
      // you could pass `.Cancel` to force the user interface to close, or `.Continue` to proceed as usual
      return Future.value(SNSActionResultHandlerReaction.Continue);
    }

    builder.withHandlers(onStatusChanged: onStatusChanged, onActionResult: onActionResult, onEvent: onEvent);
  }

  void setupTheme(SNSMobileSDKBuilder builder) {
    if (!useCustomTheme) {
      return;
    }

    builder.withTheme({
      "universal": {
        "fonts": {
          "assets": [
            // refers to the ttf/otf files (ios needs them to register fonts before they could be used)
            {"name": "Scriptina", "file": "assets/fonts/SCRIPTIN.ttf"},
            {"name": "Caslon Antique", "file": "assets/fonts/Caslon Antique.ttf"},
            {"name": "Requiem", "file": "assets/fonts/Requiem.ttf"},
            {"name": "DAGGERSQUARE", "file": "assets/fonts/DAGGERSQUARE.otf"},
            {"name": "Plasma Drip (BRK)", "file": "assets/fonts/plasdrip.ttf"}
          ],
          "headline1": {
            "name": "Scriptina", // use ttf's `Full Name` or the name of any system font installed, or omit the key to keep the default font-face
            "size": 40 // in points
          },
          "headline2": {"size": 22},
          "subtitle1": {"name": "DAGGERSQUARE", "size": 20},
          "subtitle2": {"name": "Plasma Drip (BRK)", "size": 18},
          "body": {"name": "Caslon Antique", "size": 16},
          "caption": {"name": "Requiem", "size": 12}
        },
        "images": {
          "iconMail": "assets/img/mail-icon.png", // either an image name or a path to the image (the size in points equals the size in pixels)
          "iconClose": {
            "image": "assets/img/cross-icon.png",
            "scale": 3, // adjusts the "logical" size (in points), points=pixels/scale
            "rendering": "template" // "template" or "original"
          },
          "verificationStepIcons": {
            "identity": {"image": "assets/img/robot-icon.png", "scale": 3},
          }
        },
        "colors": {
          "navigationBarItem": {
            "light": "#FF000080", // #RRGGBBAA - white with 50% alpha
            "dark": "0x80FF0000" // 0xAARRGGBB - white with 50% alpha
          },
          "alertTint": "#FF000080", // sets both light and dark to the same color
          "backgroundCommon": {"light": "#FFFFFF", "dark": "#1E232E"},
          "backgroundNeutral": {
            "light": "#A59A8630" // keeps default `dark`
          },
          "backgroundInfo": {"light": "#9E95C0"},
          "backgroundSuccess": {"light": "#749C6F30"},
          "backgroundWarning": {"light": "#F1BE4F30"},
          "backgroundCritical": {"light": "#BB362A30"},
          "contentLink": {"light": "#DD8B35"},
          "contentStrong": {"light": "#4F4945"},
          "contentNeutral": {"light": "#7F877B"},
          "contentWeak": {"light": "#A59A86"},
          "contentInfo": {"light": "#1B1F4E"},
          "contentSuccess": {"light": "#749C6F"},
          "contentWarning": {"light": "#F1BE4F"},
          "contentCritical": {"light": "#BB362A"},
          "primaryButtonBackground": {"light": "#558387"},
          "primaryButtonBackgroundHighlighted": {"light": "#44696B"},
          "primaryButtonBackgroundDisabled": {"light": "#8AA499"},
          "primaryButtonContent": {"light": "#fff"},
          "primaryButtonContentHighlighted": {"light": "#fff"},
          "primaryButtonContentDisabled": {"light": "#fff"},
          "secondaryButtonBackground": {},
          "secondaryButtonBackgroundHighlighted": {"light": "#8AA499"},
          "secondaryButtonBackgroundDisabled": {},
          "secondaryButtonContent": {"light": "#558387"},
          "secondaryButtonContentHighlighted": {"light": "#fff"},
          "secondaryButtonContentDisabled": {"light": "#8AA499"},
          "cameraBackground": {"light": "#222"},
          "cameraContent": {"light": "#D2C5A5"},
          "fieldBackground": {"light": "#F9F1CB80"},
          "fieldBorder": {},
          "fieldPlaceholder": {"light": "#8F8376"},
          "fieldContent": {"light": "#32302F"},
          "fieldTint": {"light": "#558387"},
          "listSeparator": {"light": "#8F837680"},
          "listSelectedItemBackground": {"light": "#D2C5A580"},
          "bottomSheetHandle": {"light": "#8AA499"},
          "bottomSheetBackground": {"light": "#FFFFFF", "dark": "#4F4945"}
        }
      },
      "ios": {
        "metrics": {
          "commonStatusBarStyle": "default",
          "activityIndicatorStyle": "medium",
          "screenHorizontalMargin": 16,
          "buttonHeight": 48,
          "buttonCornerRadius": 8,
          "buttonBorderWidth": 1,
          "cameraStatusBarStyle": "default",
          "fieldHeight": 48,
          "fieldCornerRadius": 0,
          "viewportBorderWidth": 8,
          "bottomSheetCornerRadius": 16,
          "bottomSheetHandleSize": {"width": 36, "height": 4},
          "verificationStepCardStyle": "filled",
          "supportItemCardStyle": "filled",
          "documentTypeCardStyle": "filled",
          "selectedCountryCardStyle": "bordered",
          "cardCornerRadius": 16,
          "cardBorderWidth": 2,
          "listSectionTitleAlignment": "natural"
        }
      }
    });
  }*/
///Satya end
  ///
  /// Pankaj start

  void launchSDK(String email, String phone) async {
    final String accessToken = "$kycToken";

    Future<String> onTokenExpiration() async {
      await Future.delayed(const Duration(seconds: 2));
      return "$kycToken";
    }

    final SNSMobileSDKBuilder builder =
    SNSMobileSDK.init(accessToken, onTokenExpiration);

    setupOptionalHandlers(builder, email, phone);
    setupTheme(builder);

    snsMobileSDK = builder
        .withLocale(const Locale("en"))
        .withDebug(true)
        .build();

    final result = await snsMobileSDK!.launch();
    printMyLog("Completed with result: $result");
  }
  void setupTheme(SNSMobileSDKBuilder builder) {
    if (!useCustomTheme) return;

    builder.withTheme({
      "universal": {
        "colors": {
          "backgroundCommon": {
            "light": "#FFFFFF",
            "dark": "#1E232E"
          },
          "primaryButtonBackground": {
            "light": "#558387"
          },
          "primaryButtonContent": {
            "light": "#FFFFFF"
          }
        }
      }
    });
  }

  void setupOptionalHandlers(
      SNSMobileSDKBuilder builder, String email, String phone) {

    if (useApplicantConf) {
      builder.withApplicantConf({
        "email": email,
        "phone": phone,
      });
    }

    if (usePreferredDocumentDefinitions) {
      builder.withPreferredDocumentDefinitions({
        "IDENTITY": {"idDocType": "PASSPORT", "country": "USA"},
        "IDENTITY2": {"idDocType": "DRIVERS", "country": "FRA"},
      });
    }

    if (useDisableAnalytics) {
      builder.withAnalyticsEnabled(false);
    }

    if (useCustomStrings) {
      builder.withStrings({
        "sns_general_poweredBy": "Custom watermark",
      });
    }

    if (useDisableAutoCloseOnApprove) {
      builder.withAutoCloseOnApprove(0);
    }

    /// ✅ STATUS HANDLER (SUPPORTED)
    void onStatusChanged(
        SNSMobileSDKStatus newStatus, SNSMobileSDKStatus prevStatus) {
      printMyLog("onStatusChanged: $prevStatus -> $newStatus");

      if (useDismissTimer && prevStatus == SNSMobileSDKStatus.Ready) {
        Timer(const Duration(seconds: 10), () {
          snsMobileSDK?.dismiss();
        });
      }
    }

    /// ✅ EVENT HANDLER (SUPPORTED)
    void onEvent(SNSMobileSDKEvent event) {
      printMyLog("onEvent: $event");
    }

    /// ✅ ONLY SUPPORTED HANDLERS
    builder.withHandlers(
      onStatusChanged: onStatusChanged,
      onEvent: onEvent,
    );
  }


}
