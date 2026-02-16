import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../../model/get_lot_numbers_detail_model/get_lot_numbers_detail_model.dart';
import '../../services/product_service.dart';
import '../../services/auction_socket_service_v1.dart';
import '../../api_service/api_call.dart';
import '../../routes/navigation_routes.dart';
import '../../controller/login_controller/login_controller_v1.dart';
import '../../utils/theme_data/string_file.dart';
import '../../utils/constants/constants.dart';
import '../../controller/profile_controller/profile_controller.dart';
import '../../model/profile_model/profile_model.dart';
import '../../controller/home_controller/home_controller.dart';
import '../../controller/auction_controller/auction_controller_v1.dart';


/// Enterprise-level Product Controller V1
/// Handles product data management, business logic, and UI state
/// Uses True Singleton Pattern with Asset-Specific Data Isolation
class ProductControllerV1 extends GetxController {
  ///p code
  RxString auId = "".obs;
  RxString auAssetId = "".obs;
  RxString auEndTime = "".obs;
  RxString auAuctionId = "".obs;
  RxString auCurrentLotNumber = "".obs;
  RxString auStatus = "".obs;
  // ==================== TRUE SINGLETON PATTERN ====================
  static final ProductControllerV1 _instance = ProductControllerV1._internal();
  factory ProductControllerV1() => _instance;
  ProductControllerV1._internal();
  
  // ==================== ASSET-SPECIFIC DATA STORAGE ====================
  String _currentAssetKey = '';
  final Map<String, Map<String, dynamic>> _assetData = {};
  

  

  
  // ==================== MISSING PROPERTIES ====================
  String _auctionIdFromApi = '';
  final RxBool _hasRealTimeData = false.obs;
  final RxString _realTimeStatus = ''.obs;
  
  // ==================== STATUS VALUE ====================
  final RxString _statusValue = ''.obs;
  
  /// Switch to different asset and load its data
  void switchToAsset(String assetKey) {
    // Prevent switching to the same asset to avoid unnecessary operations
    if (_currentAssetKey == assetKey) {
      debugPrint('Already on asset $assetKey - skipping switch');
      return;
    }
    
    // Prevent switching to empty asset key
    if (assetKey.isEmpty) {
      debugPrint('Cannot switch to empty asset key');
      return;
    }
    

    
    debugPrint('Switching from asset $_currentAssetKey to $assetKey');
    
    // Save current asset data before switching
    if (_currentAssetKey.isNotEmpty) {
      _saveCurrentAssetData();
    }
    
    // Switch to new asset
    _currentAssetKey = assetKey;
    
    // Load new asset data or create fresh
    if (_assetData.containsKey(assetKey)) {
      _loadAssetData(assetKey);
      debugPrint('Loaded existing data for asset: $assetKey');
    } else {
      _clearAllData();
      debugPrint('Created fresh data for new asset: $assetKey');
    }
    
    // Clear registration status for new asset to prevent "already registered" issues
    clearRegistrationStatusForNewAsset();
    
    update(); // Refresh UI
  }
  
  /// Save current asset data before switching
  void _saveCurrentAssetData() {
    if (_currentAssetKey.isNotEmpty) {
      _assetData[_currentAssetKey] = {
        'lotDetails': _lotDetails.value,
        'lotNumbers': List<String>.from(_lotNumbers),
        'currentLotNumber': _currentLotNumber.value,
        'selectedImageUrl': _selectedImageUrl.value,
        'selectedImageIndex': _selectedImageIndex.value,
        'isTaxesInfoVisible': _isTaxesInfoVisible.value,
        'isPriceInfoVisible': _isPriceInfoVisible.value,
        'isMyBidsVisible': _isMyBidsVisible.value,
        'isStep2Active': _isStep2Active.value,
        'selectedBidAmount': _selectedBidAmount.value,
        'userRegistrationStatus': _userRegistrationStatus.value,
        'isUserRegistered': _isUserRegistered.value,
        'userBidLimit': _userBidLimit.value,
        'statusValue': _statusValue.value,
        'auctionStatus': _auctionStatus.value,
        'isAuctionActive': _isAuctionActive.value,
        'isAuctionEnded': _isAuctionEnded.value,
        'hasEndTime': _hasEndTime.value,
        'timeRemaining': _timeRemaining.value,
        'days': _days.value,
        'hours': _hours.value,
        'minutes': _minutes.value,
        'seconds': _seconds.value,
        'hasInitialized': _hasInitialized.value,
        'isInitializing': _isInitializing.value,
        'isRefreshing': _isRefreshing.value,
        'auctionIdFromApi': _auctionIdFromApi,
        'auctionId': _getAuctionId(),
        'webSocketError': _webSocketError.value,
        'isWebSocketConnected': _isWebSocketConnected.value,
        'hasRealTimeData': _hasRealTimeData.value,
        'realTimeStatus': _realTimeStatus.value,
      };
      debugPrint('Saved data for asset: $_currentAssetKey');
    }
  }
  
  /// Load specific asset data
  void _loadAssetData(String assetKey) {
    final data = _assetData[assetKey];
    if (data != null) {
      _lotDetails.value = data['lotDetails'];
      _lotNumbers.clear();
      _lotNumbers.addAll(data['lotNumbers'] ?? []);
      _currentLotNumber.value = data['currentLotNumber'] ?? '';
      _selectedImageUrl.value = data['selectedImageUrl'] ?? '';
      _selectedImageIndex.value = data['selectedImageIndex'] ?? 0;
      _isTaxesInfoVisible.value = data['isTaxesInfoVisible'] ?? false;
      _isPriceInfoVisible.value = data['isPriceInfoVisible'] ?? false;
      _isMyBidsVisible.value = data['isMyBidsVisible'] ?? false;
      _isStep2Active.value = data['isStep2Active'] ?? false;
      _selectedBidAmount.value = data['selectedBidAmount'] ?? '';
      _userRegistrationStatus.value = data['userRegistrationStatus'] ?? '';
      _isUserRegistered.value = data['isUserRegistered'] ?? false;
      _userBidLimit.value = data['userBidLimit'] ?? '';
      _statusValue.value = data['statusValue'] ?? '';
      _auctionStatus.value = data['auctionStatus'] ?? '';
      _isAuctionActive.value = data['isAuctionActive'] ?? false;
      _isAuctionEnded.value = data['isAuctionEnded'] ?? false;
      _hasEndTime.value = data['hasEndTime'] ?? false;
      _timeRemaining.value = data['timeRemaining'] ?? '';
      _days.value = data['days'] ?? 0;
      _hours.value = data['hours'] ?? 0;
      _minutes.value = data['minutes'] ?? 0;
      _seconds.value = data['seconds'] ?? 0;
      _hasInitialized.value = data['hasInitialized'] ?? false;
      _isInitializing.value = data['isInitializing'] ?? false;
      _isRefreshing.value = data['isRefreshing'] ?? false;
      _auctionIdFromApi = data['auctionIdFromApi'] ?? '';
      // Also load auctionId if available
      if (data['auctionId'] != null) {
        debugPrint('Loaded auctionId from asset data: ${data['auctionId']}');
      }
      _webSocketError.value = data['webSocketError'] ?? '';
      _isWebSocketConnected.value = data['isWebSocketConnected'] ?? false;
      _hasRealTimeData.value = data['hasRealTimeData'] ?? false;
      _realTimeStatus.value = data['realTimeStatus'] ?? '';
      
      debugPrint('Loaded data for asset: $assetKey');
      debugPrint('Product name after load: ${productName}');
      debugPrint('Product ref no after load: ${productRefNo}');
      
      // Restart countdown timer if end time is available
      if (_hasEndTime.value && _lotDetails.value?.data?.auction?.endTime != null) {
        _updateTimeRemaining(_lotDetails.value!.data!.auction!.endTime!);
      }
    }
  }
  
  /// Get current asset key
  String get currentAssetKey => _currentAssetKey;
  
  /// Check if asset has saved data
  bool hasAssetData(String assetKey) {
    return _assetData.containsKey(assetKey) && 
           _assetData[assetKey]?['lotDetails'] != null;
  }
  
  /// Clear all asset data (useful for testing or app cleanup)
  void clearAllAssetData() {
    _assetData.clear();
    _currentAssetKey = '';
    debugPrint('Cleared all asset data');
  }
  
  /// Get asset data count (for debugging)
  int get assetDataCount => _assetData.length;
  
  // ==================== MISSING GETTERS ====================
  String get auctionIdFromApi => _auctionIdFromApi;
  bool get hasRealTimeData => _hasRealTimeData.value;
  String get realTimeStatus => _realTimeStatus.value;
  String get statusValue => _statusValue.value;
  RxString get statusValueRx => _statusValue;
  
  // ==================== DEPENDENCIES ====================
  late final ProductService _productService;
  AuctionSocketServiceV1? _auctionSocketService;
  
  // Callback for determining button text after registration
  Future<void> Function()? determineButtonTextCallback;
  
  // ==================== OBSERVABLE VARIABLES ====================
  // Loading states
  final RxBool _isLoading = false.obs;
  final RxBool _isInitializing = false.obs;
  final RxBool _isRefreshing = false.obs;
  final RxBool _hasInitialized = false.obs;
  final RxBool _isPlacingBid = false.obs;
  final RxBool _isRegistering = false.obs;
  
  // Data states
  final Rx<GetLotNumbersDetailModel?> _lotDetails = Rx<GetLotNumbersDetailModel?>(null);
  final RxList<String> _lotNumbers = <String>[].obs;
  final RxString _currentLotNumber = ''.obs;
  final RxString _selectedImageUrl = ''.obs;
  final RxInt _selectedImageIndex = 0.obs;
  

  
  // UI states
  final RxBool _isTaxesInfoVisible = false.obs;
  final RxBool _isPriceInfoVisible = false.obs;
  final RxBool _isMyBidsVisible = false.obs;
  final RxBool _isStep2Active = false.obs;
  final RxString _selectedBidAmount = ''.obs;
  
  // User states
  final RxString _userRegistrationStatus = ''.obs;
  final RxBool _isUserRegistered = false.obs;
  final RxString _userBidLimit = ''.obs;
  
  // Global authentication state
  final RxBool _isGloballyAuthenticated = false.obs;
  
  // Token expiration state
  final RxBool _isTokenExpired = false.obs;
  bool _hasInitializedTokenExpiration = false;
  
  // Auction states
  final RxString _auctionStatus = ''.obs;
  final RxBool _isAuctionActive = false.obs;
  final RxBool _isAuctionEnded = false.obs;
  final RxBool _isReserveMet = false.obs;
  final RxString _timeRemaining = ''.obs;
  
  // WebSocket states
  final RxBool _isWebSocketConnected = false.obs;
  final RxBool _isWebSocketLoading = false.obs;
  final RxString _webSocketError = ''.obs;
  
  // WebSocket data
  final Rx<Map<String, dynamic>?> _wsAuctionData = Rx<Map<String, dynamic>?>(null);
  final Rx<Map<String, dynamic>?> _wsBidHistory = Rx<Map<String, dynamic>?>(null);
  final RxString _wsCurrentBid = ''.obs;
  final RxString _wsBidIncrements = ''.obs;
  
  // Timer for countdown
  Timer? _countdownTimer;
  
  // ==================== TIMER MANAGEMENT ====================
  final RxInt _days = 0.obs;
  final RxInt _hours = 0.obs;
  final RxInt _minutes = 0.obs;
  final RxInt _seconds = 0.obs;
  final RxBool _hasEndTime = false.obs;
  
  // ==================== GETTERS ====================
  bool get isLoading => _isLoading.value;
  bool get isInitializing => _isInitializing.value;
  bool get isRefreshing => _isRefreshing.value;
  bool get hasInitialized => _hasInitialized.value;

  
  GetLotNumbersDetailModel? get lotDetails => _lotDetails.value;
  List<String> get lotNumbers => _lotNumbers;
  String get currentLotNumber => _currentLotNumber.value;
  String get selectedImageUrl => _selectedImageUrl.value;
  int get selectedImageIndex => _selectedImageIndex.value;
  
  bool get isTaxesInfoVisible => _isTaxesInfoVisible.value;
  bool get isPriceInfoVisible => _isPriceInfoVisible.value;
  bool get isMyBidsVisible => _isMyBidsVisible.value;
  bool get isStep2Active => _isStep2Active.value;
  String get selectedBidAmount => _selectedBidAmount.value;
  
  String get userRegistrationStatus => _userRegistrationStatus.value;
  bool get isUserRegistered => _isUserRegistered.value;
  String get userBidLimit => _userBidLimit.value;
  
  // Reactive variable getters for Obx widgets
  RxString get userRegistrationStatusRx => _userRegistrationStatus;
  RxBool get isUserRegisteredRx => _isUserRegistered;
  RxBool get isGloballyAuthenticatedRx => _isGloballyAuthenticated;
  RxBool get isTokenExpired => _isTokenExpired;
  
  // Bid selection reactive getters for UI
  RxString get selectedTextRx => _selectedText;
  RxBool get isStep2ActiveRx => _isStep2Active;
  
  // Global authentication getter
  bool get isGloballyAuthenticated => _isGloballyAuthenticated.value;
  
  // Token expiration getter and setter
  bool get hasInitializedTokenExpiration => _hasInitializedTokenExpiration;
  set hasInitializedTokenExpiration(bool value) => _hasInitializedTokenExpiration = value;
  
  String get auctionStatus => _auctionStatus.value;
  bool get isAuctionActive => _isAuctionActive.value;
  bool get isAuctionEnded => _isAuctionEnded.value;
  bool get isReserveMet => _isReserveMet.value;
  String get timeRemaining => _timeRemaining.value;
  
  // WebSocket getters
  bool get isWebSocketConnected => _isWebSocketConnected.value;
  bool get isWebSocketLoading => _isWebSocketLoading.value;
  String get webSocketError => _webSocketError.value;
  Map<String, dynamic>? get wsAuctionData => _wsAuctionData.value;
  Map<String, dynamic>? get wsBidHistory => _wsBidHistory.value;
  String get wsCurrentBid => _wsCurrentBid.value;
  String get wsBidIncrements => _wsBidIncrements.value;
  
  // ==================== TIMER UNIT GETTERS ====================
  int get days => _days.value;
  int get hours => _hours.value;
  int get minutes => _minutes.value;
  int get seconds => _seconds.value;
  bool get hasEndTime => _hasEndTime.value;
  
  /// Check if countdown timer is running
  bool get isCountdownTimerRunning => _countdownTimer != null;
   List<Map<String, dynamic>> dataList = [
    {
      "title": StringFile.details,
    },
    {
      "title": StringFile.lotEssay,
    },
    {
      "title": StringFile.conditionReport,
    },
    {
      "title": StringFile.biography,
    },
  ];
  /// Check if there's a mismatch between API status and actual time
  bool get hasApiStatusMismatch {
    if (_lotDetails.value?.data?.auction?.endTime != null && 
        _lotDetails.value?.data?.auction?.status == 'ended') {
      final endTime = _lotDetails.value!.data!.auction!.endTime!;
      final now = DateTime.now();
      final difference = endTime.difference(now);
      return !difference.isNegative; // true if API says ended but time is in future
    }
    return false;
  }
  
  /// Debug getter for hasEndTime
  bool get hasEndTimeDebug {
    debugPrint('=== HAS END TIME DEBUG ===');
    debugPrint('_hasEndTime.value: ${_hasEndTime.value}');
    debugPrint('_lotDetails.value?.data?.auction?.endTime: ${_lotDetails.value?.data?.auction?.endTime}');
    debugPrint('_lotDetails.value?.data?.auction?.endTime != null: ${_lotDetails.value?.data?.auction?.endTime != null}');
    debugPrint('=== END HAS END TIME DEBUG ===');
    return _hasEndTime.value;
  }
  
  /// Get current time remaining as formatted string
  String get currentTimeRemaining {
    if (!_hasEndTime.value || _isAuctionEnded.value) {
      return 'Auction ended';
    }
    
    final days = _days.value;
    final hours = _hours.value;
    final minutes = _minutes.value;
    final seconds = _seconds.value;
    
    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m ${seconds}s';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
  

  
  /// Get current auction ID
  String get auctionId => _getAuctionId();
  RxBool myBidsValue = false.obs;
  // RxString statusValue = ''.obs;
  // RxString auctionId = ''.obs;
  // RxString assetId = ''.obs;  // assetId 
  RxString id = ''.obs;
  RxString endTime = ''.obs;
  // RxString currentLotNumber = ''.obs;
  // RxString status = ''.obs;
  //  endTime.value = lotDetails.data?.auction?.endTime;
  //     assetId.value = lotDetails.data?.auction?.assetEdition?.assetsData?.id;
  //     id.value = lotDet
  // ==================== INITIALIZATION ====================
  @override
  void onInit() async {
    super.onInit();
    await _initializeDependencies();
    // Check authentication status on initialization
    _checkAuthenticationStatus();
     loadUserId();
    //  myBidsValue.value = false;
    // Listen to authentication status changes to refresh user registration status
    _isGloballyAuthenticated.listen((isAuthenticated) {
      if (isAuthenticated && _hasInitialized.value) {
        // User just logged in, refresh registration status
        debugPrint('Authentication status changed to authenticated, refreshing registration status');
        _refreshUserRegistrationStatusOnAuthChange();
      } else if (!isAuthenticated) {
        // User logged out, clear registration status
        debugPrint('Authentication status changed to not authenticated, clearing registration status');
        _clearUserRegistrationStatus();
      }
    });
  }
  
  Future<void> _initializeDependencies() async {
    _productService = ProductService();
    await _productService.initialize();
  }
  
  /// Clear all data (used when switching to a completely different asset)
  void _clearAllData() {
    // Clear lot details and related data
    _lotDetails.value = null;
    _lotNumbers.clear();
    _currentLotNumber.value = '';
    _selectedImageUrl.value = '';
    _selectedImageIndex.value = 0;
    
    // Clear UI states
    _isTaxesInfoVisible.value = false;
    _isPriceInfoVisible.value = false;
    _isMyBidsVisible.value = false;
    _isStep2Active.value = false;
    _selectedBidAmount.value = '';
    
    // Clear user states
    _userRegistrationStatus.value = '';
    _isUserRegistered.value = false;
    _userBidLimit.value = '';
    _statusValue.value = '';
    
    // Clear auction states
    _auctionStatus.value = '';
    _isAuctionActive.value = false;
    _isAuctionEnded.value = false;
    _hasEndTime.value = false;
    _timeRemaining.value = '';
    _days.value = 0;
    _hours.value = 0;
    _minutes.value = 0;
    _seconds.value = 0;
    
    // Clear initialization states
    _hasInitialized.value = false;
    _isInitializing.value = false;
    _isRefreshing.value = false;
    
    // Clear WebSocket states
    _webSocketError.value = '';
    _isWebSocketConnected.value = false;
    _hasRealTimeData.value = false;
    _realTimeStatus.value = '';
    
    // Stop countdown timer
    _stopCountdownTimer();
    
    // Disconnect WebSocket
    _auctionSocketService?.dispose();
    _auctionSocketService = null;
    
    debugPrint('All data cleared for new asset');
  }
  
  /// Clear lot-specific data (used when navigating between lots within same auction)
  void _clearLotData() {
    // Clear lot details and related data
    _lotDetails.value = null;
    _currentLotNumber.value = '';
    _selectedImageUrl.value = '';
    _selectedImageIndex.value = 0;
    
    // Clear UI states
    _isTaxesInfoVisible.value = false;
    _isPriceInfoVisible.value = false;
    _isMyBidsVisible.value = false;
    _isStep2Active.value = false;
    _selectedBidAmount.value = '';
    
    // Clear user states
    _userRegistrationStatus.value = '';
    _isUserRegistered.value = false;
    _userBidLimit.value = '';
    _statusValue.value = '';
    
    // Clear auction states
    _auctionStatus.value = '';
    _isAuctionActive.value = false;
    _isAuctionEnded.value = false;
    _hasEndTime.value = false;
    _timeRemaining.value = '';
    _days.value = 0;
    _hours.value = 0;
    _minutes.value = 0;
    _seconds.value = 0;
    
    // Clear WebSocket states
    _webSocketError.value = '';
    _isWebSocketConnected.value = false;
    _hasRealTimeData.value = false;
    _realTimeStatus.value = '';
    
    // Stop countdown timer
    _stopCountdownTimer();
    
    debugPrint('Lot data cleared');
  }
  
  // ==================== PUBLIC METHODS ====================
  final RxString userIdRx = ''.obs;
  
  Future<void> loadUserId() async {
    final preferences = await SharedPreferences.getInstance();
    userIdRx.value = preferences.getString("UserID") ?? 
                    preferences.getString("userId") ?? 
                    preferences.getString("user_id") ?? 
                    preferences.getString("id") ?? '';
  }


  /// Initialize product page with auction data
  Future<void> initializeProductPage({
    required String auctionId,
    required String lotNumber,
    required String endTime,
  }) async {
    // Create asset key for this asset
    final assetKey = '${auctionId}_$lotNumber';
    
    // Only switch to this asset if we're not already on it
    // This prevents double asset switching when called after navigation
    if (_currentAssetKey != assetKey) {
      debugPrint('Switching to asset $assetKey in initializeProductPage');
      switchToAsset(assetKey);
    } else {
      debugPrint('Already on asset $assetKey - skipping switch in initializeProductPage');
    }
    
    // Prevent multiple initializations for the same asset
    if (_hasInitialized.value || _isInitializing.value) {
      debugPrint('Already initialized or initializing for asset: $assetKey');
      return;
    }
    
    try {
      _isInitializing.value = true;
      
      // Add timeout to prevent infinite loading
      await Future.any([
        _initializeDataWithTimeout(auctionId, lotNumber, endTime),
        Future.delayed(const Duration(seconds: 30)).then((_) {
          throw TimeoutException('Initialization timed out after 30 seconds');
        }),
      ]);
      
    } catch (e) {
      _handleError('Failed to initialize product page', e);
    } finally {
      _isInitializing.value = false;
    }
  }
  
  /// Initialize data with timeout protection
  Future<void> _initializeDataWithTimeout(String auctionId, String lotNumber, String endTime) async {
    try {
      // Always use empty endTime to let API handle it correctly
      // This prevents stale endTime parameters from overriding API data
      debugPrint('Ignoring endTime parameter ($endTime) - letting API handle end time');
      
      // Fetch lot details
      await _fetchLotDetails(lotNumber, auctionId, '');
      
      // Fetch lot numbers for navigation (non-critical, can fail silently)
      try {
        await _fetchLotNumbers(auctionId);
      } catch (e) {
        debugPrint('Lot numbers fetch failed (non-critical): $e');
        // Continue with initialization even if lot numbers fail
      }
      
      // Fetch user registration status
      await _fetchUserRegistrationStatus(auctionId);
      
      // Update auction states
      if (_lotDetails.value != null) {
        _updateAuctionStates(_lotDetails.value!);
      }
      
      // Initialize WebSocket for real-time updates
      _initializeWebSocket(auctionId);
      
      // If user is already authenticated and approved, initialize bid increments WebSocket
      // Add a small delay to ensure the regular WebSocket is fully initialized first
      Future.delayed(Duration(milliseconds: 500), () {
        if (_isGloballyAuthenticated.value && _statusValue.value == "Accepted") {
          printMyLog('User is already authenticated and approved - initializing bid increments WebSocket');
          _initializeBidIncrementsWebSocket();
        }
      });
      
      // Start automatic status refresh (like original timer logic)
      startAutomaticStatusRefresh();
      
      // Initialize status from SharedPreferences if available
      // if (eventId != null && eventId!.isNotEmpty) {
      //   await initializeStatusFromSharedPreferences();
      // }
      
      // Mark as initialized
      _hasInitialized.value = true;
      
      debugPrint('Product page initialization completed for asset: ${auctionId}_$lotNumber');
      
    } catch (e) {
      debugPrint('Product page initialization failed: $e');
      rethrow;
    }
  }
  
  /// Handle errors during initialization
  void _handleError(String message, dynamic error) {
    debugPrint('$message: $error');
    
    // Reset initialization state
    _isInitializing.value = false;
    _hasInitialized.value = false;
    
    // Show error to user
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
  
  /// Refresh product data
  Future<void> refreshProductData() async {
    try {
      _isRefreshing.value = true;
      //printMyLog('V1 Controller - Starting product data refresh');
      
      // Get the auction ID from multiple sources to ensure we have it
      String? auctionIdToUse = _getAuctionId();
      
      // If not available from getter, try to get it from lot details
      if (auctionIdToUse == null || auctionIdToUse.isEmpty) {
        auctionIdToUse = _lotDetails.value?.data?.auction?.auctionId;
       // printMyLog('V1 Controller - Using auctionId from lot details: $auctionIdToUse');
      }
      
      // If still not available, try to get it from eventId
      if (auctionIdToUse == null || auctionIdToUse.isEmpty) {
        auctionIdToUse = eventId;
      //  printMyLog('V1 Controller - Using auctionId from eventId: $auctionIdToUse');
      }
      
      if (auctionIdToUse == null || auctionIdToUse.isEmpty) {
     //   printMyLog('V1 Controller - ERROR: No auctionId available for refresh');
        throw Exception('No auction ID available for refresh');
      }
      
     // printMyLog('V1 Controller - Refreshing for auctionId: $auctionIdToUse');
      
      // Get current lot number
      String? lotNumberToUse = _currentLotNumber.value;
      if (lotNumberToUse == null || lotNumberToUse.isEmpty) {
        lotNumberToUse = _lotDetails.value?.data?.auction?.lotNumber;
      //  printMyLog('V1 Controller - Using lotNumber from lot details: $lotNumberToUse');
      }
      
      if (lotNumberToUse == null || lotNumberToUse.isEmpty) {
     //   printMyLog('V1 Controller - ERROR: No lot number available for refresh');
        throw Exception('No lot number available for refresh');
      }
      
    //  printMyLog('V1 Controller - Using lotNumber: $lotNumberToUse');
      
      // Use the current endTime if available, otherwise let API handle it
      String? currentEndTime;
      if (_lotDetails.value?.data?.auction?.endTime != null) {
        currentEndTime = _lotDetails.value!.data!.auction!.endTime!.toIso8601String();
     //   printMyLog('V1 Controller - Using current endTime: $currentEndTime');
      }
      
      // Refresh lot details with current endTime to preserve timer
   //   printMyLog('V1 Controller - Calling _fetchLotDetails with: lotNumber=$lotNumberToUse, auctionId=$auctionIdToUse, endTime=$currentEndTime');
      await _fetchLotDetails(
        lotNumberToUse!, // Use ! since we've validated it's not null above
        auctionIdToUse!, // Use ! since we've validated it's not null above
        currentEndTime ?? '', // Use current endTime if available
      );
      
      // Refresh user registration status
      await _fetchUserRegistrationStatus(auctionIdToUse);
      
      // Refresh status from SharedPreferences (like original logic)
      await refreshStatusFromSharedPreferences(auctionIdToUse);
      
      // Update auction states
      if (_lotDetails.value != null) {
        _updateAuctionStates(_lotDetails.value!);
   //     printMyLog('V1 Controller - Auction states updated');
      }
      

      
  //    printMyLog('V1 Controller - Product data refresh completed');
      
    } catch (e) {
   //   printMyLog('V1 Controller - Error in refreshProductData: $e');
      _handleError('Failed to refresh product data', e);
    } finally {
      _isRefreshing.value = false;
    }
  }
  
  /// Force refresh auction status when API status seems incorrect
  Future<void> forceRefreshAuctionStatus() async {
    try {
      debugPrint('Force refreshing auction status due to API status mismatch');
      
      if (_lotDetails.value?.data?.auction?.endTime != null) {
        final endTime = _lotDetails.value!.data!.auction!.endTime!;
        debugPrint('Recalculating auction status based on endTime: $endTime');
        _updateTimeRemaining(endTime);
        
        // Force UI update
        update();
      }
    } catch (e) {
      debugPrint('Error force refreshing auction status: $e');
    }
  }
  
  /// Manually correct auction status when API is wrong
  void correctAuctionStatus() {
    if (hasApiStatusMismatch) {
      debugPrint('Manually correcting auction status - API status is wrong');
      forceRefreshAuctionStatus();
    }
  }
  
  /// Manually refresh authentication status and force UI update
  Future<void> refreshAuthenticationStatus() async {
    try {
      debugPrint('Manually refreshing authentication status');
      
      // Store previous authentication status
      final wasPreviouslyAuthenticated = _isGloballyAuthenticated.value;
      
      await _checkAuthenticationStatus();
      debugPrint('Authentication status after refresh: ${_isGloballyAuthenticated.value}');
      
      // Check if user just logged in
      if (!wasPreviouslyAuthenticated && _isGloballyAuthenticated.value) {
        debugPrint('🎉 User just logged in! Refreshing all data...');
        
        // Force UI update
        update();
        
        // Refresh registration status for the newly authenticated user
        final auctionId = _getAuctionId();
        if (auctionId.isNotEmpty) {
          await _fetchUserRegistrationStatus(auctionId);
          debugPrint('Registration status refreshed for new user');
          update(); // Update again after registration status
        }
      } else if (wasPreviouslyAuthenticated != _isGloballyAuthenticated.value) {
        // Authentication status changed (login/logout)
        debugPrint('Authentication status changed from $wasPreviouslyAuthenticated to ${_isGloballyAuthenticated.value}');
        update();
      }
      
    } catch (e) {
      debugPrint('Error refreshing authentication status: $e');
    }
  }
//   Future<void> refreshAuthenticationStatus() async {
//   final prefs = await SharedPreferences.getInstance();
//   final token = prefs.getString("token") ?? "";
//   // isGloballyAuthenticated = token.isNotEmpty;
//   _isGloballyAuthenticated.value = token.isNotEmpty;
//   update(); // or isGloballyAuthenticatedRx.value = ...
// }
  /// Refresh data when user returns to product screen
  Future<void> refreshOnScreenResume() async {
    try {
      debugPrint('Refreshing data on screen resume');
      
      // Always refresh authentication status first
      await _checkAuthenticationStatus();
      debugPrint('Authentication status refreshed: ${_isGloballyAuthenticated.value}');
      
      // Only refresh other data if we have initialized data
      if (_hasInitialized.value && _currentLotNumber.value.isNotEmpty) {
        final auctionId = _getAuctionId();
        
        // Refresh lot details
        await _fetchLotDetails(
          _currentLotNumber.value,
          auctionId,
          '', // Empty string - API will use its own endTime
        );
        
        // Refresh user registration status
        await _fetchUserRegistrationStatus(auctionId);
        
        // Update auction states
        if (_lotDetails.value != null) {
          _updateAuctionStates(_lotDetails.value!);
        }
        
        debugPrint('Data refreshed on screen resume');
      }
      
      // Force UI update after authentication check
      update();
      
    } catch (e) {
      debugPrint('Failed to refresh data on screen resume: $e');
    }
  }
  
  /// Navigate to next lot
  Future<void> navigateToNextLot() async {
    debugPrint('=== NAVIGATE TO NEXT LOT DEBUG ===');
    debugPrint('_hasInitialized: ${_hasInitialized.value}');
    debugPrint('_currentLotNumber: ${_currentLotNumber.value}');
    debugPrint('_lotNumbers: $_lotNumbers');
    
    if (_hasInitialized.value && _currentLotNumber.value.isNotEmpty) {
      final currentIndex = _lotNumbers.indexOf(_currentLotNumber.value);
      debugPrint('currentIndex: $currentIndex');
      debugPrint('_lotNumbers.length: ${_lotNumbers.length}');
      
              if (currentIndex < _lotNumbers.length - 1) {
          final nextLotNumber = _lotNumbers[currentIndex + 1];
          debugPrint('nextLotNumber: $nextLotNumber');
          debugPrint('About to call _navigateToLot with: $nextLotNumber');
          
          await _navigateToLot(nextLotNumber);
          
          debugPrint('After _navigateToLot call - _currentLotNumber: ${_currentLotNumber.value}');
      } else {
        debugPrint('Already at last lot, cannot navigate forward');
      }
    } else {
      debugPrint('Cannot navigate - not initialized or no current lot');
    }
    debugPrint('=== END NAVIGATE TO NEXT LOT DEBUG ===');
  }
  
  /// Navigate to previous lot
  Future<void> navigateToPreviousLot() async {
    if (_hasInitialized.value && _currentLotNumber.value.isNotEmpty) {
      final currentIndex = _lotNumbers.indexOf(_currentLotNumber.value);
      if (currentIndex > 0) {
        final previousLotNumber = _lotNumbers[currentIndex - 1];
        
        await _navigateToLot(previousLotNumber);
      }
    }
  }
  
  /// Select image for display
  void selectImage(String imageUrl, int index) {
    _selectedImageUrl.value = imageUrl;
    _selectedImageIndex.value = index;
  }
  
  /// Toggle taxes info visibility
  void toggleTaxesInfo() {
    _isTaxesInfoVisible.value = !_isTaxesInfoVisible.value;
  }
  
  /// Toggle price info visibility
  void togglePriceInfo() {
    _isPriceInfoVisible.value = !_isPriceInfoVisible.value;
  }
  
  /// Toggle my bids visibility
  void toggleMyBids() {
    _isMyBidsVisible.value = !_isMyBidsVisible.value;
  }
  
  /// Toggle bid selection step
  void toggleBidSelection() {
    _isStep2Active.value = !_isStep2Active.value;
  }
  
  /// Select bid amount
  void selectBidAmount(String amount) {
    _selectedBidAmount.value = amount;
    _isStep2Active.value = false;
  }
  
  // ==================== PRIVATE METHODS ====================
  
  /// Fetch lot numbers for navigation
  Future<void> _fetchLotNumbers(String auctionId) async {
    try {
      _isLoading.value = true;
      
      debugPrint('=== FETCH LOT NUMBERS DEBUG ===');
      debugPrint('BEFORE fetch - _lotNumbers: $_lotNumbers');
      debugPrint('BEFORE fetch - hasPreviousLot: ${hasPreviousLot}');
      debugPrint('BEFORE fetch - hasNextLot: ${hasNextLot}');
      
      final lotNumbers = await _productService.fetchLotNumbers(auctionId);
      _lotNumbers.value = lotNumbers;
      
      debugPrint('AFTER fetch - _lotNumbers: $_lotNumbers');
      debugPrint('AFTER fetch - hasPreviousLot: ${hasPreviousLot}');
      debugPrint('AFTER fetch - hasNextLot: ${hasNextLot}');
      debugPrint('=== END FETCH LOT NUMBERS DEBUG ===');
      
    } catch (e) {
      debugPrint('Lot numbers fetch failed: $e');
      // Don't show error to user since this is non-critical
      _lotNumbers.value = [];
    } finally {
      _isLoading.value = false;
    }
  }
  Rx<GetLotNumbersDetailModel> getLotNumbersDetailModel = GetLotNumbersDetailModel().obs;
  /// Fetch lot details
  Future<void> _fetchLotDetails(String lotNumber, String auctionId, String endTime) async {
    try {
      _isLoading.value = true;
      
      // Debug logging for end time parameter
      debugPrint('=== FETCH LOT DETAILS DEBUG ===');
      debugPrint('_fetchLotDetails called with lotNumber: $lotNumber');
      debugPrint('auctionId: $auctionId');
      debugPrint('endTime parameter: $endTime');
      debugPrint('endTime isEmpty: ${endTime.isEmpty}');
      debugPrint('Current _currentLotNumber: ${_currentLotNumber.value}');
      
      final lotDetails = await _productService.fetchLotDetails(
        lotNumber: lotNumber,
        auctionId: auctionId,
        endTime: endTime,
      );
      getLotNumbersDetailModel.value = lotDetails!;
      if (lotDetails?.data?.auction?.status != null) {
        statusValue2Rx.value = lotDetails!.data!.auction!.status!;
      }
      if (lotDetails?.data?.auction?.endTime != null) {
        this.endTime.value = lotDetails!.data!.auction!.endTime!.toString();
      }
      // assetId.value = lotDetails.data?.auction?.assetEdition?.assetsData?.id;
      if (lotDetails?.data?.auction?.id != null) {
        id.value = lotDetails!.data!.auction!.id!;
      }
     
      if (lotDetails != null) {
        _lotDetails.value = lotDetails;
        
        // Debug logging for API response
        debugPrint('API Response lotDetails:');
        debugPrint('  - auction.status: ${lotDetails.data?.auction?.status}');
        debugPrint('  - auction.endTime: ${lotDetails.data?.auction?.endTime}');
        debugPrint('  - auction.auctionId: ${lotDetails.data?.auction?.auctionId}');
        debugPrint('  - lotNumber: ${lotDetails.data?.auction?.lotNumber}');
        
        // Set auctionIdFromApi from the API response
        if (lotDetails.data?.auction?.auctionId != null) {
          _auctionIdFromApi = lotDetails.data!.auction!.auctionId!;
          debugPrint('Set _auctionIdFromApi to: $_auctionIdFromApi');
        }
        
        // Set default selected image
        if (lotDetails.data?.auction?.assetEdition?.assetsData?.mainAssetUrl != null) {
          _selectedImageUrl.value = _productService.getImageUrl(
            lotDetails.data!.auction!.assetEdition!.assetsData!.mainAssetUrl!
          );
        }
      }
      
      debugPrint('=== END FETCH LOT DETAILS DEBUG ===');
      
    } catch (e) {
      _handleError('Failed to fetch lot details', e);
    } finally {
      _isLoading.value = false;
    }
  }
  
  /// Fetch user registration status
  Future<void> _fetchUserRegistrationStatus(String auctionId) async {
    try {
      // First check if user is authenticated
      final isAuthenticated = await _checkAuthenticationStatus();
      
      if (!isAuthenticated) {
        // User is not authenticated, clear all registration-related values
        _userRegistrationStatus.value = '';
        _isUserRegistered.value = false;
        _userBidLimit.value = '';
        printMyLog('User not authenticated - clearing registration status in fetch');
        return;
      }
      
      // User is authenticated, proceed with registration status check
      // Try to get registration data from the main API response first
      final userBidLimit = _lotDetails.value?.data?.userBidLimit;
      
      if (userBidLimit != null && userBidLimit.isNotEmpty) {
        _userBidLimit.value = userBidLimit;
        // _userRegistrationStatus.value = 'Available';
        _isUserRegistered.value = true;
        printMyLog('User registration status extracted from main API response - Available');
        return;
      }
      
      // Fallback to separate API call if not available in main response
      final registrationData = await _productService.fetchUserRegistrationStatus(auctionId);
      
      if (registrationData != null) {
        final status = registrationData['status'] ?? '';
        _userRegistrationStatus.value = status;
        _isUserRegistered.value = status == 'Accepted';
        
        if (registrationData['userBidLimit'] != null) {
          _userBidLimit.value = registrationData['userBidLimit'].toString();
        }
      } else {
        // If no registration data found but user is authenticated, they might have just registered
        // Set a default status to show the button
        _userRegistrationStatus.value = 'Pending';
        _isUserRegistered.value = true;
        printMyLog('No registration data found, assuming newly registered user with Pending status');
      }
      
    } catch (e) {
      printMyLog('User registration status fetch failed: $e');
    }
  }
  
  /// Navigate to specific lot
  Future<void> _navigateToLot(String lotNumber) async {
    // Create asset key for this lot
    final auctionId = _getAuctionId();
    final assetKey = '${auctionId}_$lotNumber';
    
    // Add debug logging to track navigation
    debugPrint('=== NAVIGATE TO LOT DEBUG ===');
    debugPrint('lotNumber parameter: $lotNumber');
    debugPrint('auctionId: $auctionId');
    debugPrint('assetKey: $assetKey');
    debugPrint('current asset key: $_currentAssetKey');
    debugPrint('will switch to: $assetKey');
    
    // Switch to this asset (this will save previous asset data and load this asset's data)
    switchToAsset(assetKey);
    
    // Update current lot number
    _currentLotNumber.value = lotNumber;
    
    debugPrint('After switch - current asset key: $_currentAssetKey');
    debugPrint('After switch - current lot number: ${_currentLotNumber.value}');
    debugPrint('About to call _fetchLotDetails with lotNumber: $lotNumber');
    
    // Fetch lot details for the new lot
    await _fetchLotDetails(
      lotNumber,
      auctionId,
      '', // Empty string - API will use its own endTime
    );
    
    debugPrint('After _fetchLotDetails - current lot number: ${_currentLotNumber.value}');
    debugPrint('=== END NAVIGATE TO LOT DEBUG ===');
  }
  
  /// Handle asset change - called when navigating to a different asset
  void onAssetChange(String newAssetKey) {
    debugPrint('Asset changed to: $newAssetKey');
    
    // Clear all data for the new asset
    _clearAllData();
    
    // Reset initialization flag
    _hasInitialized.value = false;
    
    // Stop any running timers
    _stopCountdownTimer();
    
    // Disconnect WebSocket if connected
    _auctionSocketService?.dispose();
    _auctionSocketService = null;
    
    debugPrint('Asset change handled - all data cleared');
  }
  
  /// Handle route change - called when navigating to a different route
  void onRouteChange() {
    debugPrint('Route changed - cleaning up current asset data');
    
    // Clear all data
    _clearAllData();
    
    // Reset initialization flag
    _hasInitialized.value = false;
    
    // Stop any running timers
    _stopCountdownTimer();
    
    // Disconnect WebSocket if connected
    _auctionSocketService?.dispose();
    _auctionSocketService = null;
    
    debugPrint('Route change handled - all data cleared');
  }
  
  /// Update auction states based on auction data
  void _updateAuctionStates(GetLotNumbersDetailModel lotDetails) {
    final auction = lotDetails.data?.auction;
    if (auction == null) return;
    
    // Update auction status
    _auctionStatus.value = auction.status ?? '';
    
    // Debug logging for auction status
    debugPrint('=== AUCTION STATUS DEBUG ===');
    debugPrint('Raw auction status: ${auction.status}');
    debugPrint('Auction endTime: ${auction.endTime}');
    debugPrint('Current time: ${DateTime.now()}');
    debugPrint('Auction endTime is null: ${auction.endTime == null}');
    debugPrint('Auction endTime type: ${auction.endTime.runtimeType}');
    
    // Check if API status seems incorrect
    if (auction.status == 'ended' && auction.endTime != null) {
      final now = DateTime.now();
      final difference = auction.endTime!.difference(now);
      if (!difference.isNegative) {
        debugPrint('⚠️ WARNING: API says auction ended but endTime is in the future!');
        debugPrint('Time difference: $difference (positive = still active)');
        debugPrint('This suggests the API status is incorrect - will use timer logic instead');
        
        // Force refresh the auction status based on actual time
        WidgetsBinding.instance.addPostFrameCallback((_) {
          forceRefreshAuctionStatus();
        });
      }
    }
    
    // Check if reserve is met
    if (auction.currentBidData != null) {
      final currentBid = double.tryParse(auction.currentBidData!.bidAmount ?? '0') ?? 0;
      final reservePrice = double.tryParse(auction.reservePrice ?? '0') ?? 0;
      _isReserveMet.value = currentBid >= reservePrice;
    }
    
    // Start timer if end time is available - this should take precedence over API status
    if (auction.endTime != null) {
      debugPrint('Starting timer with endTime: ${auction.endTime}');
      debugPrint('Timer logic will override API status for accurate auction state');
      _updateTimeRemaining(auction.endTime!);
      
      // Timer logic will set the correct auction states based on actual time
      // Don't override with potentially incorrect API status here
    } else {
      // If no end time available, fall back to API status
      debugPrint('No end time available, using API status as fallback');
      _isAuctionActive.value = auction.status == 'live' || auction.status == 'upcoming';
      _isAuctionEnded.value = auction.status == 'ended';
      
      debugPrint('_isAuctionActive set to: ${_isAuctionActive.value}');
      debugPrint('_isAuctionEnded set to: ${_isAuctionEnded.value}');
    }
    
    debugPrint('=== END AUCTION STATUS DEBUG ===');
  }
  
  /// Update time remaining for auction
  void _updateTimeRemaining(DateTime endTime) {
    try {
      final now = DateTime.now();
      final difference = endTime.difference(now);
      
      debugPrint('=== TIMER DEBUG ===');
      debugPrint('End time: $endTime');
      debugPrint('Current time: $now');
      debugPrint('Difference: $difference');
      debugPrint('Is negative: ${difference.isNegative}');
      
      if (difference.isNegative) {
        // Auction has ended
        debugPrint('Auction has ended - setting _isAuctionEnded = true');
        _timeRemaining.value = 'Auction Ended';
        _isAuctionEnded.value = true;
        _isAuctionActive.value = false;
        _hasEndTime.value = false; // Set to false when auction ends
        _stopCountdownTimer();
        
      } else {
        // Auction is still active
        debugPrint('Auction is still active - setting _isAuctionEnded = false');
        final days = difference.inDays;
        final hours = difference.inHours.remainder(24);
        final minutes = difference.inMinutes.remainder(60);
        final seconds = difference.inSeconds.remainder(60);
        
        _days.value = days;
        _hours.value = hours;
        _minutes.value = minutes;
        _seconds.value = seconds;
        
        // Ensure auction is marked as active when time is remaining
        _isAuctionEnded.value = false;
        _isAuctionActive.value = true;
        _hasEndTime.value = true; // Set to true when auction is active
        
        if (days > 0) {
          _timeRemaining.value = '${days}d ${hours}h ${minutes}m';
        } else if (hours > 0) {
          _timeRemaining.value = '${hours}h ${minutes}m';
        } else if (minutes > 0) {
          _timeRemaining.value = '${minutes}m ${seconds}s';
        } else {
          _timeRemaining.value = '${seconds}s';
        }
        
        // Start countdown timer if not already running
        _startCountdownTimer(endTime);
      }
      
      debugPrint('Final _isAuctionEnded value: ${_isAuctionEnded.value}');
      debugPrint('Final _hasEndTime value: ${_hasEndTime.value}');
      debugPrint('=== END TIMER DEBUG ===');
      
    } catch (e) {
      printMyLog('Error updating time remaining: $e');
      _timeRemaining.value = 'Error calculating time';
    }
  }

  /// Start countdown timer
  void _startCountdownTimer(DateTime endTime) {
    _stopCountdownTimer(); // Stop any existing timer
    
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      try {
        final now = DateTime.now();
        final difference = endTime.difference(now);
        
        if (difference.isNegative) {
          _timeRemaining.value = 'Auction ended';
          _isAuctionEnded.value = true;
          _isAuctionActive.value = false;
          _days.value = 0;
          _hours.value = 0;
          _minutes.value = 0;
          _seconds.value = 0;
          _stopCountdownTimer();
        } else {
          final days = difference.inDays;
          final hours = difference.inHours % 24;
          final minutes = difference.inMinutes % 60;
          final seconds = difference.inSeconds % 60;
          
          // Update reactive timer variables
          _days.value = days;
          _hours.value = hours;
          _minutes.value = minutes;
          _seconds.value = seconds;
          
          // Ensure auction is marked as active when time is remaining
          _isAuctionEnded.value = false;
          _isAuctionActive.value = true;
          
          debugPrint('Timer: Auction active, setting _isAuctionEnded = false, _isAuctionActive = true');
          
          if (days > 0) {
            _timeRemaining.value = '${days}d ${hours}h ${minutes}m';
          } else if (hours > 0) {
            _timeRemaining.value = '${hours}h ${minutes}m';
          } else if (minutes > 0) {
            _timeRemaining.value = '${minutes}m ${seconds}s';
          } else {
            _timeRemaining.value = '${seconds}s';
          }
          
        }
        
        // Trigger UI update every second
        update();
      } catch (e) {
                 debugPrint('Error in countdown timer: $e');
        _stopCountdownTimer();
      }
    });
    
  }

  /// Stop countdown timer
  void _stopCountdownTimer() {
    if (_countdownTimer != null) {
      _countdownTimer!.cancel();
      _countdownTimer = null;
    }
  }
  
  /// Get auction ID from current lot details
  String _getAuctionId() {
    // Get from lot details
    final auctionId = _lotDetails.value?.data?.auction?.auctionId ?? '';
    return auctionId;
  }
  
  /// Get auction ID from current lot details
  String _getId() {
    // Get from lot details
    final id = _lotDetails.value?.data?.auction?.id ?? '';
    return id;
  }

  /// Get end time from current lot details
  String _getEndTime() {
    return _lotDetails.value?.data?.auction?.endTime?.toIso8601String() ?? '';
  }
  
 
  
  /// Initialize WebSocket connection for real-time auction updates
  void _initializeWebSocket(String auctionId) {
    try {
  
      
      
      // Check if we have authentication token before initializing WebSocket
      _checkAuthenticationStatus().then((isAuthenticated) {
        if (isAuthenticated) {

        } else {
          
          
        }
        String id = _getId();
        // Initialize WebSocket regardless of authentication status
        // The WebSocket service will handle both authenticated and unauthenticated connections
        printMyLog('=== INITIALIZING WEBSOCKET SERVICE ===');
        printMyLog('Auction ID: $id');
        printMyLog('API URL: $baseUri');
        printMyLog('Callbacks registered: onAuctionDataReceived, onBidHistoryReceived, onError, onConnected, onDisconnected');
        
        _auctionSocketService = AuctionSocketServiceV1(
          auctionId: id,
          apiUrl: baseUri, // Using baseUri from api_call.dart
          onAuctionDataReceived: _onAuctionDataReceived,
          onBidHistoryReceived: _onBidHistoryReceived,
          onError: _onWebSocketError,
          onConnected: _onWebSocketConnected,
          onDisconnected: _onWebSocketDisconnected,
        );
        
        printMyLog('WebSocket service initialized: ${_auctionSocketService != null}');
        printMyLog('=== END WEBSOCKET INITIALIZATION ===');
        
        
        
        
      });
      
    } catch (e) {
      
      _webSocketError.value = 'WebSocket initialization failed: $e';
      _isWebSocketLoading.value = false;
    }
  }
  
  /// Check if user is authenticated
  Future<bool> _checkAuthenticationStatus() async {
    try {
      // Try to get token from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      
      final isAuthenticated = token != null && token.isNotEmpty && token != "null" && token != "undefined";
      
      // Update the global authentication status for synchronous access
      _isGloballyAuthenticated.value = isAuthenticated;
      
      debugPrint('=== AUTHENTICATION CHECK ===');
      debugPrint('Token value: ${token ?? "NULL"}');
      debugPrint('Token length: ${token?.length ?? 0}');
      debugPrint('Is authenticated: $isAuthenticated');
      // debugPrint('Available auth keys: ${prefs.getKeys().where((key) => key.contains('token') || key.contains('auth')).toList()}');
      debugPrint('=== END AUTHENTICATION CHECK ===');
      
      return isAuthenticated;
    } catch (e) {
      debugPrint('Error checking authentication status: $e');
      _isGloballyAuthenticated.value = false;
      return false;
    }
  }
  
  /// Check if user is authenticated (synchronous version for getters)
  bool _checkAuthenticationStatusSync() {
    try {
      // Use the global authentication status that gets updated when checking tokens
      return _isGloballyAuthenticated.value;
    } catch (e) {
      debugPrint('Error in sync authentication check: $e');
      return false;
    }
  }
  
  /// Handle real-time auction data updates
  void _onAuctionDataReceived(Map<String, dynamic> auctionData) {
    printMyLog('=== WEBSOCKET AUCTION DATA RECEIVED ===');
    printMyLog('Raw auction data: $auctionData');
    printMyLog('Data keys: ${auctionData.keys.toList()}');
    
    try {
      // Store the auction data
      _wsAuctionData.value = auctionData;
      printMyLog('Stored _wsAuctionData.value: ${_wsAuctionData.value}');
      
      // Update current bid information
      if (auctionData['currentBidData'] != null) {
        final currentBid = auctionData['currentBidData'];
        printMyLog('Current bid data: $currentBid');
        
        // Update current bid amount
        if (currentBid['bidAmount'] != null) {
          _wsCurrentBid.value = currentBid['bidAmount'].toString();
          printMyLog('Updated _wsCurrentBid.value: ${_wsCurrentBid.value}');
        }
      }
      
      // Always update UI when auction data is received (especially for bidIncrements)
      update(); // Trigger UI refresh
      
      // Update bid increments if available
      if (auctionData['bidIncrements'] != null) {
        final increments = auctionData['bidIncrements'];
        printMyLog('Bid increments received: $increments');
        printMyLog('Increments type: ${increments.runtimeType}');
        printMyLog('Is list: ${increments is List}');
        
        if (increments is List && increments.isNotEmpty) {
          _wsBidIncrements.value = increments.join(', ');
          printMyLog('Updated _wsBidIncrements.value: ${_wsBidIncrements.value}');
          printMyLog('Bid increments count: ${increments.length}');
        }
      } else {
        printMyLog('No bidIncrements in auction data');
      }
      
      // Update time remaining if endTime is available in auctionData
      if (auctionData['endTime'] != null) {
        try {
          final endTimeString = auctionData['endTime'];
          final endTime = DateTime.parse(endTimeString);
          printMyLog('Parsed endTime: $endTime');

          _updateTimeRemaining(endTime);
        } catch (e) {
          debugPrint('WebSocket: Error parsing endTime from auctionData: $e');
        }
      }
      
      printMyLog('=== END WEBSOCKET AUCTION DATA ===');
    } catch (e) {
      debugPrint('WebSocket: Error processing auction data: $e');
      printMyLog('WebSocket error: $e');
    }
  }
  
  /// Handle real-time bid history updates
  void _onBidHistoryReceived(Map<String, dynamic> bidHistory) {

    
    
    try {
      // Store bid history data
      _wsBidHistory.value = bidHistory;

      
      // Update UI with new bid history

      update(); // Trigger UI refresh
      
    } catch (e) {
      debugPrint('WebSocket: Error processing bid history: $e');
    }
  }
  
  /// Handle WebSocket connection established
  void _onWebSocketConnected() {
    printMyLog('=== WEBSOCKET CONNECTED ===');
    printMyLog('WebSocket connection established successfully');
    printMyLog('Previous _isWebSocketConnected.value: ${_isWebSocketConnected.value}');
    
    _isWebSocketConnected.value = true;
    _isWebSocketLoading.value = false;
    _webSocketError.value = '';
    
    printMyLog('WebSocket status updated: connected=true, loading=false, error=""');
    printMyLog('New _isWebSocketConnected.value: ${_isWebSocketConnected.value}');
    printMyLog('WebSocket service status: ${webSocketServiceStatus}');
    update();
    printMyLog('=== END WEBSOCKET CONNECTED ===');
  }
  
  /// Handle WebSocket connection lost
  void _onWebSocketDisconnected() {
    printMyLog('=== WEBSOCKET DISCONNECTED ===');
    printMyLog('WebSocket connection lost');
    printMyLog('Previous _isWebSocketConnected.value: ${_isWebSocketConnected.value}');
    
    _isWebSocketConnected.value = false;
    
    printMyLog('WebSocket status updated: connected=false');
    printMyLog('New _isWebSocketConnected.value: ${_isWebSocketConnected.value}');
    printMyLog('WebSocket service status: ${webSocketServiceStatus}');
    update();
    printMyLog('=== END WEBSOCKET DISCONNECTED ===');
  }
  
  /// Handle WebSocket errors
  void _onWebSocketError(String message) {
    printMyLog('=== WEBSOCKET ERROR ===');
    printMyLog('WebSocket error received: $message');
    debugPrint('WebSocket Error: $message');
    _webSocketError.value = message;
    _isWebSocketLoading.value = false;
    
    // Check if it's a WebSocket unsupported error
    if (message.contains('does not support WebSocket') || 
        message.contains('connection timeout') ||
        message.contains('not responding')) {
      _webSocketError.value = 'Real-time updates are not available. The app will continue to work with manual refresh.';
      
      // Log the issue instead of showing snackbar
      debugPrint('Real-time updates unavailable: $message');
    } else {
      // Log other WebSocket issues instead of showing snackbar
      debugPrint('WebSocket connection issue: $message');
    }
    
    update();
  }
  
  /// Manually reconnect WebSocket
  void reconnectWebSocket() {
    if (_auctionSocketService != null) {

      _auctionSocketService!.reconnect();
    }
  }
  
  /// Force UI refresh (useful for debugging)
  void forceRefresh() {

    update();
  }

  /// Refresh timer manually (useful for debugging)
  void refreshTimer() {
    try {
      final auction = _lotDetails.value?.data?.auction;
      if (auction?.endTime != null) {

        _updateTimeRemaining(auction!.endTime!);
        // Force UI update
        update();
        
      } else {
        debugPrint('Cannot refresh timer: no end time available');
      }
    } catch (e) {
      debugPrint('Error refreshing timer: $e');
    }
  }
  
  /// Get WebSocket data summary for debugging
  String get webSocketDataSummary {
    return 'Auction: ${_wsAuctionData.value != null ? "Yes" : "No"}, '
           'Bid History: ${_wsBidHistory.value != null ? "Yes" : "No"}, '
           'Current Bid: ${_wsCurrentBid.value.isNotEmpty ? _wsCurrentBid.value : "No"}, '
           'Increments: ${_wsBidIncrements.value.isNotEmpty ? _wsBidIncrements.value : "No"}';
  }
  
  /// Check if WebSocket service is available
  bool get isWebSocketServiceAvailable => _auctionSocketService != null;
  
  /// Get WebSocket service status
  String get webSocketServiceStatus {
    if (_auctionSocketService == null) return 'Not initialized';
    if (_auctionSocketService!.isDisposed) return 'Disposed';
    if (_auctionSocketService!.isConnected) return 'Connected';
    return 'Disconnected';
  }
  
  /// Get authentication debug info
  Future<String> get authenticationDebugInfo async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final allKeys = prefs.getKeys().toList();
      final authKeys = allKeys.where((key) => 
        key.contains('token') || 
        key.contains('auth') || 
        key.contains('user') ||
        key.contains('login')
      ).toList();
      
      String debugInfo = 'Authentication Debug Info:\n';
      debugInfo += 'All keys: ${allKeys.take(20).join(', ')}${allKeys.length > 20 ? '...' : ''}\n';
      debugInfo += 'Auth-related keys: ${authKeys.join(', ')}\n';
      
      for (final key in authKeys.take(5)) {
        final value = prefs.get(key);
        if (value != null) {
          final valueStr = value.toString();
          final displayValue = valueStr.length > 50 ? '${valueStr.substring(0, 50)}...' : valueStr;
          debugInfo += '$key: $displayValue\n';
        }
      }
      
      // Also get WebSocket service status if available
      if (_auctionSocketService != null) {
        try {
          final wsStatus = await _auctionSocketService!.getAuthenticationStatus();
          debugInfo += '\nWebSocket Status:\n';
          debugInfo += 'Has Token: ${wsStatus['hasToken']}\n';
          debugInfo += 'Token Length: ${wsStatus['tokenLength']}\n';
          debugInfo += 'Is Connected: ${wsStatus['isConnected']}\n';
          debugInfo += 'Is Loading: ${wsStatus['isLoading']}\n';
          debugInfo += 'Reconnect Attempts: ${wsStatus['reconnectAttempts']}\n';
        } catch (e) {
          debugInfo += '\nWebSocket Status Error: $e\n';
        }
      } else {
        debugInfo += '\nWebSocket Service: Not initialized\n';
      }
      
      return debugInfo;
    } catch (e) {
      return 'Error getting auth debug info: $e';
    }
  }
  

  
  // ==================== UTILITY METHODS ====================
   String formatBidAmountRemoveDecimalValue(String bidAmount) {
    double amount = double.tryParse(bidAmount) ?? 0.0;

    NumberFormat formatter = NumberFormat('#,###');

    return '\$${formatter.format(amount)}';
  }
  
  String formatBidAmount(String? bidAmount) {
  double amount = double.tryParse(bidAmount ?? '') ?? 0.0;

  NumberFormat formatter = NumberFormat('#,###');

  return '\$${formatter.format(amount)}';
 }

  /// Check if lot has previous lot
  bool get hasPreviousLot {
    final currentIndex = _lotNumbers.indexOf(_currentLotNumber.value);
    return currentIndex > 0;
  }
  
  /// Check if lot has next lot
  bool get hasNextLot {
    final currentIndex = _lotNumbers.indexOf(_currentLotNumber.value);
    return currentIndex < _lotNumbers.length - 1;
  }
  
  /// Get the previous lot number
  String get previousLotNumber {
    final currentIndex = _lotNumbers.indexOf(_currentLotNumber.value);
    if (currentIndex > 0) {
      return _lotNumbers[currentIndex - 1];
    }
    return '';
  }
  
  /// Get the next lot number
  String get nextLotNumber {
    final currentIndex = _lotNumbers.indexOf(_currentLotNumber.value);
    if (currentIndex < _lotNumbers.length - 1) {
      return _lotNumbers[currentIndex + 1];
    }
    return '';
  }
  
  /// Get current bid amount
  String get currentBidAmount {
    // Prioritize WebSocket data for real-time updates
    if (_wsCurrentBid.value.isNotEmpty) {
      return formatBidAmount(_wsCurrentBid.value);
    }
    
    // Fallback to API data - using the correct data structure
    final currentBid = _lotDetails.value?.data?.auction?.currentBidData?.bidAmount;
    if (currentBid != null && currentBid.isNotEmpty) {
      return formatBidAmount(currentBid);
    }
    
    // Use bidAmount as starting bid if no current bid
    final startingBid = _lotDetails.value?.data?.auction?.bidAmount;
    return formatBidAmount(startingBid);
  }

    /// Calculate average bid amount
  double calculateAverage(String bidAmount, String upperLimit) {
    double bid = double.tryParse(bidAmount) ?? 0.0;
    double upper = double.tryParse(upperLimit) ?? 0.0;
    return bid + ((bid * 6) / 100);
  }
  
  String get averageFromAPI {
    final bidAmountStr = _lotDetails.value?.data?.auction?.currentBidData?.bidAmount?.toString() ?? '0';
    final upperLimitStr = _lotDetails.value?.data?.auction?.currentBidData?.upperLimit?.toString() ?? '0';
    final currentBid = _lotDetails.value?.data?.auction?.currentBidData?.bidAmount;
    
    if (currentBid != null && currentBid.isNotEmpty) {
      return calculateAverage(bidAmountStr, upperLimitStr).toString();
    }
    return '0';
  }
  
  /// Get price range
  String get priceRange {
    final minPrice = _lotDetails.value?.data?.auction?.minPrice;
    final maxPrice = _lotDetails.value?.data?.auction?.maxPrice;
    
    if (minPrice != null && maxPrice != null) {
      return '${formatBidAmount(minPrice)} - ${formatBidAmount(maxPrice)}';
    }
    
    // Fallback to bidAmount if no price range
    final bidAmount = _lotDetails.value?.data?.auction?.bidAmount;
    if (bidAmount != null && bidAmount.isNotEmpty) {
      return 'Starting at ${formatBidAmount(bidAmount)}';
    }
    
    return 'Price not available';
  }
  
  /// Get product name
  String get productName {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.name ?? 'Product Name Not Available';
  }
  
  /// Get product reference number
  String get productRefNo {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.refNo ?? 'Ref: N/A';
  }
  
  /// Get product year
  String get productYear {
    final year = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.year;
    return year != null ? '(c) $year' : '';
  }
  
  /// Get lot number
  String get lotNumber {
    return _lotDetails.value?.data?.auction?.lotNumber ?? 'Lot: N/A';
  }
  
  /// Get product description
  String get productDescription {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.description ?? '';
  }
  
  /// Get product images
  List<String> get productImages {
    final mediaFiles = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.assetMediaFileData;
    if (mediaFiles == null || mediaFiles.isEmpty) return [];
    
    return mediaFiles.map((media) => _productService.getImageUrl(media.filePath ?? '')).toList();
  }
  
  /// Get main product image
  String get mainProductImage {
    final mainUrl = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.mainAssetUrl;
    if (mainUrl != null && mainUrl.isNotEmpty) {
      return _productService.getImageUrl(mainUrl);
    }
    
    // Fallback to first available image
    final images = productImages;
    return images.isNotEmpty ? images.first : '';
  }
  
  /// Get bid increments
  List<String> get bidIncrements {
    // Prioritize WebSocket data for real-time updates
    if (_wsBidIncrements.value.isNotEmpty) {
      return _wsBidIncrements.value.split(', ').where((e) => e.isNotEmpty).toList();
    }
    
    // Note: The Auction class doesn't have bidIncrements property
    // We'll use default values for now
    return [];
  }
  
  /// Get bid increments as Map format for UI compatibility
  List<Map<String, dynamic>> get bidIncrementsMap {
    printMyLog('=== BID INCREMENTS MAP GETTER CALLED ===');
    printMyLog('_wsAuctionData.value: ${_wsAuctionData.value}');
    
    // Try to get from WebSocket data first
    if (_wsAuctionData.value != null && 
        _wsAuctionData.value!['bidIncrements'] != null) {
      final increments = _wsAuctionData.value!['bidIncrements'];
      printMyLog('WebSocket bidIncrements found: $increments');
      printMyLog('Increments type: ${increments.runtimeType}');
      printMyLog('Is list: ${increments is List}');
      
      if (increments is List && increments.isNotEmpty) {
        final result = increments.map((increment) => {
          'value': increment.toString(),
          'label': increment.toString(),
        }).toList();
        printMyLog('Returning WebSocket increments: $result');
        return result;
      } else {
        printMyLog('WebSocket increments is not a valid list or is empty');
      }
    } else {
      printMyLog('No WebSocket bidIncrements available');
      if (_wsAuctionData.value == null) {
        printMyLog('_wsAuctionData.value is null');
      } else {
        printMyLog('_wsAuctionData.value keys: ${_wsAuctionData.value!.keys.toList()}');
        printMyLog('bidIncrements key exists: ${_wsAuctionData.value!.containsKey('bidIncrements')}');
      }
    }
    
    // Fallback to default increments if none available
    final defaultIncrements = [
      {'value': '100', 'label': '100'},
      {'value': '200', 'label': '200'},
      {'value': '500', 'label': '500'},
      {'value': '1000', 'label': '1000'},
    ];
    printMyLog('Returning default increments: $defaultIncrements');
    printMyLog('=== END BID INCREMENTS MAP GETTER ===');
    return defaultIncrements;
  }
  
  /// Get bid history
  List<dynamic> get bidHistory {
    // Prioritize WebSocket data for real-time updates
    if (_wsBidHistory.value != null && _wsBidHistory.value!['rows'] != null) {
      return _wsBidHistory.value!['rows'] ?? [];
    }
    
    // Note: The Auction class doesn't have bidHistory property
    // We'll use default values for now
    return [];
  }
  
  /// Get bid history count from API response
  int get bidHistoryCount {
    return _lotDetails.value?.data?.bidHistoryCount ?? 0;
  }
 
  /// Get reserve price
  String get reservePrice {
    final reserve = _lotDetails.value?.data?.auction?.reservePrice;
    if (reserve != null && reserve.isNotEmpty) {
      return formatBidAmount(reserve);
    }
    return 'Reserve not set';
  }
  
  /// Get starting bid amount
  String get startingBidAmount {
    final startingBid = _lotDetails.value?.data?.auction?.bidAmount;
    if (startingBid != null && startingBid.isNotEmpty) {
      return formatBidAmount(startingBid);
    }
    return 'Starting bid not set';
  }
  
  /// Get auction end time
  DateTime? get auctionEndTime {
    final endTime = _lotDetails.value?.data?.auction?.endTime;
    if (endTime != null) {
      return endTime;
    }
    return null;
  }

  /// Get current end time for debugging
  String get currentEndTimeDebug {
    final endTime = _lotDetails.value?.data?.auction?.endTime;
    if (endTime != null) {
      return 'End Time: $endTime (${endTime.toIso8601String()})';
    }
    return 'End Time: Not available';
  }

  /// Get timer status for debugging
  String get timerStatusDebug {
    final endTime = _lotDetails.value?.data?.auction?.endTime;
    final isTimerRunning = _countdownTimer != null;
    final currentTimeRemaining = _timeRemaining.value;
    
    return 'Timer Status:\n'
           'End Time: ${endTime ?? "Not available"}\n'
           'Timer Running: $isTimerRunning\n'
           'Current Display: $currentTimeRemaining\n'
           'Countdown Active: ${_countdownTimer != null}';
  }

  /// Force start timer (useful for debugging)
  void forceStartTimer() {
    try {
      final auction = _lotDetails.value?.data?.auction;
      if (auction?.endTime != null) {
        _updateTimeRemaining(auction!.endTime!);
        update();
      } else {
                 debugPrint('Cannot force start timer: no end time available');
      }
    } catch (e) {
             debugPrint('Error force starting timer: $e');
    }
  }
  
  /// Manually update timer display (useful for debugging)
  void updateTimerDisplay() {
    try {
      final auction = _lotDetails.value?.data?.auction;
      if (auction?.endTime != null) {
        _updateTimeRemaining(auction!.endTime!);
        update();
      } else {
                 debugPrint('Cannot update timer display: no end time available');
      }
    } catch (e) {
             debugPrint('Error updating timer display: $e');
    }
  }

  /// Get formatted time units for timer display
  Map<String, String> get formattedTimeUnits {
    final timeRemaining = _timeRemaining.value;
    String days = '00';
    String hours = '00';
    String minutes = '00';
    String seconds = '00';
    
    if (timeRemaining.isNotEmpty && 
        timeRemaining != 'Auction ended' && 
        timeRemaining != 'End time not set' && 
        timeRemaining != 'Time unavailable') {
      
      // Parse the time remaining string (e.g., "2d 5h 30m 15s" or "1h 45m 30s")
      final parts = timeRemaining.split(' ');
      for (int i = 0; i < parts.length; i++) {
        final part = parts[i];
        if (part.endsWith('d')) {
          days = part.replaceAll('d', '');
        } else if (part.endsWith('h')) {
          hours = part.replaceAll('h', '');
        } else if (part.endsWith('m')) {
          minutes = part.replaceAll('m', '');
        } else if (part.endsWith('s')) {
          seconds = part.replaceAll('s', '');
        }
      }
    }
    
    return {
      'days': days,
      'hours': hours,
      'minutes': minutes,
      'seconds': seconds,
    };
  }
  
  /// Get auction start time
  DateTime? get auctionStartTime {
    final startTime = _lotDetails.value?.data?.auction?.startTime;
    if (startTime != null) {
      return startTime;
    }
    return null;
  }
  
  /// Get auction status
  String get auctionStatusText {
    final status = _lotDetails.value?.data?.auction?.status;
    if (status != null && status.isNotEmpty) {
      return status.toUpperCase();
    }
    return 'UNKNOWN';
  }
  
  /// Get highest bidder information
  String get highestBidder {
    final highestBidderData = _lotDetails.value?.data?.auction?.highestBidder;
    if (highestBidderData != null && highestBidderData.isNotEmpty) {
      return highestBidderData;
    }
    return 'No bids yet';
  }
  
  /// Get current bid information
  Map<String, dynamic>? get currentBidInfo {
    return _lotDetails.value?.data?.auction?.currentBidData?.toJson();
  }
  
  /// Get lot assay (detailed description)
  String get lotAssay {
    final assay = _lotDetails.value?.data?.auction?.lotAssay;
    if (assay != null && assay.isNotEmpty) {
      return assay;
    }
    return 'No description available';
  }
  
  /// Get biography information
  String get biography {
    final bio = _lotDetails.value?.data?.auction?.biography;
    if (bio != null && bio.isNotEmpty) {
      return bio;
    }
    return 'No biography available';
  }
  
  /// Get conditional report URL
  String get conditionalReportUrl {
    final report = _lotDetails.value?.data?.auction?.conditionalReportUrl;
    if (report != null && report.isNotEmpty) {
      return report;
    }
    return '';
  }
  
  /// Get user bid limit from API response
  String get userBidLimitFromApi {
    final limit = _lotDetails.value?.data?.userBidLimit;
    if (limit != null && limit.isNotEmpty) {
      return limit;
    }
    return '0';
  }
  
  /// Check if user can place bids
  bool get canUserBid {
    return _isUserRegistered.value && _isAuctionActive.value;
  }
  
  /// Get exchange rates from API response
  Map<String, dynamic>? get exchangeRates {
    final rates = _lotDetails.value?.data?.exchangeRates;
    if (rates != null) {
      // Convert ExchangeRates to Map<String, dynamic>
      return rates.toJson();
    }
    return null;
  }
  
  /// Get currency information
  String get currency {
    final auction = _lotDetails.value?.data?.auction;
    if (auction?.currency != null && auction!.currency!.isNotEmpty) {
      return auction.currency!;
    }
    return 'USD'; // Default currency
  }
  
  /// Get asset creator information
  Map<String, dynamic>? get assetCreator {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.assetCreator?.toJson();
  }
  
  /// Get asset creator name
  String get assetCreatorName {
    final creator = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.assetCreator;
    if (creator != null) {
      final firstName = creator.firstName ?? '';
      final lastName = creator.lastName ?? '';
      if (firstName.isNotEmpty || lastName.isNotEmpty) {
        return '$firstName $lastName'.trim();
      }
    }
    return 'Unknown Creator';
  }
  
  /// Get category information
  Map<String, dynamic>? get categoryInfo {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.categoryData?.toJson();
  }
  
  /// Get category name
  String get categoryName {
    final category = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.categoryData;
    if (category?.name != null && category!.name!.isNotEmpty) {
      return category.name!;
    }
    return 'Uncategorized';
  }
  
  /// Get favorite count
  String get favoriteCount {
    final count = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.favoriteCount;
    if (count != null && count.isNotEmpty) {
      return count;
    }
    return '0';
  }
  
  /// Get visit count
  int get visitCount {
    final count = _lotDetails.value?.data?.auction?.assetEdition?.viewCount;
    return count ?? 0;
  }
  
  /// Get scheduled end time
  DateTime? get scheduledEndTime {
    final scheduledTime = _lotDetails.value?.data?.auction?.scheduledEndTime;
    if (scheduledTime != null) {
      return scheduledTime;
    }
    return null;
  }
  
  /// Get auction phase
  int get auctionPhase {
    return _lotDetails.value?.data?.auction?.phase ?? 1;
  }
  
  /// Get auction SKU
  String get auctionSku {
    final sku = _lotDetails.value?.data?.auction?.sku;
    if (sku != null && sku.isNotEmpty) {
      return sku;
    }
    return 'No SKU';
  }
  
  /// Get auction type
  String get auctionType {
    final type = _lotDetails.value?.data?.auction?.type;
    if (type != null && type.isNotEmpty) {
      return type.toUpperCase();
    }
    return 'NORMAL';
  }
  
  /// Check if auction is highlighted
  bool get isHighlighted {
    return _lotDetails.value?.data?.auction?.isHighlight ?? false;
  }
  
  /// Get highlight order
  int? get highlightOrder {
    return _lotDetails.value?.data?.auction?.highlightOrder;
  }
  
  /// Get edition information
  Map<String, dynamic>? get editionInfo {
    return _lotDetails.value?.data?.auction?.assetEdition?.toJson();
  }
  
  /// Get edition number
  int get editionNumber {
    return _lotDetails.value?.data?.auction?.assetEdition?.edition ?? 1;
  }
  
  /// Get total edition count
  int get totalEditionCount {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.totalEditionCount ?? 1;
  }
  
  /// Get sold edition count
  int? get soldEditionCount {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.soldEditionCount;
  }
  
  /// Get resell price
  String get resellPrice {
    final price = _lotDetails.value?.data?.auction?.assetEdition?.resellPrice;
    if (price != null && price.isNotEmpty) {
      return formatBidAmount(price);
    }
    return 'Not for resale';
  }
  
  /// Check if item is for resale
  bool get isForResale {
    return _lotDetails.value?.data?.auction?.assetEdition?.isResell ?? false;
  }
  
  /// Get sale type
  String get saleType {
    final type = _lotDetails.value?.data?.auction?.assetEdition?.saleType;
    if (type != null && type.isNotEmpty) {
      return type.toUpperCase();
    }
    return 'AUCTION';
  }
  
  /// Get primary sale price
  String get primarySalePrice {
    final price = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.primarySalePrice;
    if (price != null && price.isNotEmpty) {
      return formatBidAmount(price);
    }
    return 'Price not set';
  }
  
  /// Get royalty percentage
  String get royaltyPercentage {
    final royalty = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.royaltyPercentage;
    if (royalty != null && royalty.isNotEmpty) {
      return '$royalty%';
    }
    return '0%';
  }
  
  /// Get import type
  String get importType {
    final type = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.importType;
    if (type != null && type.isNotEmpty) {
      return type.toUpperCase();
    }
    return 'MANUAL';
  }
  
  /// Get shipping description
  String? get shippingDescription {
    final description = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.fourthLine;
    return description;
  }
  
  /// Get sales description
  String? get salesDescription {
    final description = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.description;
    return description;
  }
  
  /// Check if item is bonded
  bool get isBonded {
    final bonded = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.sold;
    return bonded ?? false;
  }
  
  /// Get bond ID
  String? get bondId {
    final bondId = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.consignorId;
    return bondId?.toString();
  }
  
  /// Get import permit ID
  String? get importPermitId {
    final permitId = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.importType;
    return permitId;
  }
  
  /// Get image alt tag
  String? get imageAltTag {
    final altTag = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.name;
    return altTag;
  }
  
  /// Get SEO data
  Map<String, dynamic>? get seoData {
    final seo = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.seoData;
    if (seo != null) {
      // Convert SeoData to Map<String, dynamic>
      return seo.toJson();
    }
    return null;
  }
  
  /// Get asset dimensions
  Map<String, dynamic> get assetDimensions {
    final height = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.assetHeight;
    final width = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.assetWidth;
    final weight = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.assetWeight;
    
    return {
      'height': height,
      'width': width,
      'weight': weight,
    };
  }
  
  /// Get thumbnail URL
  String? get thumbnailUrl {
    final thumbnail = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.thumbnailUrl;
    return thumbnail;
  }
  
  /// Get IPFS image hash
  String get ipfsImageHash {
    final hash = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.ipfsImageHash;
    if (hash != null && hash.isNotEmpty) {
      return hash;
    }
    return '';
  }
  
  /// Get fourth line information (GST, etc.)
  String get fourthLineInfo {
    final fourthLine = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.fourthLine;
    if (fourthLine != null && fourthLine.isNotEmpty) {
      return fourthLine;
    }
    return '';
  }
  
  /// Get complication information
  String get complicationInfo {
    final complication = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.complication;
    if (complication != null && complication.isNotEmpty) {
      return complication;
    }
    return 'No complications';
  }
  
  /// Get buy type
  String get buyType {
    final buyType = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.buyType;
    if (buyType != null && buyType.isNotEmpty) {
      return buyType.toUpperCase();
    }
    return 'AUCTION';
  }
  
  /// Get ref name
  String get refName {
    final refName = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.refName;
    if (refName != null && refName.isNotEmpty) {
      return refName;
    }
    return 'Unknown';
  }
  
  /// Get servicing fee
  double get servicingFee {
    // This property doesn't exist in the model, return 0
    return 0.0;
  }
  
  /// Get unsold lot fee
  double get unsoldLotFee {
    // This property doesn't exist in the model, return 0
    return 0.0;
  }
  
  /// Get estimation fee
  double get estimationFee {
    // This property doesn't exist in the model, return 0
    return 0.0;
  }
  
  /// Check if item is in inventory
  bool get isInInventory {
    // This property doesn't exist in the model, return false
    return false;
  }
  
  /// Check if item is draft
  bool get isDraft {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.isDraft ?? false;
  }
  
  /// Get user asset edition information
  Map<String, dynamic>? get userAssetEdition {
    return _lotDetails.value?.data?.auction?.assetEdition?.userAssetEdition?.toJson();
  }
  
  /// Get user asset edition name
  String get userAssetEditionName {
    final userEdition = _lotDetails.value?.data?.auction?.assetEdition?.userAssetEdition;
    if (userEdition != null) {
      final firstName = userEdition.firstName ?? '';
      final lastName = userEdition.lastName ?? '';
      if (firstName.isNotEmpty || lastName.isNotEmpty) {
        return '$firstName $lastName'.trim();
      }
    }
    return 'Unknown User';
  }
  
  /// Get user asset edition username
  String get userAssetEditionUsername {
    final userEdition = _lotDetails.value?.data?.auction?.assetEdition?.userAssetEdition;
    if (userEdition?.userName != null && userEdition!.userName!.isNotEmpty) {
      return userEdition.userName!;
    }
    return 'Unknown';
  }
  
  /// Get current bid information in detail
  Map<String, dynamic>? get currentBidDetails {
    final currentBid = _lotDetails.value?.data?.auction?.currentBidData;
    if (currentBid != null) {
      return {
        'id': currentBid.id,
        'bidType': currentBid.bidType,
        'bidAmount': currentBid.bidAmount,
        'upperLimit': currentBid.upperLimit,
        'isActive': currentBid.isActive,
        'auctionId': currentBid.auctionId,
        'userId': currentBid.userId,
        'createdAt': currentBid.createdAt?.toIso8601String(),
        'updatedAt': currentBid.updatedAt?.toIso8601String(),
      };
    }
    return null;
  }
  
  /// Get current bid ID
  String get currentBidId {
    final bidId = _lotDetails.value?.data?.auction?.currentBidId;
    if (bidId != null && bidId.isNotEmpty) {
      return bidId;
    }
    return 'No bid';
    if (bidId != null && bidId.isNotEmpty) {
      return bidId.toUpperCase();
    }
    return 'UNKNOWN';
  }
  

  
  /// Get lot number from API response
  String get lotNumberFromApi {
    final lotNumber = _lotDetails.value?.data?.auction?.lotNumber;
    if (lotNumber != null && lotNumber.isNotEmpty) {
      return lotNumber;
    }
    return '';
  }
  
  /// Get edition ID
  String get editionId {
    final editionId = _lotDetails.value?.data?.auction?.editionId;
    if (editionId != null && editionId.isNotEmpty) {
      return editionId;
    }
    return '';
  }
  
  /// Get contractual description URL
  String get contractualDescriptionUrl {
    final url = _lotDetails.value?.data?.auction?.contractualDescriptionUrl;
    if (url != null && url.isNotEmpty) {
      return url;
    }
    return '';
  }
  
  /// Get non-contractual description URL
  String get nonContractualDescriptionUrl {
    final url = _lotDetails.value?.data?.auction?.nonContractualDescriptionUrl;
    if (url != null && url.isNotEmpty) {
      return url;
    }
    return '';
  }
  
  /// Get realized price
  String? get realizedPrice {
    // This property doesn't exist in the model, return null
    return null;
  }
  
  /// Get start bid price
  String get startBidPrice {
    final price = _lotDetails.value?.data?.auction?.startBidPrice;
    if (price != null && price.isNotEmpty) {
      return formatBidAmount(price);
    }
    return 'No start bid';
  }
  
  /// Get dynamic phase count
  int get dynamicPhaseCount {
    return _lotDetails.value?.data?.auction?.dynamicPhaseCount ?? 0;
  }
  
  /// Check if reserve price is shown
  bool get isReservePriceShown {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.isShowReservePrice ?? false;
  }
  
  /// Get currency ID
  int get currencyId {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.currencyId ?? 5; // Default to 5 (USD)
  }
  
  /// Get creator ID
  int get creatorId {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.creatorId ?? 1;
  }
  
  /// Get asset ID
  String get assetId {
    final assetId = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.id;
    if (assetId != null && assetId.isNotEmpty) {
      return assetId;
    }
    return '';
  }
  
  /// Get asset type
  String get assetType {
    final type = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.type;
    if (type != null && type.isNotEmpty) {
      return type.toUpperCase();
    }
    return 'BUY';
  }
  
  /// Get short description
  String get shortDescription {
    final shortDesc = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.shortDescription;
    if (shortDesc != null && shortDesc.isNotEmpty) {
      return shortDesc;
    }
    return '';
  }
  
  /// Get main asset type
  String get mainAssetType {
    final type = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.mainAssetType;
    if (type != null && type.isNotEmpty) {
      return type.toUpperCase();
    }
    return 'IMAGES';
  }
  
  /// Get collection ID
  String get collectionId {
    final collectionId = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.collectionId;
    if (collectionId != null && collectionId.isNotEmpty) {
      return collectionId;
    }
    return '';
  }
  
  /// Get attributes
  Map<String, dynamic>? get attributes {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.attributes;
  }
  
  /// Get IPFS image hash from assets data
  String get ipfsImageHashFromAssets {
    final hash = _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.ipfsImageHash;
    if (hash != null && hash.isNotEmpty) {
      return hash;
    }
    return '';
  }
  
  /// Get listing order
  int? get listingOrder {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.listingOrder;
  }
  
  /// Get consignor ID
  String? get consignorId {
    return _lotDetails.value?.data?.auction?.assetEdition?.assetsData?.consignorId;
  }
  
  /// Get asset status
  String? get assetStatus {
    final status = _lotDetails.value?.data?.auction?.assetEdition?.status;
    return status;
  }
  
  // ==================== DISPOSAL ====================
  
  @override
  void onClose() {
    _stopCountdownTimer();
    _productService.dispose();
    _auctionSocketService?.dispose();
    
    // Stop status polling
    stopStatusPolling();
    
    // Stop automatic status refresh
    if (_statusPollingTimer != null) {
      _statusPollingTimer!.cancel();
      _statusPollingTimer = null;
    }
    
    // Save current asset data before disposal
    if (_currentAssetKey.isNotEmpty) {
      _saveCurrentAssetData();
    }
    
    // Clear all asset data
    clearAllAssetData();
    
    super.onClose();
  }

  /// Manual refresh when WebSocket is not available
  Future<void> manualRefreshAuctionData() async {
    try {
      debugPrint('Manual refresh: Fetching latest auction data...');
      _isWebSocketLoading.value = true;
      _webSocketError.value = '';
      
      // Fetch latest data from API
      await _fetchLotDetails(
        _currentLotNumber.value,
        _getAuctionId(),
        '', // Empty string - API will use its own endTime
      );
      
      // Update time remaining if available
      if (lotDetails?.data?.auction?.endTime != null) {
        _updateTimeRemaining(lotDetails!.data!.auction!.endTime!);
      }
      
      _isWebSocketLoading.value = false;
      
      Get.snackbar(
        'Data Refreshed',
        'Latest auction information has been updated.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      
      update();
      
    } catch (e) {
      debugPrint('Manual refresh failed: $e');
      _isWebSocketLoading.value = false;
      _webSocketError.value = 'Failed to refresh data: $e';
      
      Get.snackbar(
        'Refresh Failed',
        'Could not update auction data. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      
      update();
    }
  }

  /// Check WebSocket connection status
  Future<Map<String, dynamic>> getWebSocketStatus() async {
    try {
      if (_auctionSocketService != null) {
        final authStatus = await _auctionSocketService!.getAuthenticationStatus();
        final isSupported = _auctionSocketService!.isWebSocketSupported;
        final isConnected = _auctionSocketService!.isConnected;
        
        return {
          'isWebSocketSupported': isSupported,
          'isConnected': isConnected,
          'isLoading': _isWebSocketLoading.value,
          'error': _webSocketError.value,
          'authenticationStatus': authStatus,
        };
      } else {
        return {
          'isWebSocketSupported': false,
          'isConnected': false,
          'isLoading': false,
          'error': 'WebSocket service not initialized',
          'authenticationStatus': null,
        };
      }
    } catch (e) {
      return {
        'isWebSocketSupported': false,
        'isConnected': false,
        'isLoading': false,
        'error': 'Error checking WebSocket status: $e',
        'authenticationStatus': null,
      };
    }
  }

  /// Check if WebSocket is available for the current user
  Future<bool> get canUseWebSocket async {
    final status = await getWebSocketStatus();
    return status['canUseWebSocket'] ?? false;
  }

  /// Get user-friendly WebSocket status message
  String get webSocketStatusMessage {
    if (_isWebSocketLoading.value) {
      return 'Connecting to real-time updates...';
    } else if (_isWebSocketConnected.value) {
      return 'Real-time updates active';
    } else if (_webSocketError.value.isNotEmpty) {
      if (_webSocketError.value.contains('require login')) {
        return 'Login required for real-time updates';
      } else {
        return 'Real-time updates unavailable';
      }
    } else {
      return 'Real-time updates not available';
    }
  }

  // ==================== BID MANAGEMENT ====================

  
  /// Selected bid amount text
  final RxString _selectedText = ''.obs;
  String get selectedText => _selectedText.value;
  
  /// Bid creation model
  final Rx<Map<String, dynamic>?> _createBidsModel = Rx<Map<String, dynamic>?>(null);
  Map<String, dynamic>? get createBidsModel => _createBidsModel.value;
  
  /// Set user registration status
  void setStatusValue(String status) {
    // Only set status if user is authenticated
    if (_isGloballyAuthenticated.value) {
      _statusValue.value = status;
      
      // If status is "Accepted", initialize bid increments WebSocket with /watch endpoint
      if (status == "Accepted") {
        printMyLog('User status changed to Accepted - initializing bid increments WebSocket with /watch endpoint');
        _initializeBidIncrementsWebSocket();
      }
      
      update();
    } else {
      debugPrint('Cannot set status value - user not authenticated');
    }
  }

  /// Initialize WebSocket for bid increments when user is approved
  void _initializeBidIncrementsWebSocket() {
    printMyLog('=== INITIALIZING BID INCREMENTS WEBSOCKET ===');
    
    // Only initialize if user is authenticated and has accepted status
    if (_isGloballyAuthenticated.value && _statusValue.value == "Accepted") {
      printMyLog('User is authenticated and approved - initializing bid increments WebSocket');
      
      String auctionId = _getId();
      if (auctionId.isNotEmpty) {
        // Dispose existing WebSocket service
        _auctionSocketService?.dispose();
        
        // Create new WebSocket service for bid increments
        _auctionSocketService = AuctionSocketServiceV1(
          auctionId: auctionId,
          apiUrl: baseUri,
          onAuctionDataReceived: _onAuctionDataReceived,
          onBidHistoryReceived: _onBidHistoryReceived,
          onError: _onWebSocketError,
          onConnected: _onWebSocketConnected,
          onDisconnected: _onWebSocketDisconnected,
        );
        
        // Initialize with new /watch endpoint for bid increments
        _auctionSocketService?.initializeForBidIncrements();
        
        printMyLog('Bid increments WebSocket initialized successfully');
      } else {
        printMyLog('Cannot initialize bid increments WebSocket - no auction ID available');
      }
    } else {
      printMyLog('User not authenticated or not approved - skipping bid increments WebSocket');
    }
  }
  
  /// Remove status value
  Future<void> removeStatusValue(String? id) async {
    try {
      // Clear status from SharedPreferences if needed
      final prefs = await SharedPreferences.getInstance();
      if (id != null) {
        await prefs.remove('status_$id');
      }
      _statusValue.value = '';
      update();
    } catch (e) {
      debugPrint('Error removing status value: $e');
    }
  }
  
  /// Place bid for auction
  Future<void> placeBid(BuildContext context, String auctionId) async {

    debugPrint('response placeBid:----->1');

    if (_selectedText.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Please select a bid amount first',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      debugPrint('response placeBid:----->2');
      return;
    }
    debugPrint('response placeBid:----->3');
    // Store context before async operations to avoid BuildContext across async gaps
    final currentContext = context;
    
    try {
      // Show loading dialog
      debugPrint('response placeBid:----->4');
      Get.dialog(
        const Center(
          child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ),
        ),
        barrierDismissible: false,
      );
      debugPrint('response placeBid:----->5');
      // Get authentication token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      debugPrint('response placeBid:----->6');
      if (token == null || token.isEmpty) {
        Get.back(); // Close loading dialog
        debugPrint('response placeBid:----->7');
        Get.snackbar(
          'Authentication Error',
          'Please login to place bids',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      debugPrint('response placeBid:----->8');
      // Make API call to place bid
      final response = await _productService.placeBid(
        auctionId: auctionId,
        lotNumber: _currentLotNumber.value,
        bidAmount: _selectedText.value,
        bidType: 'increment',
        token: token,
      );
      debugPrint('response placeBid:----->9');
      // Close loading dialog
      Get.back();

      debugPrint('response placeBid: ${response.toString()}');
      
      if (response != null && response['success'] == true) {
        debugPrint('response placeBid:----->10');
        // Store upper limit if available
        final upperLimit = response['data']?['upperLimit'];
        if (upperLimit != null) {
          await prefs.setString('upperLimit_$auctionId', upperLimit.toString());
        }
        
        // Clear selected bid
        _selectedText.value = '';
        
        // Show success message
        // Get.snackbar(
        //   'Success',
        //   response['message'] ?? 'Bid placed successfully',
        //   snackPosition: SnackPosition.BOTTOM,
        //   backgroundColor: Colors.green,
        //   colorText: Colors.white,
        //   duration: const Duration(seconds: 3),
        // );
        
        // Refresh auction data
        await refreshProductData();

      } else {
        // Handle error response
       // final errorMessage = response?['error']?['message'] ?? 'Failed to place bid';
        String errorMessage = 'Failed to place bid';

        if (response != null) {
          if (response['error'] is String) {
            errorMessage = response['error'];
          } else if (response['error'] is Map && response['error']['message'] != null) {
            errorMessage = response['error']['message'];
          }
        }
        
        if (errorMessage.contains("The current highest bid is with you")) {
          _showHighestBidDialog(currentContext);
        } else if (errorMessage.contains("Bid amount higher than the limit set for the user")) {
          _showBidLimitDialog(currentContext);
        } else {
          Get.snackbar(
            'Error',
            errorMessage,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
        
        // Clear selected bid on error
        _selectedText.value = '';
      }
      
    } catch (e) {
      if (e is DioException) {
        print("Error placing bid: ${e.response?.data}");
      }
      // Close loading dialog
      Get.back();
      
      debugPrint('Error placing bid: $e');
      Get.snackbar(
        'Error',
        'Failed to place bid. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      
      // Clear selected bid on error
      _selectedText.value = '';
    }
  }
  
  /// Show dialog for highest bid error
  void _showHighestBidDialog(BuildContext context) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Row with 'Auction Bid' and Close Icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Auction Bid',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Message Text
              const Center(
                child: Text(
                  'The current highest bid is with you,\n'
                  'you cannot bid against yourself.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Email Message
              const Center(
                child: Text(
                  'Submit your written bids at',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              const Center(
                child: Text(
                  'sales@futuregrail.com',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              
              // Close Button
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Get.back(),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  /// Show dialog for bid limit error
  void _showBidLimitDialog(BuildContext context) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Bid Limit Exceeded',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Message Text
              const Center(
                child: Text(
                  'Your bid amount exceeds the limit set for your account.\n'
                  'Please contact support for assistance.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              
              // Close Button
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Get.back(),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  

  
  /// Check if user can place bids
  bool get canPlaceBids {
    return _statusValue.value == "Accepted" && 
           _isAuctionActive.value && 
           !_isAuctionEnded.value;
  }
  
  /// Get button text based on status and authentication
  String get buttonText {
    // Check if user is authenticated
    if (!_isGloballyAuthenticated.value) {
      return StringFile.signIn;
    }
    
    // If authenticated, check registration status
    switch (_statusValue.value) {
      case "Pending":
        return "Pending Admin Approval";
      case "Accepted":
        return "Place Bid";
      case "Rejected":
        return "Rejected";
      default:
        // Check token expiration for registration status
        // Note: This is a synchronous getter, so we'll use a fallback approach
        // The actual token check will be done in handleButtonTap
        return StringFile.registerNow;
    }
  }

  /// Check if button should be enabled
  bool get isButtonEnabled {
    if (!_isGloballyAuthenticated.value) return true; // Sign in button is always enabled
    if (isButtonActionInProgress) return false; // Disable during actions
    
    switch (_statusValue.value) {
      case "Pending":
      case "Rejected":
        return false; // These states don't allow actions
      case "Accepted":
        return _isAuctionActive.value && !_isAuctionEnded.value; // Only active auctions allow bidding
      default:
        return true; // Registration is always allowed for authenticated users
    }
  }

  /// Get button accessibility description
  String get buttonAccessibilityDescription {
    if (!_isGloballyAuthenticated.value) {
      return "Tap to sign in to your account";
    }
    
    switch (_statusValue.value) {
      case "Pending":
        return "Registration is pending admin approval";
      case "Accepted":
        return _isAuctionActive.value && !_isAuctionEnded.value 
            ? "Tap to place a bid on this auction"
            : "Auction is not currently active";
      case "Rejected":
        return "Registration has been rejected by admin";
      default:
        return "Tap to register for this auction";
    }
  }
  
  /// Handle button tap based on status and authentication
   void handleButtonTap(BuildContext context, String id) async {
    //  SharedPreferences preferences = await SharedPreferences.getInstance();
    // String userID = preferences.getString("UserID") ?? '';
    // String token = preferences.getString("token") ?? '';
    // printMyLog("Token===$token");
    // printMyLog("UserID===$userID");
    // if (token!.isEmpty || userID.isEmpty || await homePageController.isTokenExpired()) {
    //   Get.toNamed(Pages.routeLoginPage);

    // } else {debugPrint("Button tapped for the second time");
    //   Get.toNamed(
    //     Pages.routeProductPageRegisterForm,
    //     arguments: {
    //       'eventId': widget.id,
    //       'determineButtonTextCallback': _determineButtonText,
    //     },


    // Validate auction ID
    if (id.isEmpty) {
      _showErrorSnackbar('Invalid Auction', 'Auction ID is required');
      return;
    }

    if (_isGloballyAuthenticated.value) {
      // User is authenticated, handle based on registration status
      await _handleAuthenticatedUserAction(context, id);
    } else {
      // User not authenticated, redirect to login
      _redirectToLogin();
    }
    // if (token.isEmpty || userID.isEmpty || await Get.put(HomePageController()).isTokenExpired()) {
    //  // User is authenticated, handle based on registration status
    //  _redirectToLogin();
    //  // await _handleAuthenticatedUserAction(context, id);
    // } else {
    //   // User not authenticated, redirect to login
    //   // _redirectToLogin();
    //    await _handleAuthenticatedUserAction(context, id);
    // }
  }

  /// Handle actions for authenticated users
  Future<void> _handleAuthenticatedUserAction(BuildContext context, String id) async {
    switch (_statusValue.value) {
      case "Accepted":
        _handleAcceptedUserAction(context, id);
        break;
      case "Pending":
        _showPendingMessage();
        break;
      case "Rejected":
        _showRejectedMessage();
        break;
      default:
        await _handleDefaultRegistration(context, id);
        break;
    }
  }

  /// Handle action for accepted users
  void _handleAcceptedUserAction(BuildContext context, String id) {
    if (_selectedText.value.isNotEmpty) {
      placeBid(context, id);
    } else {
      _showErrorSnackbar(
        'Bid Amount Required', 
        'Please select a bid amount before placing your bid'
      );
    }
  }

  /// Handle default registration flow
  Future<void> _handleDefaultRegistration(BuildContext context, String id) async {
    // Check token expiration before allowing registration
            final isTokenExpired = await this.checkTokenExpiration();
    if (isTokenExpired) {
      _redirectToLogin();
    } else {
      // Token valid, navigate to v1 registration screen
      _navigateToRegistrationForm(id);
    }
  }

  /// Show pending approval message
  void _showPendingMessage() {
    Get.snackbar(
      'Registration Pending',
      'Your registration is pending admin approval',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  /// Show rejected registration message
  void _showRejectedMessage() {
    Get.snackbar(
      'Registration Rejected',
      'Your registration has been rejected by admin',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  /// Show error snackbar
  void _showErrorSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  /// Redirect to login page
  void _redirectToLogin() {
    final loginController = Get.find<LoginControllerV1>();
    loginController.setPreviousRoute(Get.currentRoute);
    Get.toNamed(Pages.routeLoginPageV1);
    // Get.toNamed(Pages.routeLoginPage);
  }

  /// Navigate to registration form
  void _navigateToRegistrationForm(String id) {
    Get.toNamed(
      Pages.routeProductPageRegisterFormV1, 
      arguments: {'auctionId': id}
    );
  }
  

  
  // ==================== AUCTION STATUS UTILITIES ====================
  
  /// Get current bid amount for display
  String get currentBidAmountDisplay {
    // Prioritize WebSocket data for real-time updates
    if (_wsCurrentBid.value.isNotEmpty) {
      return formatBidAmount(_wsCurrentBid.value);
    }
    
    // Fallback to API data
    final currentBid = _lotDetails.value?.data?.auction?.currentBidData?.bidAmount;
    if (currentBid != null && currentBid.isNotEmpty) {
      return formatBidAmount(currentBid);
    }
    
    // Use starting bid if no current bid
    final startingBid = _lotDetails.value?.data?.auction?.bidAmount;
    return formatBidAmount(startingBid);
  }
  
  /// Get current max bid (upper limit) for display
  String get currentMaxBidDisplay {
    // Try to get from WebSocket data first
    if (_wsAuctionData.value != null && 
        _wsAuctionData.value!['currentBidData'] != null) {
      final upperLimit = _wsAuctionData.value!['currentBidData']['upperLimit'];
      if (upperLimit != null) {
        return formatBidAmount(upperLimit.toString());
      }
    }
    
    // Fallback to API data
    final upperLimit = _lotDetails.value?.data?.auction?.currentBidData?.upperLimit;
    if (upperLimit != null && upperLimit.isNotEmpty) {
      return formatBidAmount(upperLimit);
    }
    
    return '\$0';
  }
  
  /// Check if current user is the highest bidder
  bool get isCurrentUserHighestBidder {
    // This would need to be implemented based on user ID comparison
    // For now, return false as placeholder
    return false;
  }
  
  /// Get reserve status message
  String get reserveStatusMessage {
    final auction = _lotDetails.value?.data?.auction;
    if (auction == null) return 'Reserve status unavailable';
    
    final currentBid = double.tryParse(auction.currentBidData?.bidAmount ?? '0') ?? 0.0;
    final reservePrice = double.tryParse(auction.reservePrice ?? '0') ?? 0.0;
    
    if (reservePrice <= 0) {
      return 'No reserve price set';
    }
    
    if (currentBid >= reservePrice) {
      return 'Reserve met';
    } else {
      return 'Reserve not met';
    }
  }
  
  /// Get auction phase information
  String get auctionPhaseInfo {
    final auction = _lotDetails.value?.data?.auction;
    if (auction == null) return 'Phase information unavailable';
    
    final phase = auction.phase ?? 1;
    final dynamicPhaseCount = auction.dynamicPhaseCount ?? 1;
    
    if (phase == 6) {
      return 'Last Chance Phase';
    } else if (phase < dynamicPhaseCount) {
      return 'Phase $phase of $dynamicPhaseCount';
    } else {
      return 'Final Phase';
    }
  }
  
  /// Check if auction is in last chance phase
  bool get isLastChancePhase {
    final auction = _lotDetails.value?.data?.auction;
    if (auction == null) return false;
    
    final phase = auction.phase ?? 1;
    final dynamicPhaseCount = auction.dynamicPhaseCount ?? 1;
    
    return phase == 6 || phase == dynamicPhaseCount;
  }
  
  /// Get time remaining with phase context
  String get timeRemainingWithPhase {
    if (_isAuctionEnded.value) {
      return 'Auction ended';
    }
    
    if (isLastChancePhase) {
      return '${_timeRemaining.value} (Last Chance)';
    }
    
    return _timeRemaining.value;
  }
  

  
  /// Get user bid limit display
  String get userBidLimitDisplay {
    final limit = _lotDetails.value?.data?.userBidLimit;
    if (limit != null && limit.isNotEmpty) {
      return formatBidAmount(limit);
    }
    return 'No limit set';
  }
  
  /// Check if user has reached bid limit
  bool get hasReachedBidLimit {
    if (_selectedText.value.isEmpty) return false;
    
    final selectedAmount = double.tryParse(_selectedText.value) ?? 0.0;
    final userLimit = double.tryParse(_lotDetails.value?.data?.userBidLimit ?? '0') ?? 0.0;
    
    return userLimit > 0 && selectedAmount > userLimit;
  }
  
  /// Validate bid amount before submission
  String? validateBidAmount(String amount) {
    if (amount.isEmpty) {
      return 'Please enter a bid amount';
    }
    
    final bidAmount = double.tryParse(amount);
    if (bidAmount == null || bidAmount <= 0) {
      return 'Please enter a valid bid amount';
    }
    
    final currentBid = double.tryParse(_lotDetails.value?.data?.auction?.currentBidData?.bidAmount ?? '0') ?? 0.0;
    if (bidAmount <= currentBid) {
      return 'Bid amount must be higher than current bid';
    }
    
    final userLimit = double.tryParse(_lotDetails.value?.data?.userBidLimit ?? '0') ?? 0.0;
    if (userLimit > 0 && bidAmount > userLimit) {
      return 'Bid amount exceeds your limit';
    }
    
    return null; // No validation errors
  }
  
  /// Get auction status summary
  Map<String, dynamic> get auctionStatusSummary {
    return {
      'isActive': _isAuctionActive.value,
      'isEnded': _isAuctionEnded.value,
      'isReserveMet': _isReserveMet.value,
      'canPlaceBids': canPlaceBids,
      'userStatus': _statusValue.value,
      'timeRemaining': _timeRemaining.value,
      'currentBid': currentBidAmountDisplay,
      'reserveStatus': reserveStatusMessage,
      'phase': auctionPhaseInfo,
      'isLastChance': isLastChancePhase,
      'bidHistoryCount': bidHistoryCount,
      'userBidLimit': userBidLimitDisplay,
    };
  }

  // ==================== PUBLIC METHODS ====================
  
  /// Update global authentication state
  void updateGlobalAuthenticationState(bool isAuthenticated) {
    _isGloballyAuthenticated.value = isAuthenticated;
  }
  
  /// Public method to check authentication status
  Future<bool> checkAuthenticationStatus() async {
    return await _checkAuthenticationStatus();
  }
  
  /// Check if token is expired
  Future<bool> checkTokenExpiration() async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String? token = preferences.getString("token");
      
      // First check if we have a valid token
      if (token != null && token.isNotEmpty && token != "null" && token != "undefined") {
        // We have a valid token, check if it has an issue time
        String? tokenIssueTimeString = preferences.getString("tokenIssueTime");
        
        if (tokenIssueTimeString != null) {
          try {
            DateTime tokenIssueTime = DateTime.parse(tokenIssueTimeString);
            // Check if 24 hours have passed since the token was issued
            return DateTime.now().difference(tokenIssueTime).inHours >= 24;
          } catch (e) {
            // If we can't parse the issue time, but we have a valid token, assume it's not expired
            return false;
          }
        } else {
          // No issue time but we have a valid token - assume it's not expired
          return false;
        }
      }
      
      // No valid token found
      return true;
    } catch (e) {
      // If there's any error, assume token is expired
      return true;
    }
  }
  
  /// Refresh user registration status when authentication changes
  Future<void> _refreshUserRegistrationStatusOnAuthChange() async {
    try {
      if (_hasInitialized.value && _currentLotNumber.value.isNotEmpty) {
        final auctionId = _getAuctionId();
        
        if (auctionId.isNotEmpty) {
          await _fetchUserRegistrationStatus(auctionId);
          
          // Also update _statusValue to ensure button text is updated
          if (_userRegistrationStatus.value.isNotEmpty) {
            _statusValue.value = _userRegistrationStatus.value;
          } else {
            // If no status found but user is authenticated, they might have just registered
            // Set a default status to show the button
            _statusValue.value = 'Pending';
          }
          
          update(); // Trigger UI refresh
        }
      }
    } catch (e) {
      printMyLog('Error refreshing user registration status: $e');
    }
  }
  
  /// Clear user registration status when user logs out
  void _clearUserRegistrationStatus() {
    _statusValue.value = '';
    _isUserRegistered.value = false;
    _userBidLimit.value = '';
    
    // Also clear all product data and reset state to prevent issues
    _clearAllProductDataOnLogout();
    
    update(); // Trigger UI refresh
  }
  
  /// Clear all product data when user logs out
  void _clearAllProductDataOnLogout() {
    printMyLog('=== CLEARING ALL PRODUCT DATA ON LOGOUT ===');
    
    // Dispose WebSocket connection
    _auctionSocketService?.dispose();
    _auctionSocketService = null;
    
    // Clear lot details
    _lotDetails.value = null;
    
    // Clear WebSocket data
    _wsAuctionData.value = null;
    _wsBidHistory.value = null;
    
    // Reset initialization flags
    _hasInitialized.value = false;
    _isInitializing.value = false;
    
    // Stop timers
    _stopCountdownTimer();
    stopStatusPolling();
    
    // Clear selected bid
    _selectedText.value = '';
    
    // Clear current asset key so new navigation works properly
    _currentAssetKey = '';
    
    // Clear asset data cache
    _assetData.clear();
    
    // Clear auction controller cache if it exists
    try {
      if (Get.isRegistered<AuctionControllerV1>()) {
        final auctionController = Get.find<AuctionControllerV1>();
        auctionController.clearCacheAndRefresh();
        printMyLog('Auction controller cache cleared');
      }
    } catch (e) {
      printMyLog('Could not clear auction controller cache: $e');
    }
    
    printMyLog('Product data cleared on logout - ready for fresh start');
  }
  
  // ==================== REGISTRATION FORM PROPERTIES ====================
  
  // Text Controllers
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController anticipatedBidAmountController = TextEditingController();
  final TextEditingController billingAddressController = TextEditingController();
  

  
  // Form State
  final RxBool selectedBox = false.obs;
  final RxBool showErrorMessage = false.obs;
  final RxString selectedValue = ''.obs;
  final RxString selectedCompanyId = ''.obs;
  final RxBool sameAsShippingAddress = false.obs;
  
  // ==================== REGISTRATION FORM CONTROLLER ====================
  // Registration form specific variables
  final List<RxBool> selectedTypeListIndex = [];
  final List<String> selectTypeList = [StringFile.individual, StringFile.company];
  final RxBool showSecondTextField = false.obs;
  final RxBool isFormInitialized = false.obs;
  
  String? eventId;
  Timer? _timer;

  // Initialize type selection
  void initializeTypeSelection() {
    selectedTypeListIndex.clear();
    for (int i = 0; i < selectTypeList.length; i++) {
      selectedTypeListIndex.add((i == 0).obs); // Set 0th index to true by default
    }
  }

  // Get arguments - Updated to work with constructor parameters instead of Get.arguments
  void getArguments() {
   // printMyLog("V1 Controller - getArguments() called");
    
    // Since this screen uses constructor parameters instead of Get.arguments,
    // we need to handle the values that are already set by the V1 product screen
    // and also try to get any missing values from other sources
    
  //  printMyLog("V1 Controller - Current eventId: $eventId");
 //   printMyLog("V1 Controller - Current currentLotNumber: ${_currentLotNumber.value}");
    
    // If eventId is not set, try to get it from the current auction context
    if (eventId == null || eventId!.isEmpty) {
    //  printMyLog("V1 Controller - eventId is empty, trying to get from auction context");
      final currentAuctionId = _getAuctionId();
      if (currentAuctionId != null && currentAuctionId.isNotEmpty) {
        eventId = currentAuctionId;
     //   printMyLog("V1 Controller - Event ID set from current auction context: $eventId");
      } else {
     //   printMyLog("V1 Controller - Could not get eventId from auction context");
      }
    }
    
    // If currentLotNumber is not set, try to get it from lot details
    if (_currentLotNumber.value.isEmpty) {
 //     printMyLog("V1 Controller - currentLotNumber is empty, trying to get from lot details");
      final lotDetails = _lotDetails.value;
      if (lotDetails?.data?.auction?.lotNumber != null) {
        _currentLotNumber.value = lotDetails!.data!.auction!.lotNumber!;
     //   printMyLog("V1 Controller - Current lot number set from lot details: ${_currentLotNumber.value}");
      } else {
     //   printMyLog("V1 Controller - Could not get currentLotNumber from lot details");
      }
    }
    
    // Log final values
  //  printMyLog("V1 Controller - Final eventId: $eventId");
   // printMyLog("V1 Controller - Final currentLotNumber: ${_currentLotNumber.value}");
    
    // Note: determineButtonTextCallback is not available when using constructor parameters
    // This would need to be handled differently if needed
    
  //  printMyLog("V1 Controller - getArguments() completed");
  }

  // Start animating
  void startAnimating(ScrollController scrollController) {
    if (scrollController.hasClients) {
      scrollController.jumpTo(10);
    }
  }

  // Initialize state
  Future<void> initializeState() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    // Any async operations can be added here
  }

  // Get selected text
  String getSelectedText() {
    for (int i = 0; i < selectedTypeListIndex.length; i++) {
      if (selectedTypeListIndex[i].value) {
        return selectTypeList[i];
      }
    }
    return '';
  }

  // On type changed
  void onTypeChanged(int index) {
    for (int i = 0; i < selectedTypeListIndex.length; i++) {
      selectedTypeListIndex[i].value = (i == index);
    }
    
    // Show company dropdown only if Company is selected
    showSecondTextField.value = selectTypeList[index] == StringFile.company;
    
    // Clear company selection when type changes
    if (!showSecondTextField.value) {
      selectedValue.value = '';
      selectedCompanyId.value = '';
    }
  }

  // Initialize registration form
  void initializeRegistrationForm() {
 //   printMyLog("V1 Controller - initializeRegistrationForm() called");
 //   printMyLog("V1 Controller - eventId before getArguments: $eventId");
    
    initializeTypeSelection();
    getArguments();
    
  //  printMyLog("V1 Controller - eventId after getArguments: $eventId");
    
    initializeState();
    _fetchUserDataFromLogin();
    // Also try to fetch address from profile data
    _fetchUserAddressFromProfile();
    
    // Initialize status from SharedPreferences and fetch from server if needed
    if (eventId != null && eventId!.isNotEmpty) {
    //  printMyLog("V1 Controller - Initializing registration status for eventId: $eventId");
      initializeStatusFromSharedPreferences();
    } else {
   //   printMyLog("V1 Controller - No eventId available for registration status check");
    }
  }

  // Fetch user data from login (SharedPreferences)
  Future<void> _fetchUserDataFromLogin() async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      
      // Fetch username and email from login data
      String? userName = preferences.getString("userName");
      String? email = preferences.getString("email");
      String? shippingAddress = preferences.getString("shippingAddress");
      
      if (userName != null && userName.isNotEmpty) {
        userNameController.text = userName;
      }
      
      if (email != null && email.isNotEmpty) {
        emailController.text = email;
      }
      
      // Store shipping address for later use
      if (shippingAddress != null && shippingAddress.isNotEmpty) {
        // You can store this in a variable or use it directly
        printMyLog("Shipping address fetched: $shippingAddress");
      }
      
    } catch (e) {
      printMyLog("Error fetching user data: $e");
    }
  }

  // Fetch user address from profile data
  Future<void> _fetchUserAddressFromProfile() async {
    try {
      if (Get.isRegistered<MyProfileController>()) {
        final myProfileController = Get.find<MyProfileController>();
        // Wait a bit for profile data to load
        await Future.delayed(const Duration(milliseconds: 500));
        
        final profileData = myProfileController.profileModel.value.data;
        if (profileData?.addresses != null && profileData!.addresses!.isNotEmpty) {
          // Get the first address (usually the primary address)
          final address = profileData.addresses!.first;
          final fullAddress = _buildFullAddress(address);
          
          if (fullAddress.isNotEmpty) {
            printMyLog("User address fetched from profile: $fullAddress");
            // Store this address in SharedPreferences for later use
            SharedPreferences preferences = await SharedPreferences.getInstance();
            await preferences.setString("shippingAddress", fullAddress);
            printMyLog("User address stored in SharedPreferences");
          }
        }
      }
    } catch (e) {
      printMyLog("Error fetching user address from profile: $e");
    }
  }

  // Populate billing address from shipping address
  void populateBillingAddressFromShipping() async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String? shippingAddress = preferences.getString("shippingAddress");
      
      if (shippingAddress != null && shippingAddress.isNotEmpty) {
        billingAddressController.text = shippingAddress;
        printMyLog("Billing address populated from shipping address: $shippingAddress");
      } else {
        // If no shipping address found in preferences, try to get it from profile data
        // This would require calling the profile API or using stored profile data
        printMyLog("No shipping address found in preferences, trying profile data");
        
        // Try to get address from profile if available
        if (Get.isRegistered<MyProfileController>()) {
          final myProfileController = Get.find<MyProfileController>();
          final profileData = myProfileController.profileModel.value.data;
          if (profileData?.addresses != null && profileData!.addresses!.isNotEmpty) {
            final address = profileData.addresses!.first;
            final fullAddress = _buildFullAddress(address);
            if (fullAddress.isNotEmpty) {
              billingAddressController.text = fullAddress;
              printMyLog("Billing address populated from profile: $fullAddress");
            } else {
              printMyLog("No valid address found in profile data");
            }
          } else {
            printMyLog("No address found in profile data");
          }
        }
      }
    } catch (e) {
      printMyLog("Error populating billing address: $e");
    }
  }

  // Clear registration form
  void clearRegistrationForm() {
    anticipatedBidAmountController.clear();
    billingAddressController.clear();
    selectedValue.value = '';
    selectedCompanyId.value = '';
    selectedBox.value = false;
    sameAsShippingAddress.value = false;
    showErrorMessage.value = false;
    isFormInitialized.value = false;
    

  }

  // Reset billing address checkbox and field
  void resetBillingAddress() {
    sameAsShippingAddress.value = false;
    billingAddressController.clear();
  }



  // Dispose registration form
  void disposeRegistrationForm() {
    _timer?.cancel();
    

  }
  
  // ==================== REGISTRATION API METHODS ====================
    /// Registration API call for auction registration
  Future<dynamic> registrationApiCall(String? lockAmount, String? type, String? eventId, String? companyId, BuildContext context) async {
    printMyLog("=== REGISTRATION API CALL START ===");
    printMyLog("Parameters received:");
    printMyLog("  lockAmount: '$lockAmount'");
    printMyLog("  type: '$type'");
    printMyLog("  eventId: '$eventId'");
    printMyLog("  companyId: '$companyId'");
    
    // Validate required parameters
    if (lockAmount == null || lockAmount.trim().isEmpty) {
      printMyLog("ERROR: Bid amount is empty or null");
      Get.snackbar(
        "Error",
        "Bid amount is required",
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: Colors.black,
        backgroundColor: Colors.white,
      );
      return false;
    }
    
    if (type == null || type.trim().isEmpty) {
      printMyLog("ERROR: Type is empty or null");
      Get.snackbar(
        "Error",
        "Type is required",
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: Colors.black,
        backgroundColor: Colors.white,
      );
      return false;
    }
    
    if (eventId == null || eventId.trim().isEmpty) {
      printMyLog("ERROR: Event ID is empty or null");
      Get.snackbar(
        "Error",
        "Event ID is required",
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: Colors.black,
        backgroundColor: Colors.white,
      );
      return false;
    }
    
    printMyLog("Parameter validation passed");


    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String? token = preferences.getString("token");

      if (token == null || token.isEmpty) {
        printMyLog("ERROR: Authentication token not found. Please login again.");
        Get.snackbar(
          "Error",
          "Authentication token not found. Please login again.",
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          colorText: Colors.black,
          backgroundColor: Colors.white,
        );
        return false;
      }

      // Create the base request body with trimmed values
      Map<String, String> requestBody = {
        "lockAmount": lockAmount.trim(), // Use trimmed value
        "type": type.trim()
      };

      // Conditionally add companyId if the selected type is "Company"
      if (type.trim() == "Company") {
        if (companyId == null || companyId.trim().isEmpty) {
          printMyLog("ERROR: Company ID is required for company type");
          Get.snackbar(
            "Error",
            "Company ID is required for company type",
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            colorText: Colors.black,
            backgroundColor: Colors.white,
          );
          return false;
        }
        requestBody["companyId"] = companyId.trim();
      }
      
      printMyLog("Request body created: $requestBody");
      printMyLog("Token: ${token.substring(0, 10)}..."); // Log first 10 chars for debugging

      // Ensure product service is initialized
      if (_productService == null) {
        printMyLog("ERROR: Product service is null, initializing...");
        _initializeDependencies();
      }
      
      printMyLog("Product service check - Service is null: ${_productService == null}");

      // Verify service has required methods
      try {
        // Test if the service is working by checking if it has the required method
        if (!_productService.runtimeType.toString().contains('ProductService')) {
          printMyLog("ERROR: Product service type mismatch: ${_productService.runtimeType}");
          _initializeDependencies();
        }
      } catch (e) {
        printMyLog("ERROR: Product service validation failed: $e");
        _initializeDependencies();
      }
      
      printMyLog("Product service validation completed");

      // Test service connection
      printMyLog("Testing service connection...");
      final isServiceWorking = await _productService.testConnection();
      if (!isServiceWorking) {
        printMyLog("ERROR: Service connection test failed");
        Get.snackbar(
          "Error",
          "Service unavailable. Please check your connection and try again.",
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          colorText: Colors.black,
          backgroundColor: Colors.white,
        );
        return false;
      }
      printMyLog("Service connection test passed");

      // Make the API call using the product service
      printMyLog("Making API call to registerForAuction...");
      final response = await _productService.registerForAuction(
        eventId: eventId,
        lockAmount: lockAmount.trim(),
        type: type.trim(),
        companyId: companyId?.trim(),
        token: token,
      );

      printMyLog("Registration API response received");
      printMyLog("Response value: $response");
      printMyLog("Response type: ${response.runtimeType}");

      // If service returns null (which shouldn't happen), treat as failure
      if (response == null) {
        printMyLog("ERROR: Product service returned null response");
        Get.snackbar(
          "Error",
          "Service unavailable. Please try again later.",
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          colorText: Colors.black,
          backgroundColor: Colors.white,
        );
        return false;
      }

      printMyLog("Processing response...");
      
      if (response == true) {
        printMyLog("SUCCESS: Registration successful, setting status to Pending");
        // Success - Set status to Pending for immediate UI update
        _statusValue.value = 'Pending';
        _isUserRegistered.value = true;
        
        // Execute callback if available
        if (determineButtonTextCallback != null) {
          printMyLog("Executing button text callback...");
          determineButtonTextCallback!();
        }
        
        // Store the Pending status in SharedPreferences to persist it
        try {
          SharedPreferences preferences = await SharedPreferences.getInstance();
          await preferences.setString('status_$eventId', 'Pending');
          printMyLog("Pending status stored in SharedPreferences");
        } catch (e) {
          printMyLog("Error storing Pending status: $e");
        }
        
        // Trigger UI update
        update();
        
        printMyLog("Returning true for successful registration");
        return true;
      } else if (response == 'ALREADY_REGISTERED') {
        printMyLog("INFO: User already registered for auction: $eventId");
        // User is already registered for this auction
        
        // Don't refresh status immediately - let the existing status remain
        // The status will be refreshed when the user navigates back or manually refreshes
        
        printMyLog("Returning 'ALREADY_REGISTERED'");
        return 'ALREADY_REGISTERED';
      } else {
        printMyLog("ERROR: Registration failed - API returned: $response");
        // Error - API call failed
        Get.snackbar(
          "Error",
          "Failed to submit registration. Please check your connection and try again.",
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          colorText: Colors.black,
          backgroundColor: Colors.white,
        );
        printMyLog("Returning false for failed registration");
        return false;
      }
    } catch (e) {
      printMyLog("=== EXCEPTION IN REGISTRATION API CALL ===");
      printMyLog("Exception: $e");
      printMyLog("Exception type: ${e.runtimeType}");
      printMyLog("Stack trace: ${StackTrace.current}");
      
      Get.snackbar(
        "Error",
        "An unexpected error occurred. Please try again.",
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: Colors.black,
        backgroundColor: Colors.white,
      );
      
      printMyLog("Returning false due to exception");
      return false;
    }
    
    printMyLog("=== REGISTRATION API CALL END ===");
  }

  // Get current user address for display or manual population
  String? getCurrentUserAddress() {
    try {
      if (Get.isRegistered<MyProfileController>()) {
        final myProfileController = Get.find<MyProfileController>();
        final profileData = myProfileController.profileModel.value.data;
        if (profileData?.addresses != null && profileData!.addresses!.isNotEmpty) {
          final address = profileData.addresses!.first;
          return _buildFullAddress(address);
        }
      }
      return null;
    } catch (e) {
      printMyLog("Error getting current user address: $e");
      return null;
    }
  }
  
  // Helper method to build full address from address components
  String _buildFullAddress(Addresses address) {
    final List<String> addressParts = [];
    
    if (address.buildingName != null && address.buildingName!.isNotEmpty) {
      addressParts.add(address.buildingName!);
    }
    
    if (address.addressLine2 != null && address.addressLine2!.isNotEmpty) {
      addressParts.add(address.addressLine2!);
    }
    
    if (address.country != null && address.country!.isNotEmpty) {
      addressParts.add(address.country!);
    }
    
    return addressParts.join(', ');
  }
   RxString statusValue2Rx = ''.obs;
  // ==================== AUCTION REGISTRATION METHODS ====================
  /// Get auction registration status
  Future<void> getAuctionRegistration(String? id) async {
    if (id == null) return;
    
    try {
    //  printMyLog('V1 Controller - getAuctionRegistration called for id: $id');
      
      // Check authentication first
      if (!_isGloballyAuthenticated.value) {
     //   printMyLog('V1 Controller - User not authenticated, cannot fetch registration');
        return;
      }
      
      // Check token from SharedPreferences
      SharedPreferences preferences = await SharedPreferences.getInstance();
      final token = preferences.getString("token");
      
      if (token == null || token.isEmpty) {
     //   printMyLog('V1 Controller - No token found in SharedPreferences, cannot fetch registration');
        _isGloballyAuthenticated.value = false;
        return;
      }
      
   //   printMyLog('V1 Controller - Token found in SharedPreferences, length: ${token.length}');
      
      // Also check GetStorage (used by ProductService)
      try {
        final getStorage = GetStorage();
        final getStorageToken = getStorage.read<String>('token');
   //     printMyLog('V1 Controller - Token in GetStorage: ${getStorageToken != null ? '${getStorageToken.substring(0, 10)}...' : 'null'}');
        
        if (getStorageToken == null || getStorageToken.isEmpty) {
     //     printMyLog('V1 Controller - WARNING: Token not found in GetStorage, ProductService interceptor will fail');
          // Try to sync the token
          getStorage.write('token', token);
     //     printMyLog('V1 Controller - Token synced to GetStorage');
        }
      } catch (e) {
      //  printMyLog('V1 Controller - Error checking GetStorage: $e');
      }
      
     // printMyLog('V1 Controller - Making API call to get auction registration...');
  //    printMyLog('V1 Controller - About to call _productService.getAuctionRegistration($id)');
      
      // Add timeout to prevent hanging
      final response = await _productService.getAuctionRegistration(id).timeout(
        Duration(seconds: 10),
        onTimeout: () {
        //  printMyLog('V1 Controller - API call TIMEOUT after 10 seconds');
          throw TimeoutException('API call timed out after 10 seconds');
        },
      );
      
    //  printMyLog('V1 Controller - API call completed successfully');
    //  printMyLog('V1 Controller - API response received: $response');
      
      if (response != null) {
      //  printMyLog('V1 Controller - Response received, checking structure...');
      //  printMyLog('V1 Controller - Response keys: ${response.keys.toList()}');
        
        String? status;
        
        // Try different possible response structures
        if (response['data'] != null && response['data']['status'] != null) {
          // Standard structure: { "data": { "status": "..." } }
          status = response['data']['status'];
          // if (status != null) {
          //   statusValue2Rx.value = status;
          // }
          printMyLog('V1 Controller - Status found in data.status: $status');
        } else if (response['status'] != null) {
          // Direct structure: { "status": "..." }
          status = response['status'];
          // if (status != null) {
          //   statusValue2Rx.value = status;
          // }
          printMyLog('V1 Controller - Status found directly in response: $status');
        } else if (response['data'] != null && response['data'] is String) {
          // String data structure: { "data": "..." }
          status = response['data'];
          // if (status != null) {
          //   statusValue2Rx.value = status;
          // }
          printMyLog('V1 Controller - Status found in data as string: $status');
        } else {
       //   printMyLog('V1 Controller - Could not find status in response structure');
       //   printMyLog('V1 Controller - Response data section: ${response['data']}');
       //   printMyLog('V1 Controller - Response status field: ${response['status']}');
        }
        
        if (status != null && status.isNotEmpty) {
        //  printMyLog('V1 Controller - Status extracted: $status');
          
          // Only update if status has changed (prevents flickering)
          if (_statusValue.value != status) {
          // Store in SharedPreferences (like original logic)
          await preferences.setString('status_$id', status);
          String storedStatus = preferences.getString('status_$id') ?? '';
       //   printMyLog('V1 Controller - Stored status in SharedPreferences: $storedStatus');
          
          // Update reactive variable (like original logic)
          _statusValue.value = status;
      //    printMyLog('V1 Controller - _statusValue updated to: $status');
          
          // Force UI update (like original logic)
          update();
      //    printMyLog('V1 Controller - UI update triggered after status change');
       //   printMyLog('V1 Controller - Registration status updated successfully');
          } else {
            printMyLog('V1 Controller - Status unchanged ($status), skipping update to prevent flickering');
          }
        } else {
       //   printMyLog('V1 Controller - Status is null or empty, setting to "Not Registered"');
          _statusValue.value = 'Not Registered';
          await preferences.setString('status_$id', 'Not Registered');
          update();
        }
      } else {
      //  printMyLog('V1 Controller - Failed to load auction registration data - response is null or invalid');
      //  printMyLog('V1 Controller - Response: $response');
      }
    } catch (e) {
    //  printMyLog('V1 Controller - Error in getAuctionRegistration: $e');
   //   printMyLog('V1 Controller - Error type: ${e.runtimeType}');
      if (e is DioException) {
     //   printMyLog('V1 Controller - DioException type: ${e.type}');
     //   printMyLog('V1 Controller - DioException message: ${e.message}');
     //   printMyLog('V1 Controller - DioException response: ${e.response?.data}');
        
        // Handle 404 errors gracefully - fall back to cached status
        if (e.response?.statusCode == 404) {
          printMyLog('V1 Controller - 404 error - registration not found, falling back to cached status');
          
          // Try to get cached status from SharedPreferences
          SharedPreferences preferences = await SharedPreferences.getInstance();
          String cachedStatus = preferences.getString('status_$id') ?? '';
          
          if (cachedStatus.isNotEmpty) {
            printMyLog('V1 Controller - Using cached status: $cachedStatus');
            _statusValue.value = cachedStatus;
            update();
          } else {
            printMyLog('V1 Controller - No cached status found, keeping current status');
          }
        }
      }
    }
  }

  /// Check if user is already registered for a specific auction (for new registrations)
  Future<bool> isUserAlreadyRegistered(String? auctionId) async {
    if (auctionId == null || auctionId.isEmpty) return false;
    
    try {
    //  printMyLog('V1 Controller - Checking if user already registered for auction: $auctionId');
      
      // First check SharedPreferences for cached status (like original logic)
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String cachedStatus = preferences.getString('status_$auctionId') ?? '';
      
      if (cachedStatus.isNotEmpty) {
    //    printMyLog('V1 Controller - Found cached status: $cachedStatus');
        return cachedStatus != 'Not Registered' && cachedStatus != '';
      }
      
      // If no cached status, check with server
    //  printMyLog('V1 Controller - No cached status, checking with server');
      final response = await _productService.getAuctionRegistration(auctionId);
      
      if (response != null) {
     //   printMyLog('V1 Controller - Full server response: $response');
     //   printMyLog('V1 Controller - Response keys: ${response.keys.toList()}');
        
        String? status;
        
        // Try different possible response structures
        if (response['data'] != null && response['data']['status'] != null) {
          // Standard structure: { "data": { "status": "..." } }
          status = response['data']['status'];
      //    printMyLog('V1 Controller - Status found in data.status: $status');
        } else if (response['status'] != null) {
          // Direct structure: { "status": "..." }
          status = response['status'];
      //    printMyLog('V1 Controller - Status found directly in response: $status');
        } else if (response['data'] != null && response['data'] is String) {
          // String data structure: { "data": "..." }
          status = response['data'];
     //     printMyLog('V1 Controller - Status found in data as string: $status');
        } else {
      //    printMyLog('V1 Controller - Could not find status in response structure');
      //    printMyLog('V1 Controller - Response data section: ${response['data']}');
      //    printMyLog('V1 Controller - Response status field: ${response['status']}');
        }
        
        if (status != null && status.isNotEmpty) {
      //    printMyLog('V1 Controller - Status extracted: $status');
          
          // Store the status
          await preferences.setString('status_$auctionId', status);
          
          // Return true if user is already registered
          return status != 'Not Registered' && status != '';
        } else {
          printMyLog('V1 Controller - Status is null or empty');
          return false;
        }
      }
      
      return false;
    } catch (e) {
      printMyLog('V1 Controller - Error checking registration status: $e');
      return false;
    }
  }

  /// Read status from SharedPreferences (like original logic)
  Future<String> getStatusFromSharedPreferences(String? auctionId) async {
    if (auctionId == null || auctionId.isEmpty) return '';
    
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String status = preferences.getString('status_$auctionId') ?? '';
              debugPrint('V1 Controller - Read status from SharedPreferences: $status for auction: $auctionId');
      return status;
    } catch (e) {
              debugPrint('V1 Controller - Error reading status from SharedPreferences: $e');
      return '';
    }
  }

  /// Check if button action is in progress
  bool get isButtonActionInProgress {
    return _isLoading.value || _isPlacingBid.value || _isRegistering.value;
  }

  /// Debug method to check all SharedPreferences keys and values
  Future<void> debugSharedPreferences() async {
    try {
    //  debugPrint('V1 Controller - === DEBUGGING SHARED PREFERENCES ===');
      
      SharedPreferences preferences = await SharedPreferences.getInstance();
      Set<String> keys = preferences.getKeys();
      
    //  debugPrint('V1 Controller - All SharedPreferences keys: $keys');
      
      // Check for status-related keys
      for (String key in keys) {
        if (key.startsWith('status_')) {
          String value = preferences.getString(key) ?? 'NULL';
    //      debugPrint('V1 Controller - Status key "$key" = "$value"');
        }
      }
      
      // Check current auction ID
      String? currentAuctionId = eventId ?? _getAuctionId();
   //   debugPrint('V1 Controller - Current auction ID: $currentAuctionId');
      
      if (currentAuctionId != null && currentAuctionId.isNotEmpty) {
        String statusKey = 'status_$currentAuctionId';
        String statusValue = preferences.getString(statusKey) ?? 'NOT_FOUND';
     //   debugPrint('V1 Controller - Looking for key "$statusKey" = "$statusValue"');
      }
      
     // debugPrint('V1 Controller - === END SHARED PREFERENCES DEBUG ===');
    } catch (e) {
  //    debugPrint('V1 Controller - Error debugging SharedPreferences: $e');
    }
  }

  /// Initialize status value from SharedPreferences (called during screen initialization)
  Future<void> initializeStatusFromSharedPreferences() async {
    try {
      debugPrint('V1 Controller - === INITIALIZING STATUS FROM SHARED PREFERENCES ===');
      
      // Get the current auction ID
      String? currentAuctionId = eventId ?? _getAuctionId();
      
      if (currentAuctionId == null || currentAuctionId.isEmpty) {
   //     debugPrint('V1 Controller - No auction ID available for status initialization');
        return;
      }
      
    //  debugPrint('V1 Controller - Initializing status for auction: $currentAuctionId');
      
      // Check SharedPreferences for cached status
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String cachedStatus = preferences.getString('status_$currentAuctionId') ?? '';
      
     // debugPrint('V1 Controller - Cached status from SharedPreferences: "$cachedStatus"');
      
      if (cachedStatus.isNotEmpty) {
        debugPrint('V1 Controller - Found cached status: $cachedStatus');
        _statusValue.value = cachedStatus;
      //  debugPrint('V1 Controller - Status initialized to: $cachedStatus');
        
        // Force UI update
        update();
      } else {
      //  debugPrint('V1 Controller - No cached status found, attempting to fetch from server...');
        
        // Try to fetch status from server if no cached status
        try {
        //  debugPrint('V1 Controller - Attempting to fetch status from server...');
          final response = await _productService.getAuctionRegistration(currentAuctionId);
        //  debugPrint('V1 Controller - Server response: $response');
        //  debugPrint('V1 Controller - Response type: ${response.runtimeType}');
          
          if (response != null && response['data'] != null) {
          //  debugPrint('V1 Controller - Response has data field');
          //  debugPrint('V1 Controller - Data field type: ${response['data'].runtimeType}');
         //   debugPrint('V1 Controller - Data field keys: ${response['data'].keys.toList()}');
            
            final status = response['data']['status'];
           // debugPrint('V1 Controller - Status from server: $status');
          //  debugPrint('V1 Controller - Status type: ${status.runtimeType}');
            
            if (status != null && status.isNotEmpty) {
              _statusValue.value = status;
              // Store in SharedPreferences for future use
              await preferences.setString('status_$currentAuctionId', status);
           //   debugPrint('V1 Controller - Status set to: $status');
            } else {
              _statusValue.value = 'Not Registered';
              await preferences.setString('status_$currentAuctionId', 'Not Registered');
            //  debugPrint('V1 Controller - Server returned empty status, set to: Not Registered');
            }
          } else {
           // debugPrint('V1 Controller - Server response invalid, setting default status');
            _statusValue.value = 'Not Registered';
            await preferences.setString('status_$currentAuctionId', 'Not Registered');
          }
        } catch (e) {
         // debugPrint('V1 Controller - Server fetch failed: $e');
          // Set default status for unregistered users
          _statusValue.value = 'Not Registered';
          await preferences.setString('status_$currentAuctionId', 'Not Registered');
         // debugPrint('V1 Controller - Set default status: Not Registered');
        }
        
        // Force UI update
        update();
      }
      
      debugPrint('V1 Controller - Status initialization completed. Final status: ${_statusValue.value}');
    } catch (e) {
      debugPrint('V1 Controller - Error initializing status: $e');
    }
  }



  /// Force set status to Pending (for newly registered users)
  void setStatusToPending() {
    _statusValue.value = 'Pending';
    _isUserRegistered.value = true;
    update(); // Trigger UI refresh
    
    // Start immediate automatic refresh for Pending status
    debugPrint('V1 Controller - Status set to Pending, starting immediate automatic refresh');
    _startImmediateStatusRefresh();
  }
  
  /// Debug method to check all status-related values
  void debugAllStatusValues() {
    debugPrint('=== STATUS DEBUG SUMMARY ===');
    debugPrint('1. _statusValue.value: "${_statusValue.value}"');
    debugPrint('2. _userRegistrationStatus.value: "${_userRegistrationStatus.value}"');
    debugPrint('3. _isUserRegistered.value: ${_isUserRegistered.value}');
    debugPrint('4. eventId: "$eventId"');
    debugPrint('5. _lotDetails.value?.data?.auction?.status: "${_lotDetails.value?.data?.auction?.status}"');
    debugPrint('6. _userBidLimit.value: "${_userBidLimit.value}"');
    debugPrint('=== END STATUS DEBUG ===');
  }

  /// Debug method to check WebSocket data and bid increments
  void debugWebSocketData() {
    debugPrint('=== WEBSOCKET DATA DEBUG ===');
    debugPrint('1. WebSocket Connected: ${_isWebSocketConnected.value}');
    debugPrint('2. WebSocket Loading: ${_isWebSocketLoading.value}');
    debugPrint('3. WebSocket Error: ${_webSocketError.value}');
    debugPrint('4. WebSocket Service Available: ${_auctionSocketService != null}');
    
    if (_wsAuctionData.value != null) {
      debugPrint('5. _wsAuctionData.value: ${_wsAuctionData.value}');
      debugPrint('6. _wsAuctionData keys: ${_wsAuctionData.value!.keys.toList()}');
      debugPrint('7. bidIncrements exists: ${_wsAuctionData.value!.containsKey('bidIncrements')}');
      
      if (_wsAuctionData.value!.containsKey('bidIncrements')) {
        final increments = _wsAuctionData.value!['bidIncrements'];
        debugPrint('8. bidIncrements value: $increments');
        debugPrint('9. bidIncrements type: ${increments.runtimeType}');
        debugPrint('10. bidIncrements is List: ${increments is List}');
        if (increments is List) {
          debugPrint('11. bidIncrements length: ${increments.length}');
          debugPrint('12. bidIncrements content: $increments');
        }
      } else {
        debugPrint('8. No bidIncrements key found in WebSocket data');
      }
    } else {
      debugPrint('5. _wsAuctionData.value is NULL');
    }
    
    debugPrint('13. bidIncrementsMap getter result: ${bidIncrementsMap}');
    debugPrint('14. bidIncrementsMap length: ${bidIncrementsMap.length}');
    debugPrint('=== END WEBSOCKET DATA DEBUG ===');
  }

  /// Manually set status value (for testing and debugging)
  Future<void> setStatusManually(String status, String? auctionId) async {
    try {
   //   printMyLog('V1 Controller - === MANUALLY SETTING STATUS ===');
   //   printMyLog('V1 Controller - Setting status to: $status');
   //   printMyLog('V1 Controller - For auction: $auctionId');
      
      // Use provided auctionId or current eventId
      final targetAuctionId = auctionId ?? eventId ?? _getAuctionId();
      
      if (targetAuctionId == null || targetAuctionId.isEmpty) {
     //   printMyLog('V1 Controller - No auction ID available for manual status set');
        return;
      }
      
      // Update the reactive variable
      _statusValue.value = status;
      
      // Store in SharedPreferences
      SharedPreferences preferences = await SharedPreferences.getInstance();
      await preferences.setString('status_$targetAuctionId', status);
      
   //   printMyLog('V1 Controller - Status manually set to: $status');
  //    printMyLog('V1 Controller - Stored in SharedPreferences: status_$targetAuctionId = $status');
      
      // Force UI update
      update();
      
      printMyLog('V1 Controller - === END MANUAL STATUS SET ===');
    } catch (e) {
      printMyLog('V1 Controller - Error manually setting status: $e');
    }
  }

  /// Force refresh current auction status (for debugging and manual updates)
  Future<void> forceRefreshCurrentAuctionStatus() async {
    try {
      printMyLog('V1 Controller - === FORCE REFRESH CURRENT AUCTION STATUS ===');
      
      // Get current auction ID from multiple sources
      String? currentAuctionId = eventId ?? _getAuctionId() ?? _lotDetails.value?.data?.auction?.auctionId;
      
      if (currentAuctionId == null || currentAuctionId.isEmpty) {
   //     printMyLog('V1 Controller - No auction ID available for force refresh');
        return;
      }
      
    //  printMyLog('V1 Controller - Force refreshing status for auction: $currentAuctionId');
  //    printMyLog('V1 Controller - Current status: ${_statusValue.value}');
      
      // Check what's currently stored in SharedPreferences
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String storedStatus = preferences.getString('status_$currentAuctionId') ?? 'NOT_FOUND';
  //    printMyLog('V1 Controller - Status stored in SharedPreferences: $storedStatus');
      
      // DON'T clear the current status - keep it to prevent flickering
      // The status will only update if the new value is different
  //    printMyLog('V1 Controller - Keeping current status, fetching fresh from server...');
      
      // Fetch fresh status from server
      try {
        final response = await _productService.getAuctionRegistration(currentAuctionId);
   //     printMyLog('V1 Controller - Server response received: $response');
        
        if (response != null && response['data'] != null) {
          final newStatus = response['data']['status'];
   //       printMyLog('V1 Controller - New status from server: $newStatus');
          
          if (newStatus != null && newStatus.isNotEmpty) {
            // Only update if status has changed (prevents flickering)
            if (_statusValue.value != newStatus) {
            // Update status value
            _statusValue.value = newStatus;
     //       printMyLog('V1 Controller - Status updated to: $newStatus');
            
            // Store in SharedPreferences
            await preferences.setString('status_$currentAuctionId', newStatus);
     //       printMyLog('V1 Controller - Status stored in SharedPreferences: $newStatus');
            
            // Force UI update
            update();
        //    printMyLog('V1 Controller - UI update triggered');
            } else {
              printMyLog('V1 Controller - Status unchanged ($newStatus), skipping update to prevent flickering');
            }
          } else {
            printMyLog('V1 Controller - Server returned empty status, setting to "Not Registered"');
            if (_statusValue.value != 'Not Registered') {
            _statusValue.value = 'Not Registered';
            await preferences.setString('status_$currentAuctionId', 'Not Registered');
            update();
            }
          }
        } else {
          printMyLog('V1 Controller - Server response is null or invalid, setting to "Not Registered"');
          _statusValue.value = 'Not Registered';
          await preferences.setString('status_$currentAuctionId', 'Not Registered');
          update();
        }
      } catch (e) {
        printMyLog('V1 Controller - Error fetching from server: $e');
        // Set default status for unregistered users
        _statusValue.value = 'Not Registered';
        await preferences.setString('status_$currentAuctionId', 'Not Registered');
        update();
      }
      
      printMyLog('V1 Controller - Force refresh completed. Final status: ${_statusValue.value}');
      
    } catch (e) {
      printMyLog('V1 Controller - Error in force refresh: $e');
      // Set default status on error
      try {
        SharedPreferences preferences = await SharedPreferences.getInstance();
        String? currentAuctionId = eventId ?? _getAuctionId();
        if (currentAuctionId != null && currentAuctionId.isNotEmpty) {
          _statusValue.value = 'Not Registered';
          await preferences.setString('status_$currentAuctionId', 'Not Registered');
          update();
        }
      } catch (innerError) {
        printMyLog('V1 Controller - Error setting default status: $innerError');
      }
    }
  }

  /// Refresh status from SharedPreferences (like original logic)
  Future<void> refreshStatusFromSharedPreferences(String? auctionId) async {
    if (auctionId == null || auctionId.isEmpty) return;
    
    try {
    //  printMyLog('V1 Controller - Refreshing status from SharedPreferences for auction: $auctionId');
      
      // Read status from SharedPreferences (like original logic)
      String status = await getStatusFromSharedPreferences(auctionId);
      
      if (status.isNotEmpty) {
        // Update reactive variable (like original logic)
        _statusValue.value = status;
    //    printMyLog('V1 Controller - Status refreshed from SharedPreferences: $status');
        
        // Force UI update (like original logic)
        update();
      //  printMyLog('V1 Controller - UI update triggered after status refresh');
      } else {
        printMyLog('V1 Controller - No status found in SharedPreferences, fetching from server');
        // If no status in SharedPreferences, fetch from server
        await getAuctionRegistration(auctionId);
      }
    } catch (e) {
      printMyLog('V1 Controller - Error refreshing status from SharedPreferences: $e');
    }
  }



  /// Update status from SharedPreferences and trigger UI update
  Future<void> updateStatusFromSharedPreferences(String? auctionId) async {
    if (auctionId == null || auctionId.isEmpty) return;
    
    try {
      String status = await getStatusFromSharedPreferences(auctionId);
      if (status.isNotEmpty) {
        _statusValue.value = status;
        printMyLog('V1 Controller - Updated _statusValue from SharedPreferences: $status');
        update(); // Trigger UI refresh
      }
    } catch (e) {
      printMyLog('V1 Controller - Error updating status from SharedPreferences: $e');
    }
  }





  /// Initialize status from SharedPreferences on controller load
  Future<void> _initializeStatusFromSharedPreferences() async {
    if (eventId == null || eventId!.isEmpty) return;
    
    try {
      printMyLog('V1 Controller - === INITIALIZING STATUS FROM SHAREDPREFERENCES ===');
      printMyLog('V1 Controller - eventId: $eventId');
      
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String storedStatus = preferences.getString('status_$eventId') ?? 'NOT_FOUND';
      
      printMyLog('V1 Controller - Status found in SharedPreferences: $storedStatus');
      
      if (storedStatus != 'NOT_FOUND' && storedStatus.isNotEmpty) {
        _statusValue.value = storedStatus;
        printMyLog('V1 Controller - _statusValue initialized to: $storedStatus');
        update();
      } else {
        printMyLog('V1 Controller - No status found in SharedPreferences, will fetch from server');
      }
      
      printMyLog('V1 Controller - === END INITIALIZATION ===');
    } catch (e) {
      printMyLog('V1 Controller - Error initializing status from SharedPreferences: $e');
    }
  }

  /// Debug method to check current button state
  void debugButtonState() {
    printMyLog('=== BUTTON STATE DEBUG ===');
    printMyLog('V1 Controller - eventId: $eventId');
    printMyLog('V1 Controller - _statusValue.value: ${_statusValue.value}');
    printMyLog('V1 Controller - currentAssetKey: $currentAssetKey');
    
    // Check SharedPreferences for current auction ID
    SharedPreferences.getInstance().then((prefs) {
      if (eventId != null && eventId!.isNotEmpty) {
        String storedStatus = prefs.getString('status_$eventId') ?? 'NOT_FOUND';
        printMyLog('V1 Controller - SharedPreferences status for $eventId: $storedStatus');
      }
    });
    
    printMyLog('V1 Controller - isGloballyAuthenticated: ${_isGloballyAuthenticated.value}');
    printMyLog('V1 Controller - isUserRegistered: ${_isUserRegistered.value}');
    printMyLog('V1 Controller - userRegistrationStatus: $userRegistrationStatus');
    
    // Check if automatic refresh is running
    printMyLog('V1 Controller - Status polling timer active: ${_statusPollingTimer != null}');
    printMyLog('V1 Controller - === END BUTTON STATE DEBUG ===');
  }

  /// Clear registration status when switching to a new asset
  Future<void> clearRegistrationStatusForNewAsset() async {
    try {
      if (eventId != null && eventId!.isNotEmpty) {
        // Only clear if we have a cached status for a DIFFERENT asset
        SharedPreferences preferences = await SharedPreferences.getInstance();
        String? cachedStatus = preferences.getString('status_$eventId');
        
        // Check if this is actually a new/different asset by comparing with saved keys
        bool isDifferentAsset = false;
        Set<String> keys = preferences.getKeys();
        for (String key in keys) {
          if (key.startsWith('status_') && key != 'status_$eventId') {
            // Found a different asset's status
            isDifferentAsset = true;
            break;
          }
        }
        
        if (isDifferentAsset && cachedStatus == null) {
          printMyLog('V1 Controller - New asset detected, clearing to fetch fresh status: $eventId');
          
          // Only clear if there's no cached status for THIS asset
          _statusValue.value = '';
        
        printMyLog('V1 Controller - Registration status cleared for new asset');
        
        // Force UI update
        update();
        } else {
          printMyLog('V1 Controller - Same asset or cached status exists, keeping current status to prevent flickering');
        }
      }
    } catch (e) {
      printMyLog('V1 Controller - Error clearing registration status: $e');
    }
  }

  // ==================== ENTERPRISE-LEVEL BUTTON TEXT UPDATE SYSTEM ====================
  
  /// Timer for periodic status polling
  Timer? _statusPollingTimer;
  
    /// Start periodic status polling for real-time button text updates (like original timer logic)
  void startStatusPolling() {
    if (_statusPollingTimer != null) {
      _statusPollingTimer!.cancel();
    }

    printMyLog('V1 Controller - Starting status polling...');
    printMyLog('V1 Controller - Current eventId: $eventId');
    printMyLog('V1 Controller - Authentication status: ${_isGloballyAuthenticated.value}');

    // Poll every 15 seconds for status changes (like original timer logic)
    _statusPollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      printMyLog('V1 Controller - Status polling timer triggered');
      _pollRegistrationStatus();
    });

    printMyLog('V1 Controller - Status polling started (15-second intervals)');
  }

  /// Start immediate status refresh (for when status changes to Pending)
  void _startImmediateStatusRefresh() {
    if (eventId == null || eventId!.isEmpty) return;
    
    printMyLog('V1 Controller - Starting immediate status refresh for auction: $eventId');
    
    // Start a timer that fires immediately and then every 3 seconds
    Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (_isGloballyAuthenticated.value) {
        printMyLog('V1 Controller - Immediate refresh checking status for auction: $eventId');
        
        // For newly registered users, don't immediately override the Pending status
        // Wait a bit longer to allow the server to process the registration
        if (_statusValue.value == 'Pending') {
          printMyLog('V1 Controller - Status is Pending, waiting before server refresh...');
          // Wait 10 seconds before first server check to allow processing
          await Future.delayed(const Duration(seconds: 10));
        }
        
        // Now fetch from server
        await getAuctionRegistration(eventId);
        
        // Stop the timer if status is no longer Pending
        if (_statusValue.value != 'Pending') {
          printMyLog('V1 Controller - Status changed from Pending, stopping immediate refresh');
          timer.cancel();
        }
      } else {
        printMyLog('V1 Controller - User not authenticated, stopping immediate refresh');
        timer.cancel();
      }
    });
  }

  /// Start automatic status refresh (like original timer logic)
  void startAutomaticStatusRefresh() {
    if (_statusPollingTimer != null) {
      _statusPollingTimer!.cancel();
    }

    printMyLog('V1 Controller - Starting automatic status refresh...');
    printMyLog('V1 Controller - Current eventId: $eventId');

    // Refresh every 15 seconds (less frequent to avoid overriding Pending status)
    _statusPollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) async {
      if (_isGloballyAuthenticated.value) {
        // Use current auction ID from multiple sources
        String? currentAuctionId = eventId ?? _getAuctionId() ?? _lotDetails.value?.data?.auction?.auctionId;
        
        if (currentAuctionId != null && currentAuctionId.isNotEmpty) {
          printMyLog('V1 Controller - Automatic refresh triggered for auction: $currentAuctionId');
          
          // For Pending status, be more conservative with server calls
          if (_statusValue.value == 'Pending') {
            printMyLog('V1 Controller - Status is Pending, using SharedPreferences first...');
            // Check SharedPreferences first to avoid unnecessary server calls
            await refreshStatusFromSharedPreferences(currentAuctionId);
            
            // Only fetch from server if SharedPreferences doesn't have the status
            SharedPreferences preferences = await SharedPreferences.getInstance();
            String storedStatus = preferences.getString('status_$currentAuctionId') ?? '';
            if (storedStatus.isEmpty) {
              printMyLog('V1 Controller - No stored status, fetching from server...');
              await getAuctionRegistration(currentAuctionId);
            }
          } else {
            // Otherwise just refresh from SharedPreferences
            await refreshStatusFromSharedPreferences(currentAuctionId);
          }
        }
      }
    });

    printMyLog('V1 Controller - Automatic status refresh started (15-second intervals)');
  }
  
  /// Stop periodic status polling
  void stopStatusPolling() {
    _statusPollingTimer?.cancel();
    _statusPollingTimer = null;
    printMyLog('V1 Controller - Status polling stopped');
  }
  
  /// Poll registration status from server
  Future<void> _pollRegistrationStatus() async {
    try {
      printMyLog('V1 Controller - === POLLING REGISTRATION STATUS ===');
      
      if (eventId == null || eventId!.isEmpty) {
        printMyLog('V1 Controller - No auction ID available for polling');
        return; // No auction ID to poll for
      }
      
      printMyLog('V1 Controller - Auction ID for polling: $eventId');
      
      // Only poll if user is authenticated
      if (!_isGloballyAuthenticated.value) {
        printMyLog('V1 Controller - User not authenticated, skipping poll');
        return;
      }
      
      // Double-check token actually exists before making API call
      final prefs = await SharedPreferences.getInstance();
      final actualToken = prefs.getString('token');
      if (actualToken == null || actualToken.isEmpty || actualToken == "null" || actualToken == "undefined") {
        printMyLog('V1 Controller - CRITICAL: Authentication status says true but no token found!');
        printMyLog('V1 Controller - Clearing authentication status and skipping poll');
        _isGloballyAuthenticated.value = false;
        update();
        return;
      }
      
      printMyLog('V1 Controller - User authenticated with valid token, proceeding with poll');
      printMyLog('V1 Controller - Token length: ${actualToken.length}');
      printMyLog('V1 Controller - Polling registration status for auction: $eventId');
      
      // Fetch latest status from server
      final response = await _productService.getAuctionRegistration(eventId!);
      
      if (response != null) {
        printMyLog('V1 Controller - Server response received: $response');
        
        final newStatus = response['data']['status'];
        final currentStatus = _statusValue.value;
        
        printMyLog('V1 Controller - Poll result: Current=$currentStatus, Server=$newStatus');
        
        // Only update if status actually changed
        if (newStatus != currentStatus) {
          printMyLog('V1 Controller - Status change detected! Updating button text...');
          
          // Update status value
          _statusValue.value = newStatus;
          printMyLog('V1 Controller - _statusValue updated to: $newStatus');
          
          // Store in SharedPreferences
          SharedPreferences preferences = await SharedPreferences.getInstance();
          await preferences.setString('status_${eventId!}', newStatus);
          printMyLog('V1 Controller - Status stored in SharedPreferences');
          
          // Force UI update
          update();
          printMyLog('V1 Controller - UI update triggered');
          
          printMyLog('V1 Controller - Button text updated to: $newStatus');
          
          // Show notification for status changes
          _showStatusChangeNotification(currentStatus, newStatus);
        } else {
          printMyLog('V1 Controller - No status change detected');
        }
      } else {
        printMyLog('V1 Controller - No response from server');
      }
      
      printMyLog('V1 Controller - === END POLLING ===');
      
    } catch (e) {
      printMyLog('V1 Controller - Error polling registration status: $e');
      printMyLog('V1 Controller - Stack trace: ${StackTrace.current}');
      // Don't show error to user - this is background polling
    }
  }

  /// Force immediate status check (for testing)
  Future<void> forceStatusCheck() async {
    try {
      printMyLog('V1 Controller - === FORCE STATUS CHECK ===');
      
      if (eventId == null || eventId!.isEmpty) {
        printMyLog('V1 Controller - No auction ID for force check');
        return;
      }
      
      printMyLog('V1 Controller - Force checking status for auction: $eventId');
      
      // Call the polling method directly
      await _pollRegistrationStatus();
      
      printMyLog('V1 Controller - Force status check completed');
      
    } catch (e) {
      printMyLog('V1 Controller - Error in force status check: $e');
    }
  }

  /// Debug and fix authentication status
  Future<void> debugAndFixAuthentication() async {
    try {
      printMyLog('V1 Controller - === AUTHENTICATION DEBUG & FIX ===');
      
      // Check current status
      printMyLog('V1 Controller - Current _isGloballyAuthenticated.value: ${_isGloballyAuthenticated.value}');
      
      // Check actual token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      printMyLog('V1 Controller - Actual token in storage: ${token ?? "NULL"}');
      printMyLog('V1 Controller - Token length: ${token?.length ?? 0}');
      
      // Check all auth-related keys
      final authKeys = prefs.getKeys().where((key) => key.contains('token') || key.contains('auth')).toList();
      printMyLog('V1 Controller - All auth keys: $authKeys');
      
      // Fix authentication status if needed
      final shouldBeAuthenticated = token != null && token.isNotEmpty && token != "null" && token != "undefined";
      if (_isGloballyAuthenticated.value != shouldBeAuthenticated) {
        printMyLog('V1 Controller - Fixing authentication status from ${_isGloballyAuthenticated.value} to $shouldBeAuthenticated');
        _isGloballyAuthenticated.value = shouldBeAuthenticated;
        update();
      }
      
      printMyLog('V1 Controller - Final authentication status: ${_isGloballyAuthenticated.value}');
      printMyLog('V1 Controller - === END AUTHENTICATION DEBUG & FIX ===');
      
    } catch (e) {
      printMyLog('V1 Controller - Error in authentication debug: $e');
    }
  }
  
  /// Show notification when registration status changes
  void _showStatusChangeNotification(String oldStatus, String newStatus) {
    if (newStatus == 'Accepted' && oldStatus == 'Pending') {
      Get.snackbar(
        '🎉 Registration Approved!',
        'You can now place bids on this auction',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } else if (newStatus == 'Rejected' && oldStatus == 'Pending') {
      Get.snackbar(
        ' Registration Rejected',
        'Please contact support for assistance',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    }
  }
  
  /// Check if user is actually authenticated by verifying token
  Future<bool> checkActualAuthenticationStatus() async {
    try {
      printMyLog('V1 Controller - === CHECKING ACTUAL AUTHENTICATION STATUS ===');
      
      // Check token from SharedPreferences
      SharedPreferences preferences = await SharedPreferences.getInstance();
      final token = preferences.getString("token");
      
      if (token == null || token.isEmpty || token == "null" || token == "undefined") {
        printMyLog('V1 Controller - No valid token found in SharedPreferences');
        _isGloballyAuthenticated.value = false;
        update();
        return false;
      }
      
      printMyLog('V1 Controller - Token found, length: ${token.length}');
      
      // Try to make a simple API call to verify token is still valid
      try {
        printMyLog('V1 Controller - Testing token validity...');
        final response = await _productService.getAuctionRegistration(eventId ?? '');
        
        if (response != null) {
          printMyLog('V1 Controller - Token is valid, user is authenticated');
          _isGloballyAuthenticated.value = true;
          update();
          return true;
        } else {
          printMyLog('V1 Controller - API call returned null, token may be invalid');
          _isGloballyAuthenticated.value = false;
          update();
          return false;
        }
      } catch (e) {
        printMyLog('V1 Controller - API call failed: $e');
        if (e is DioException && e.response?.statusCode == 401) {
          printMyLog('V1 Controller - 401 Unauthorized - token is invalid');
          _isGloballyAuthenticated.value = false;
          update();
          return false;
        }
        // For other errors, assume token is still valid
        _isGloballyAuthenticated.value = true;
        update();
        return true;
      }
      
    } catch (e) {
      printMyLog('V1 Controller - Error checking authentication: $e');
      _isGloballyAuthenticated.value = false;
      update();
      return false;
    }
  }

  /// Force reset authentication status (for debugging)
  void resetAuthenticationStatus() {
    printMyLog('V1 Controller - === FORCE RESETTING AUTHENTICATION STATUS ===');
    _isGloballyAuthenticated.value = false;
    update();
    printMyLog('V1 Controller - Authentication status reset to false');
  }

  /// Verify authentication status by checking token validity
  Future<bool> verifyAuthenticationStatus() async {
    try {
      printMyLog('V1 Controller - === VERIFYING AUTHENTICATION STATUS ===');
      
      // Check if we think we're authenticated
      if (!_isGloballyAuthenticated.value) {
        printMyLog('V1 Controller - Authentication status is false, user not authenticated');
        return false;
      }
      
      // Check token from SharedPreferences
      SharedPreferences preferences = await SharedPreferences.getInstance();
      final token = preferences.getString("token");
      
      if (token == null || token.isEmpty || token == "null" || token == "undefined") {
        printMyLog('V1 Controller - No valid token found in SharedPreferences');
        _isGloballyAuthenticated.value = false;
        update();
        return false;
      }
      
      printMyLog('V1 Controller - Token found in SharedPreferences, length: ${token.length}');
      
      // Also check GetStorage (used by ProductService)
      try {
        final getStorage = GetStorage();
        final getStorageToken = getStorage.read<String>('token');
        
        if (getStorageToken == null || getStorageToken.isEmpty) {
          printMyLog('V1 Controller - Token not found in GetStorage, syncing...');
          getStorage.write('token', token);
        }
      } catch (e) {
        printMyLog('V1 Controller - Error checking GetStorage: $e');
      }
      
      // Try to make a simple API call to verify token is still valid
      try {
        printMyLog('V1 Controller - Testing token validity with API call...');
        // This will use the token interceptor, so if it fails due to auth, we'll know
        final response = await _productService.getAuctionRegistration(eventId ?? '');
        
        if (response != null) {
          printMyLog('V1 Controller - Token is valid, API call successful');
          return true;
        } else {
          printMyLog('V1 Controller - API call returned null, token may be invalid');
          return false;
        }
      } catch (e) {
        printMyLog('V1 Controller - API call failed, token may be invalid: $e');
        if (e is DioException && e.response?.statusCode == 401) {
          printMyLog('V1 Controller - 401 Unauthorized - token is invalid');
          _isGloballyAuthenticated.value = false;
          update();
          return false;
        }
        // For other errors, assume token is still valid
        return true;
      }
      
    } catch (e) {
      printMyLog('V1 Controller - Error verifying authentication: $e');
      return false;
    }
  }
    /// Get bid increments as Map format for UI compatibility
  List<dynamic> get bidIncrementsValues {
    printMyLog('=== GETTING BID INCREMENTS VALUES ===');
    printMyLog('_wsAuctionData.value: ${_wsAuctionData.value}');
    printMyLog('Status: ${_statusValue.value}');
    printMyLog('Is Authenticated: ${_isGloballyAuthenticated.value}');
    
    // Try to get from WebSocket data first
    if (_wsAuctionData.value != null && _wsAuctionData.value!['bidIncrements'] != null) {
      final increments = _wsAuctionData.value!['bidIncrements'];
      printMyLog('WebSocket bid increments found: $increments');
      printMyLog('Increments type: ${increments.runtimeType}');
      
      if (increments is List && increments.isNotEmpty) {
        // Return the increments directly as simple values (not as objects)
        printMyLog('Returning WebSocket increments: $increments');
        return increments;
      }
    }
    
    // Fallback to default increments if WebSocket data is not available
    printMyLog('No WebSocket bid increments available - using default increments');
    final defaultIncrements = ['100', '200', '500', '1000', '2000'];
    printMyLog('Returning default increments: $defaultIncrements');
    return defaultIncrements;
  }
  
//  List<dynamic> get bidValues {
//     if (_wsAuctionData.value != null && _wsAuctionData.value!['bidHistory']['rows'] != null) {
//        var bid = _wsAuctionData.value!['bidHistory']['rows'] ?? [];
//       return bid;
//     }
//     return []; // Return empty list when data is null
//   }
  List<dynamic> get bidValues {
  // Check if WebSocket bid history data is available
  if (_wsBidHistory.value != null && _wsBidHistory.value!['rows'] != null) {
    var bid = _wsBidHistory.value!['rows'] ?? [];
    return bid;
  }
  
  // Fallback: Check if auction data contains bid history
  if (_wsAuctionData.value != null && 
      _wsAuctionData.value!['bidHistory'] != null && 
      _wsAuctionData.value!['bidHistory']['rows'] != null) {
    var bid = _wsAuctionData.value!['bidHistory']['rows'] ?? [];
    return bid;
  }
  
  // Return empty list when no data is available
  return [];
}

  /// Manual status refresh (for user-initiated refresh)
  Future<void> manualStatusRefresh() async {
    try {
      printMyLog('V1 Controller - === MANUAL STATUS REFRESH ===');
      
      if (eventId == null || eventId!.isEmpty) {
        printMyLog('V1 Controller - No auction ID for manual refresh');
        Get.snackbar(
          'Error',
          'No auction ID available',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      
      printMyLog('V1 Controller - Manual status refresh requested for auction: $eventId');
      printMyLog('V1 Controller - Current status: ${_statusValue.value}');
      printMyLog('V1 Controller - Authentication status: ${_isGloballyAuthenticated.value}');
      
      // Show loading indicator
      Get.snackbar(
        'Refreshing...',
        'Checking registration status',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
      );
      
      // Fetch latest status from server
      await getAuctionRegistration(eventId);
      
      // Also refresh from SharedPreferences to ensure consistency
      await refreshStatusFromSharedPreferences(eventId);
      
      printMyLog('V1 Controller - Manual status refresh completed');
      printMyLog('V1 Controller - New status: ${_statusValue.value}');
      
      // Force UI update
      update();
      
      // Show success message
      Get.snackbar(
        'Status Updated',
        'Registration status refreshed successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      
    } catch (e) {
      printMyLog('V1 Controller - Error in manual status refresh: $e');
      printMyLog('V1 Controller - Stack trace: ${StackTrace.current}');
      Get.snackbar(
        'Error',
        'Failed to refresh status: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Update status value reactively (for automatic UI updates)
  void updateStatusValue(String newStatus) {
    printMyLog('V1 Controller - === UPDATING STATUS VALUE ===');
    printMyLog('V1 Controller - Old status: ${_statusValue.value}');
    printMyLog('V1 Controller - New status: $newStatus');
    
    _statusValue.value = newStatus;
    
    printMyLog('V1 Controller - Status updated reactively');
    printMyLog('V1 Controller - UI will update automatically via Obx()');
  }

  /// Force refresh button state by updating status and triggering UI refresh
  void forceRefreshButtonState() {
    printMyLog('V1 Controller - === FORCING BUTTON STATE REFRESH ===');
    printMyLog('V1 Controller - Current status: ${_statusValue.value}');
    printMyLog('V1 Controller - Current authentication: ${_isGloballyAuthenticated.value}');
    
    // Force UI update by calling update()
    update();
    
    printMyLog('V1 Controller - Button state refresh completed');
  }

  /// Set status and force UI update (for immediate button text changes)
  void setStatusAndRefresh(String newStatus) {
    printMyLog('V1 Controller - === SETTING STATUS AND REFRESHING ===');
    printMyLog('V1 Controller - Setting status to: $newStatus');
    
    // Update the reactive variable
    _statusValue.value = newStatus;
    
    // Force UI update
    update();
    
    printMyLog('V1 Controller - Status set and UI refreshed');
  }

  /// Test method to simulate admin approval (for testing button updates)
  void simulateAdminApproval() {
    printMyLog('V1 Controller - === SIMULATING ADMIN APPROVAL ===');
    printMyLog('V1 Controller - Current status: ${_statusValue.value}');
    
    // Simulate status change from Pending to Accepted
    if (_statusValue.value == 'Pending') {
      _statusValue.value = 'Accepted';
      printMyLog('V1 Controller - Status changed to Accepted');
      
      // Force UI update
      update();
      
      printMyLog('V1 Controller - Admin approval simulation completed');
    } else {
      printMyLog('V1 Controller - Current status is not Pending, cannot simulate approval');
    }
  }

  /// Test method to simulate admin rejection (for testing button updates)
  void simulateAdminRejection() {
    printMyLog('V1 Controller - === SIMULATING ADMIN REJECTION ===');
    printMyLog('V1 Controller - Current status: ${_statusValue.value}');
    
    // Simulate status change from Pending to Rejected
    if (_statusValue.value == 'Pending') {
      _statusValue.value = 'Rejected';
      printMyLog('V1 Controller - Status changed to Rejected');
      
      // Force UI update
      update();
      
      printMyLog('V1 Controller - Admin rejection simulation completed');
    } else {
      printMyLog('V1 Controller - Current status is not Pending, cannot simulate rejection');
    }
  }


  
}

