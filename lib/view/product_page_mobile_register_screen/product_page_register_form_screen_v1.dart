import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:shaerylproject/controller/product_controller/product_controller_v1.dart';
import 'package:shaerylproject/routes/navigation_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controller/profile_controller/profile_controller.dart';
import '../../model/get_company_list_data_model/get_company_list_data_model.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_textField_class.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/theme_data/string_file.dart';

class ProductPageRegisterFormV1 extends StatelessWidget {
  const ProductPageRegisterFormV1({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProductControllerV1>(
      init: Get.find<ProductControllerV1>(),
      builder: (productController) {
        return GetBuilder<MyProfileController>(
          init: Get.find<MyProfileController>(),
          builder: (myProfileController) {
            // Initialize the form when the widget is first built
            // This will only run once per widget instance
            if (!productController.isFormInitialized.value) {
              // Get arguments directly like the original version
              final Map<String, dynamic>? arguments = Get.arguments;
              printMyLog("V1 Registration Form - Arguments received: $arguments");
              if (arguments != null) {
                productController.eventId = arguments['auctionId'] as String?;
                productController.determineButtonTextCallback = arguments['determineButtonTextCallback'] as Future<void> Function()?;
                printMyLog("V1 Registration Form - Event ID: ${productController.eventId}");
                printMyLog("V1 Registration Form - Callback set: ${productController.determineButtonTextCallback != null}");
              }
              
              // Call the callback immediately like the original version
              if (productController.determineButtonTextCallback != null) {
                productController.determineButtonTextCallback!();
              }
              
              productController.initializeRegistrationForm();
              myProfileController.profileApi();
              myProfileController.getCompanyListData();
              productController.isFormInitialized.value = true;
              
              // Double-check that eventId is set correctly
              printMyLog("V1 Registration Form - Final Event ID check: ${productController.eventId}");
            }

            return Scaffold(
              appBar: CommonAppBar1(
                scaffoldKey: GlobalKey<ScaffoldState>(),
                scrollController: ScrollController(),
              ),
              drawer: Drawer(
                width: double.infinity,
                backgroundColor: black131313,
                child: const DrawerOpen(),
              ),
              body: SingleChildScrollView(
                controller: ScrollController(),
                child: Column(
                  children: [
                    // Loading indicator - Only show when needed
                    Obx(() => myProfileController.isActive.value
                        ? Container(
                            padding: EdgeInsets.only(top: MediaQuery.of(context).size.height / 2.5),
                            alignment: Alignment.center,
                            child: const CircularProgressIndicator(
                              color: Color(0xff4285F4),
                              strokeWidth: 1.5,
                            ),
                          )
                        : const SizedBox.shrink()),
                    // Form content - Only rebuild when not loading
                    Obx(() => myProfileController.isActive.value
                        ? const SizedBox.shrink()
                        : Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                                                  child: Form(
                                    key: const ValueKey('registration_form'),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      verSpace(3.h), // Reduced from 15.h (80% reduction)
                                      // Header Section - Aligned to top left
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          getIvyPrestoCustomText(
                                            StringFile.registerNow,
                                            28.sp,
                                            black131313,
                                            weight: FontWeight.w600,
                                          ),
                                          verSpace(4.h), // Reduced from 6.h
                                          Container(
                                            width: 50.w,
                                            height: 2.h,
                                            decoration: BoxDecoration(
                                              color: const Color(0xff4285F4),
                                              borderRadius: BorderRadius.circular(2.r),
                                            ),
                                          ),
                                        ],
                                      ),
                                      verSpace(3.h), // Reduced from 15.h (80% reduction)
                                      
                                      // User Information Section - Reduced height by 30%
                                      Container(
                                        padding: EdgeInsets.all(10.w), // Reduced from 15.w
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade50,
                                          borderRadius: BorderRadius.circular(8.r),
                                          border: Border.all(color: Colors.grey.shade200),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            getCustomText(
                                              'Personal Information',
                                              16.sp,
                                              black131313,
                                              weight: FontWeight.w600,
                                            ),
                                            verSpace(8.h), // Reduced from 12.h
                                            CommonTextFieldClass(
                                              key: const ValueKey('username_field'),
                                              controller: productController.userNameController,
                                              hintText: StringFile.usernameHintText,
                                              borderColorCheck: true,
                                              obscureText: false,
                                              textColorCheck: true,
                                              readOnly: true,
                                            ),
                                            verSpace(6.h), // Reduced from 10.h
                                            CommonTextFieldClass(
                                              key: const ValueKey('email_field'),
                                              controller: productController.emailController,
                                              hintText: StringFile.emailAddressHintText,
                                              borderColorCheck: true,
                                              textColorCheck: true,
                                              obscureText: false,
                                              readOnly: true,
                                            ),
                                          ],
                                        ),
                                      ),
                                      verSpace(2.h), // Reduced from 12.h (80% reduction)
                                      
                                      // Type Selection Section - Reduced height by 40%
                                      Container(
                                        padding: EdgeInsets.all(10.w), // Reduced from 15.w
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8.r),
                                          border: Border.all(color: Colors.grey.shade200),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.shade100,
                                              blurRadius: 4,
                                              offset: const Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            getCustomText(
                                              StringFile.selectType,
                                              16.sp,
                                              black131313,
                                              weight: FontWeight.w600,
                                            ),
                                            verSpace(8.h), // Reduced from 12.h
                                            // Type Selection Radio Buttons with reduced size
                                            Row(
                                              children: List.generate(
                                                productController.selectTypeList.length,
                                                (index) => Expanded(
                                                  child: GestureDetector(
                                                    onTap: () => productController.onTypeChanged(index),
                                                    child: Container(
                                                      margin: EdgeInsets.only(right: index < productController.selectTypeList.length - 1 ? 8.w : 0),
                                                      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 8.w), // Reduced from 10.h, 12.w
                                                      decoration: BoxDecoration(
                                                        border: Border.all(
                                                          color: productController.selectedTypeListIndex[index].value 
                                                              ? const Color(0xff4285F4) 
                                                              : Colors.grey.shade300,
                                                          width: 1.5,
                                                        ),
                                                        borderRadius: BorderRadius.circular(8.r),
                                                        color: productController.selectedTypeListIndex[index].value 
                                                            ? const Color(0xff4285F4).withOpacity(0.1) 
                                                            : Colors.white,
                                                      ),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          Container(
                                                            width: 14.w, // Reduced from 16.w
                                                            height: 14.w, // Reduced from 16.w
                                                            decoration: BoxDecoration(
                                                              shape: BoxShape.circle,
                                                              border: Border.all(
                                                                color: productController.selectedTypeListIndex[index].value 
                                                                    ? const Color(0xff4285F4) 
                                                                    : Colors.grey.shade400,
                                                                width: 1.5,
                                                              ),
                                                            ),
                                                            child: productController.selectedTypeListIndex[index].value
                                                                ? Container(
                                                                    margin: EdgeInsets.all(2.w), // Reduced from 3.w
                                                                    decoration: const BoxDecoration(
                                                                      shape: BoxShape.circle,
                                                                      color: Color(0xff4285F4),
                                                                    ),
                                                                  )
                                                                : null,
                                                          ),
                                                          SizedBox(width: 6.w), // Reduced from 8.w
                                                          Expanded(
                                                            child: Text(
                                                              productController.selectTypeList[index],
                                                              style: TextStyle(
                                                                color: productController.selectedTypeListIndex[index].value 
                                                                    ? const Color(0xff4285F4) 
                                                                    : black131313,
                                                                fontWeight: FontWeight.w500,
                                                                fontSize: 13.sp, // Reduced from 14.sp
                                                              ),
                                                              textAlign: TextAlign.center,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      verSpace(2.h), // Reduced from 12.h (80% reduction)
                                      
                                      // Company Selection Section (conditional) - Reduced height by 20%
                                      Builder(
                                        builder: (context) {
                                          return productController.showSecondTextField.value
                                          ? Container(
                                              padding: EdgeInsets.all(10.w), // Reduced from 15.w
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(8.r),
                                                border: Border.all(color: Colors.grey.shade200),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.grey.shade100,
                                                    blurRadius: 4,
                                                    offset: const Offset(0, 1),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      getCustomText(
                                                        StringFile.company,
                                                        16.sp,
                                                        black131313,
                                                        weight: FontWeight.w600,
                                                      ),
                                                      const Spacer(),
                                                      // Add Company Button
                                                      InkWell(
                                                        onTap: () {
                                                          Get.toNamed(Pages.routeMyProfile);
                                                        },
                                                        child: Container(
                                                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h), // Reduced from 10.w, 5.h
                                                          decoration: BoxDecoration(
                                                            color: const Color(0xff4285F4),
                                                            borderRadius: BorderRadius.circular(14.r), // Reduced from 16.r
                                                          ),
                                                          child: Row(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              Icon(
                                                                Icons.add,
                                                                size: 12.sp, // Reduced from 14.sp
                                                                color: Colors.white,
                                                              ),
                                                              SizedBox(width: 3.w), // Reduced from 4.w
                                                              Text(
                                                                StringFile.addCompany,
                                                                style: TextStyle(
                                                                  color: Colors.white,
                                                                  fontSize: 10.sp, // Reduced from 11.sp
                                                                  fontWeight: FontWeight.w500,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  verSpace(6.h), // Reduced from 10.h
                                                  Container(
                                                    width: double.infinity,
                                                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h), // Reduced from 12.w, 8.h
                                                    decoration: BoxDecoration(
                                                      border: Border.all(color: Colors.grey.shade300),
                                                      borderRadius: BorderRadius.circular(6.r),
                                                      color: Colors.grey.shade50,
                                                    ),
                                                    child: DropdownButtonHideUnderline(
                                                      child: DropdownButton<String>(
                                                        value: productController.selectedValue.value.isEmpty ? null : productController.selectedValue.value,
                                                        hint: Text(
                                                          'Select Company',
                                                          style: TextStyle(
                                                            color: Colors.grey.shade600,
                                                            fontSize: 12.sp, // Reduced from 13.sp
                                                          ),
                                                        ),
                                                        isExpanded: true,
                                                        items: (myProfileController.getCompanyListDataModel.value.data?.companies ?? []).map((company) {
                                                          return DropdownMenuItem<String>(
                                                            value: company.id.toString(),
                                                            child: Text(
                                                              company.name ?? '',
                                                              style: TextStyle(
                                                                color: black131313,
                                                                fontSize: 12.sp, // Reduced from 13.sp
                                                              ),
                                                            ),
                                                          );
                                                        }).toList(),
                                                        onChanged: (String? newValue) {
                                                          if (newValue != null) {
                                                            productController.selectedValue.value = newValue;
                                                            productController.selectedCompanyId.value = newValue;
                                                          }
                                                        },
                                                        dropdownColor: Colors.white,
                                                        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600, size: 16.sp), // Reduced from 18.sp
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : const SizedBox.shrink();
                                        },
                                      ),
                                      
                                      verSpace(2.h), // Reduced from 12.h (80% reduction)
                                      
                                      // Bid Amount and Billing Address Section
                                      Container(
                                        padding: EdgeInsets.all(10.w), // Reduced from 15.w
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8.r),
                                          border: Border.all(color: Colors.grey.shade200),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.shade100,
                                              blurRadius: 4,
                                              offset: const Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            getCustomText(
                                              'Total Anticipated Bid Amount',
                                              16.sp,
                                              black131313,
                                              weight: FontWeight.w600,
                                            ),
                                            verSpace(6.h), // Reduced from 10.h
                                            CommonTextFieldClass(
                                              key: const ValueKey('bid_amount_field'),
                                              validator: (value) {
                                                if (value == null || value.trim().isEmpty) {
                                                  return 'Bid amount is required';
                                                }
                                                if (double.tryParse(value.trim()) == null) {
                                                  return 'Please enter a valid number';
                                                }
                                                return null;
                                              },
                                              controller: productController.anticipatedBidAmountController,
                                              hintText: 'Enter bid amount',
                                              borderColorCheck: true,
                                              textColorCheck: true,
                                              obscureText: false,
                                              keyboardType: TextInputType.number,
                                              errorTextColorCheck: true,
                                              onTap: () {},
                                            ),
                                            verSpace(10.h), // Reduced from 15.h
                                            getCustomText(
                                              'Enter your billing address',
                                              16.sp,
                                              black131313,
                                              weight: FontWeight.w600,
                                            ),
                                            verSpace(6.h), // Reduced from 10.h
                                            CommonTextFieldClass(
                                              key: const ValueKey('billing_address_field'),
                                              controller: productController.billingAddressController,
                                              hintText: 'Enter billing address',
                                              borderColorCheck: true,
                                              textColorCheck: true,
                                              obscureText: false,
                                              onTap: () {},
                                            ),
                                            verSpace(6.h), // Reduced from 10.h
                                            // Same as shipping address checkbox - Optimized to reduce rebuilds
                                            Builder(
                                              builder: (context) {
                                                return Row(
                                                  children: [
                                                    Checkbox(
                                                      value: productController.sameAsShippingAddress.value,
                                                      onChanged: (bool? value) {
                                                        productController.sameAsShippingAddress.value = value ?? false;
                                                        if (value == true) {
                                                          // Fetch shipping address from user data and populate billing address
                                                          productController.populateBillingAddressFromShipping();
                                                          // Show success message
                                                          Get.snackbar(
                                                            "Success",
                                                            "Billing address populated from shipping address",
                                                            snackPosition: SnackPosition.TOP,
                                                            backgroundColor: Colors.green.shade100,
                                                            colorText: Colors.green.shade800,
                                                            duration: const Duration(seconds: 2),
                                                          );
                                                        } else {
                                                          // Clear billing address when unchecked
                                                          productController.billingAddressController.clear();
                                                        }
                                                      },
                                                      activeColor: const Color(0xff4285F4),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(3.r),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            'Same as shipping address',
                                                            style: TextStyle(
                                                              fontSize: 12.sp, // Reduced from 13.sp
                                                              color: black131313,
                                                              fontWeight: FontWeight.w500,
                                                            ),
                                                          ),
                                                          SizedBox(height: 2.h),
                                                          // Optimized to reduce unnecessary rebuilds
                                                          Builder(
                                                            builder: (context) {
                                                              final currentAddress = productController.getCurrentUserAddress();
                                                              if (currentAddress != null && currentAddress.isNotEmpty) {
                                                                return Text(
                                                                  'Current: ${currentAddress.length > 50 ? '${currentAddress.substring(0, 50)}...' : currentAddress}',
                                                                  style: TextStyle(
                                                                    fontSize: 10.sp, // Reduced from 11.sp
                                                                    color: Colors.grey.shade600,
                                                                    fontStyle: FontStyle.italic,
                                                              ),
                                                            );
                                                          }
                                                          return const SizedBox.shrink();
                                                        },
                                                      ),
                                                    ],
                                                    ),
                                                   ),
                                                  ]
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      verSpace(2.h), // Reduced from 12.h (80% reduction)
                                      
                                      // KYC Status Section - Reduced height by 30%
                                      Container(
                                        padding: EdgeInsets.all(10.w), // Reduced from 15.w
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8.r),
                                          border: Border.all(color: Colors.grey.shade200),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.shade100,
                                              blurRadius: 4,
                                              offset: const Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                        child: Builder(
                                          builder: (context) {
                                            final kycStatus = myProfileController.profileModel.value.data?.kycStatus;
                                            final isKycCompleted = kycStatus == "Completed";
                                            
                                            return Row(
                                              children: [
                                                Container(
                                                  padding: EdgeInsets.all(6.w), // Reduced from 8.w
                                                  decoration: BoxDecoration(
                                                    color: isKycCompleted
                                                        ? Colors.green.shade100 
                                                        : Colors.orange.shade100,
                                                    borderRadius: BorderRadius.circular(6.r),
                                                  ),
                                                  child: Icon(
                                                    isKycCompleted
                                                        ? Icons.check_circle 
                                                        : Icons.info,
                                                    color: isKycCompleted
                                                        ? Colors.green 
                                                        : Colors.orange,
                                                    size: 18.sp, // Reduced from 20.sp
                                                  ),
                                                ),
                                                SizedBox(width: 10.w), // Reduced from 12.w
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        StringFile.kycStatus,
                                                        style: TextStyle(
                                                          fontWeight: FontWeight.w600,
                                                          fontSize: 13.sp, // Reduced from 14.sp
                                                          color: black131313,
                                                        ),
                                                      ),
                                                      SizedBox(height: 2.h),
                                                      if (isKycCompleted)
                                                        Text(
                                                          StringFile.verified,
                                                          style: TextStyle(
                                                            fontSize: 11.sp, // Reduced from 12.sp
                                                            color: Colors.green,
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        )
                                                      else
                                                        InkWell(
                                                          onTap: () {
                                                            Get.toNamed(Pages.routeMyProfile);
                                                          },
                                                          child: Text(
                                                            StringFile.verifyNow,
                                                            style: TextStyle(
                                                              fontSize: 11.sp, // Reduced from 12.sp
                                                              color: const Color(0xff4285F4),
                                                              fontWeight: FontWeight.w500,
                                                              decoration: TextDecoration.underline,
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                      verSpace(2.h), // Reduced from 12.h (80% reduction)
                                      
                                      // Terms and Conditions Section
                                      Container(
                                        padding: EdgeInsets.all(10.w), // Reduced from 15.w
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8.r),
                                          border: Border.all(color: Colors.grey.shade200),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.shade100,
                                              blurRadius: 4,
                                              offset: const Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Builder(
                                              builder: (context) {
                                                return Row(
                                                  children: [
                                                    Checkbox(
                                                      value: productController.selectedBox.value,
                                                      onChanged: (bool? value) {
                                                        productController.selectedBox.value = value ?? false;
                                                        productController.showErrorMessage.value = false;
                                                      },
                                                      activeColor: const Color(0xff4285F4),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(3.r),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: RichText(
                                                        text: TextSpan(
                                                          style: TextStyle(
                                                            color: black131313,
                                                            fontSize: 12.sp, // Reduced from 13.sp
                                                            height: 1.4,
                                                          ),
                                                          children: [
                                                            TextSpan(
                                                              text: StringFile.byClicking,
                                                              style: TextStyle(
                                                                fontSize: 12.sp, // Reduced from 13.sp
                                                                color: darkGray,
                                                                fontWeight: FontWeight.w400,
                                                              ),
                                                            ),
                                                            LinkTextSpan(
                                                              url: 'https://example.com/terms',
                                                              text: StringFile.byClicking1,
                                                              style: TextStyle(
                                                                fontSize: 12.sp, // Reduced from 13.sp
                                                                color: const Color(0xff4285F4),
                                                                decoration: TextDecoration.underline,
                                                                fontWeight: FontWeight.w500,
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              text: StringFile.byClicking2,
                                                              style: TextStyle(
                                                                fontSize: 12.sp, // Reduced from 13.sp
                                                                color: darkGray,
                                                                fontWeight: FontWeight.w400,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                            Obx(() => productController.showErrorMessage.value
                                                ? Padding(
                                                    padding: EdgeInsets.only(top: 4.h), // Reduced from 6.h
                                                    child: Text(
                                                      'Please accept the terms and conditions',
                                                      style: TextStyle(
                                                        color: Colors.red,
                                                        fontSize: 10.sp, // Reduced from 11.sp
                                                      ),
                                                    ),
                                                  )
                                                : const SizedBox.shrink()),
                                          ],
                                        ),
                                      ),
                                      verSpace(3.h), // Reduced from 15.h (80% reduction)
                                      
                                      // Action Buttons with updated styling
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () => _handleCancel(context, productController),
                                              style: OutlinedButton.styleFrom(
                                                backgroundColor: Colors.white, // White background
                                                side: BorderSide(color: Colors.grey.shade400), // Grey border
                                                padding: EdgeInsets.symmetric(vertical: 12.h), // Reduced from 15.h
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(8.r), // Reduced from 10.r
                                                ),
                                              ),
                                              child: Text(
                                                'Cancel',
                                                style: TextStyle(
                                                  color: Colors.grey.shade700, // Grey text
                                                  fontSize: 14.sp, // Reduced from 16.sp
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 12.w), // Reduced from 16.w
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () => _handleSubmit(context, productController, myProfileController),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.black, // Black background
                                                foregroundColor: Colors.white, // White text
                                                padding: EdgeInsets.symmetric(vertical: 12.h), // Reduced from 15.h
                                                elevation: 0, // Reduced from 2
                                                shadowColor: Colors.transparent, // No shadow
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(8.r), // Reduced from 10.r
                                                ),
                                              ),
                                              child: Text(
                                                'Submit',
                                                style: TextStyle(
                                                  color: Colors.white, // White text
                                                  fontSize: 14.sp, // Reduced from 16.sp
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      verSpace(40.h),
                                      Center(
                                        child: RichText(
                                          text: LinkTextSpan(
                                            url: 'https://asn-uat-design.shaeryldatatech.in/files/fg-how-to-register.pdf',
                                            text: StringFile.howToRegister,
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              color: darkGray,
                                              decoration: TextDecoration.underline,
                                              decorationThickness: 1.5,
                                              decorationColor: darkGray,
                                            ),
                                          ),
                                        ),
                                      ),
                                       verSpace(15.h), // Reduced from 20.h
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ==================== BUTTON FUNCTIONALITY ====================
  
  /// Handle cancel button tap with proper cleanup
  void _handleCancel(BuildContext context, ProductControllerV1 productController) {
    try {
      // Clear all form data
      productController.clearRegistrationForm();
      
      // Show confirmation dialog
      Get.dialog(
        AlertDialog(
          title: Text(
            'Cancel Registration',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: black131313,
            ),
          ),
          content: Text(
            'Are you sure you want to cancel? All entered data will be lost.',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade700,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text(
                'No, Continue',
                style: TextStyle(
                  color: const Color(0xff4285F4),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back(); // Close dialog
                Get.back(); // Navigate back
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
              child: Text(
                'Yes, Cancel',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        barrierDismissible: false,
      );
    } catch (e) {
      printMyLog('Error in cancel operation: $e');
      Get.back(); // Navigate back on error
    }
  }

  /// Handle submit button tap with comprehensive validation
  void _handleSubmit(BuildContext context, ProductControllerV1 productController, MyProfileController myProfileController) {
    try {
      printMyLog("=== REGISTRATION SUBMIT START ===");
      
      // Check if KYC is verified
      printMyLog("Checking KYC status...");
      final kycStatus = myProfileController.profileModel.value.data?.kycStatus;
      printMyLog("KYC Status: $kycStatus");
      
      if (kycStatus == "Pending") {
        printMyLog("KYC is pending - showing error toast");
        showCustomToast(
          title: 'KYC Pending',
          description: 'KYC is still pending or under review. You cannot submit the form at this time.',
          type: ToastificationType.error,
          progressColor: redColor,
          borderColor: redColor,
          icon: Icons.error,
        );
        return;
      }

      if (kycStatus != "Completed") {
        printMyLog("KYC is not completed - showing error toast");
        showCustomToast(
          title: 'KYC Verification Required',
          description: 'KYC verification is required to register for auction. Please complete your KYC first.',
          type: ToastificationType.error,
          progressColor: redColor,
          borderColor: redColor,
          icon: Icons.error,
        );
        return;
      }

      printMyLog("KYC validation passed");

      // Validate form fields
      printMyLog("Validating form fields...");
      if (!_validateFormFields(productController)) {
        printMyLog("Form validation failed");
        return;
      }
      printMyLog("Form validation passed");

      // Check terms acceptance
      printMyLog("Checking terms acceptance...");
      final termsAccepted = productController.selectedBox.value;
      printMyLog("Terms accepted: $termsAccepted");
      
      if (!termsAccepted) {
        printMyLog("Terms not accepted - showing error toast");
        productController.showErrorMessage.value = true;
        showCustomToast(
          title: 'Terms & Conditions',
          description: 'Please accept the terms and conditions to proceed.',
          type: ToastificationType.error,
          progressColor: redColor,
          borderColor: redColor,
          icon: Icons.error,
        );
        return;
      }

      printMyLog("Terms validation passed");

      // Hide error message if terms are accepted
      productController.showErrorMessage.value = false;

      // Proceed with registration
      printMyLog("All validations passed - calling _submitRegistration");
      _submitRegistration(context, productController);
      
    } catch (e) {
      printMyLog('Error in submit operation: $e');
      printMyLog('Stack trace: ${StackTrace.current}');
      showCustomToast(
        title: 'Error',
        description: 'An unexpected error occurred. Please try again.',
        type: ToastificationType.error,
        progressColor: redColor,
        borderColor: redColor,
        icon: Icons.error,
      );
    }
  }

  /// Validate all form fields comprehensively
  bool _validateFormFields(ProductControllerV1 productController) {
    printMyLog("=== FORM VALIDATION START ===");
    
    // Validate bid amount
    printMyLog("Validating bid amount...");
    final bidAmount = productController.anticipatedBidAmountController.text.trim();
    printMyLog("Bid amount: '$bidAmount'");
    
    if (bidAmount.isEmpty) {
      printMyLog("Bid amount is empty - validation failed");
      showCustomToast(
        title: 'Bid Amount Required',
        description: 'Please enter the anticipated bid amount.',
        type: ToastificationType.error,
        progressColor: redColor,
        borderColor: redColor,
        icon: Icons.error,
      );
      return false;
    }

    // Validate bid amount is a valid number
    printMyLog("Validating bid amount is a valid number...");
    final bidAmountNumber = double.tryParse(bidAmount);
    printMyLog("Parsed bid amount: $bidAmountNumber");
    
    if (bidAmountNumber == null) {
      printMyLog("Bid amount is not a valid number - validation failed");
      showCustomToast(
        title: 'Invalid Bid Amount',
        description: 'Please enter a valid number for the bid amount.',
        type: ToastificationType.error,
        progressColor: redColor,
        borderColor: redColor,
        icon: Icons.error,
      );
      return false;
    }

    // Validate billing address
    printMyLog("Validating billing address...");
    final billingAddress = productController.billingAddressController.text.trim();
    printMyLog("Billing address: '$billingAddress'");
    
    if (billingAddress.isEmpty) {
      printMyLog("Billing address is empty - validation failed");
      showCustomToast(
        title: 'Billing Address Required',
        description: 'Please enter your billing address.',
        type: ToastificationType.error,
        progressColor: redColor,
        borderColor: redColor,
        icon: Icons.error,
      );
      return false;
    }

    // Validate company selection if Company type is selected
    printMyLog("Validating company selection...");
    final showSecondTextField = productController.showSecondTextField.value;
    final selectedValue = productController.selectedValue.value;
    printMyLog("Show second text field: $showSecondTextField");
    printMyLog("Selected value: '$selectedValue'");
    
    if (showSecondTextField && selectedValue.isEmpty) {
      printMyLog("Company selection required but not selected - validation failed");
      showCustomToast(
        title: 'Company Selection Required',
        description: StringFile.pleaseSelectACompany,
        type: ToastificationType.error,
        progressColor: redColor,
        borderColor: redColor,
        icon: Icons.error,
      );
      return false;
    }

    printMyLog("=== FORM VALIDATION PASSED ===");
    return true;
  }

  /// Submit registration with proper loading and error handling
  void _submitRegistration(BuildContext context, ProductControllerV1 productController) async {
    printMyLog("=== _submitRegistration METHOD CALLED ===");
    
    try {
      printMyLog("Starting registration submission...");
      
      // Show loading dialog
      printMyLog("Showing loading dialog...");
      Get.dialog(
        WillPopScope(
          onWillPop: () async => false, // Prevent back button during loading
          child: Center(
            child: Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(
                    color: Color(0xff4285F4),
                    strokeWidth: 3,
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'Submitting Registration...',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: black131313,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Please wait while we process your request.',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Prepare registration data
      final String bidAmount = productController.anticipatedBidAmountController.text.trim();
      final String type = productController.getSelectedText();
      final String? companyId = productController.selectedCompanyId.value.isEmpty 
          ? null 
          : productController.selectedCompanyId.value;

      printMyLog("Submitting registration with:");
      printMyLog("  Bid amount: $bidAmount");
      printMyLog("  Type: $type");
      printMyLog("  Company ID: $companyId");
      printMyLog("  Event ID: ${productController.eventId}");

      // Call registration API with timeout protection
      printMyLog("Calling registration API...");
      final dynamic result = await Future.any([
        productController.registrationApiCall(
          bidAmount,
          type,
          productController.eventId,
          companyId,
          context,
        ),
        Future.delayed(const Duration(seconds: 30)).then((_) {
          printMyLog("Registration API timeout after 30 seconds");
          throw TimeoutException('Registration request timed out after 30 seconds');
        }),
      ]);

      printMyLog("Registration API call completed");
      printMyLog("Registration result Siyaram: $result");
      printMyLog("Result type: ${result.runtimeType}");

      // Close loading dialog
      Get.back();

      // Check if registration was successful
      if (result == true) {
        // Show success message
        showCustomToast(
          title: 'Registration Successful',
          description: 'Your auction registration has been submitted successfully!',
          type: ToastificationType.success,
          progressColor: Colors.green,
          borderColor: Colors.green,
          icon: Icons.check_circle,
        );

        // Clear form
        productController.clearRegistrationForm();
        
        // Update button text to show "Pending Admin Approval"
        productController.setStatusToPending();
        
        // Execute callback to update button text if available
        if (productController.determineButtonTextCallback != null) {
          await productController.determineButtonTextCallback!();
        }
        
        // Navigate back to V1 product screen after a short delay
        Future.delayed(const Duration(seconds: 2), () {
          Get.back();
        });
      } else if (result == 'ALREADY_REGISTERED') {
        // User is already registered - show info message
        showCustomToast(
          title: 'Already Registered',
          description: 'You are already registered for this auction.',
          type: ToastificationType.info,
          progressColor: Colors.grey.shade400,
          borderColor: Colors.grey.shade400,
          icon: Icons.info,
        );
        
        // Navigate back to V1 product screen after a short delay
        Future.delayed(const Duration(seconds: 2), () {
          Get.back();
        });
      } else {
        // Show error message if registration failed
        printMyLog("Registration failed - result value: '$result'");
        printMyLog("Result type: ${result.runtimeType}");
        showCustomToast(
          title: 'Registration Failed',
          description: 'Failed to submit registration. Please try again.',
          type: ToastificationType.error,
          progressColor: redColor,
          borderColor: redColor,
          icon: Icons.error,
        );
      }

    } on TimeoutException catch (e) {
      // Handle timeout specifically
      printMyLog("Registration timeout exception: $e");
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      
      printMyLog('Registration timeout: $e');
      showCustomToast(
        title: 'Registration Timeout',
        description: 'The registration request timed out. Please try again.',
        type: ToastificationType.error,
        progressColor: redColor,
        borderColor: redColor,
        icon: Icons.error,
      );
    } catch (e, stackTrace) {
      // Handle any other errors
      printMyLog("Registration general exception: $e");
      printMyLog("Stack trace: $stackTrace");
      
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      
      showCustomToast(
        title: 'Registration Failed',
        description: 'An unexpected error occurred during registration. Please try again.',
        type: ToastificationType.error,
        progressColor: redColor,
        borderColor: redColor,
        icon: Icons.error,
      );
    }
  }
}

class LinkTextSpan extends TextSpan {
  LinkTextSpan({required TextStyle style, required String url, required String text})
      : super(
            style: style,
            text: text,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                launch(url);
              });
}
