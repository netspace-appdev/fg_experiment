import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../../api_service/api_call.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/theme_data/color_util.dart';
import '../../controller/product_controller/product_controller_v1.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen_v1.dart';

/// Enterprise-level Login Controller V1
/// Handles user authentication with clean, focused functionality
class LoginControllerV1 extends GetxController {
  // Observable variables
  final RxBool _isLoading = false.obs;
  final RxBool _passwordVisible = false.obs;
  
  // ==================== DEPENDENCIES ====================
  
  // ==================== OBSERVABLE VARIABLES ====================
  
  // ==================== CONTROLLERS ====================
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  
  // Add back the previous route tracking
  String? _previousRoute;

  // ==================== GETTERS ====================
  bool get isLoading => _isLoading.value;
  bool get passwordVisible => _passwordVisible.value;
  
  // Add back the previous route getter
  String? get previousRoute => _previousRoute;

  // ==================== PUBLIC METHODS ====================
  
  /// Toggle password visibility
  void togglePasswordVisibility() {
    _passwordVisible.value = !_passwordVisible.value;
  }
  
  /// Validate email format
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    
    return null;
  }
  
  /// Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    
    return null;
  }
  
  /// Perform user login
  Future<void> login(BuildContext context) async {
    debugPrint('P----->: Login s. Step 0');
    if (!_validateForm()) {
      debugPrint('P----->: Login s. Step 1');
      return;
    }
    
    try {
      _isLoading.value = true;
      debugPrint('P----->: Login s. Step 2');
      final response = await _performLoginRequest();
      debugPrint('P----->: Login s. Step 3');
      if (response.statusCode == 200) {
        try {
          debugPrint('P----->: Login s. Step 4');
          await _handleSuccessfulLogin(response);
          debugPrint('P----->: Login s. try');
          _navigateAfterLogin();
        } catch (postLoginError) {
          debugPrint('P----->: Login s. catch');
          debugPrint('Error after successful login: $postLoginError');
          // Even if post-login processing fails, show success message
          Get.snackbar(
            'Success',
            'Login successful, but there was an issue with the setup.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
          // Try to navigate anyway
          _navigateAfterLogin();
        }
      } else {
        _handleLoginError(response);
      }
    } catch (e) {
      _handleLoginException(e);
    } finally {
      _isLoading.value = false;
    }
  }
  
  // ==================== PRIVATE METHODS ====================
  
  /// Validate form inputs
  bool _validateForm() {
    final emailError = validateEmail(emailController.text);
    final passwordError = validatePassword(passwordController.text);
    
    if (emailError != null || passwordError != null) {
      Get.snackbar(
        'Validation Error',
        'Please fix the errors in the form',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }
    
    return true;
  }
  
  /// Perform HTTP login request
  Future<http.Response> _performLoginRequest() async {
    final uri = Uri.parse('$baseUri/user/signin');
    
    return await http.post(
      uri,
      headers: {'Accept': 'application/json'},
      body: {
        'email': emailController.text.trim(),
        'password': passwordController.text,
      },
    );
  }
  
  /// Handle successful login response
  Future<void> _handleSuccessfulLogin(http.Response response) async {
    try {
      debugPrint('Processing successful login response...');
      
      final data = json.decode(response.body);
      debugPrint('Response data: $data');
      
      final userData = data['data'];
      debugPrint('User data: $userData');
      
      // Store authentication data
      debugPrint('Storing authentication data...');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', userData['accessToken'].toString());
      await prefs.setString('tokenIssueTime', DateTime.now().toIso8601String());
      await prefs.setString('UserID', userData['id'].toString());
      await prefs.setString('userName', userData['userName'].toString());
      await prefs.setString('email', userData['email'].toString());
      await prefs.setString('firstName', userData['firstName'].toString());
      await prefs.setString('phone', userData['phone'].toString());
      debugPrint('Authentication data stored successfully');
      
      // Update global authentication state immediately after login
      // This ensures button text updates in real-time
      _updateGlobalAuthenticationState();
      debugPrint('Global authentication state updated');
      
      // Show success message
      Get.snackbar(
        'Success',
        data['message'] ?? 'Login successful',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      debugPrint('Success snackbar shown');
    } catch (e) {
      debugPrint('Error in _handleSuccessfulLogin: $e');
      rethrow; // Re-throw to be caught by the calling method
    }
  }
  
  /// Update global authentication state
  void _updateGlobalAuthenticationState() {
    // Update the global authentication state in the product controller
    try {
      if (Get.isRegistered<ProductControllerV1>()) {
        final productController = Get.find<ProductControllerV1>();
        // Update the global authentication state
        productController.updateGlobalAuthenticationState(true);
      }
    } catch (e) {
      // Product controller might not be registered yet, which is fine
      // The state will be updated when the product screen is accessed
      debugPrint('ProductControllerV1 not found during login: $e');
    }
  }

  /// Navigate after successful login
  void _navigateAfterLogin() async {
    debugPrint('_navigateAfterLogin:----->');
    try {
      // Ensure authentication state is properly set in ProductControllerV1
      if (Get.isRegistered<ProductControllerV1>()) {
        debugPrint('P---->1');
        final productController = Get.find<ProductControllerV1>();
        // Force refresh authentication state
        await productController.checkAuthenticationStatus();
        debugPrint('Authentication state refreshed before navigation');
      }
      
      if (_previousRoute != null && _previousRoute!.isNotEmpty) {
        debugPrint('P---->2');
        debugPrint('Navigating to previous route: $_previousRoute');
        Get.offAllNamed(_previousRoute!);

      } else {
        debugPrint('P---->3');
        debugPrint('No previous route, navigating to product v1 screen');

       // Get.offAll(() => const ProductPageMobileRegisterScreenV1());
        /*final productController = Get.find<ProductControllerV1>();

        Get.offAll(() =>  ProductPageMobileRegisterScreenV1(

          id: productController.auId.toString(),
          assetId:  productController.auAssetId.toString(),
          endTime: productController.auEndTime.toString(),
          auctionId:  productController.auEndTime.toString(),
          currentLotNumber:  productController.auCurrentLotNumber.toString(),
          status:  productController.auStatus.toString(),
        ));*/
        var id=Get.arguments["id"];
        var assetId=Get.arguments["assetId"];
        debugPrint('P---->4');
        print("id----->${id.toString()}");
        print("assetId----->${assetId.toString()}");
        Get.to(() =>  ProductPageMobileRegisterScreenV1(), arguments: Get.arguments);

      }
    } catch (e) {
      debugPrint('Error during navigation: $e');
      // Fallback navigation

      // Get.offAll(() =>  ProductPageMobileRegisterScreenV1());
      Get.offAll(() =>  ProductPageMobileRegisterScreenV1(), arguments: Get.arguments);
    }
  }
  
  /// Handle login error response
  void _handleLoginError(http.Response response) {
    try {
      final data = json.decode(response.body);
      final errorMessage = data['error']?['message'] ?? 'Login failed';
      
      Get.snackbar(
        'Error',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Login failed. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
  
  /// Handle login exception
  void _handleLoginException(dynamic error) {
    Get.snackbar(
      'Error',
      'An error occurred during login. Please try again.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  // Add back the setPreviousRoute method
  void setPreviousRoute(String route) {
    _previousRoute = route;
  }
  
  // ==================== LIFECYCLE ====================
  
  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
