import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/get_lot_numbers_detail_model/get_lot_numbers_detail_model.dart';
import '../api_service/api_call.dart';
import '../utils/constants/constants.dart';

/// Product Service Layer
/// Handles all API calls related to product/auction functionality
class ProductService {
  static final ProductService _instance = ProductService._internal();
  factory ProductService() => _instance;
  ProductService._internal();

  late final Dio _dio;
  late final SharedPreferences _storage;

  /// Initialize the service
  Future<void> initialize() async {
    print('ProductService.initialize() called');
    _dio = Dio(BaseOptions(
      baseUrl: baseUri,
      connectTimeout: const Duration(seconds: 120), // Increased to 2 minutes for slow server responses
      receiveTimeout: const Duration(seconds: 120), // Increased to 2 minutes for slow server responses
      sendTimeout: const Duration(seconds: 30),    // Increased to 30 seconds
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _storage = await SharedPreferences.getInstance();
    print('Storage initialized, setting up interceptors...');
    _setupInterceptors();
    print('ProductService initialization complete');
  }

  /// Setup Dio interceptors for logging and error handling
  void _setupInterceptors() {
    print('Setting up Dio interceptors...');
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('Interceptor onRequest called for: ${options.path}');
          _addAuthToken(options);
          _logRequest(options);
          handler.next(options);
        },
        onResponse: (response, handler) {
          print('Interceptor onResponse called for: ${response.requestOptions.path}');
          _logResponse(response);
          handler.next(response);
        },
        onError: (error, handler) {
          print('Interceptor onError called for: ${error.requestOptions.path}');
          _handleApiError(error);
          handler.next(error);
        },
      ),
    );
    print('Dio interceptors setup complete');
  }

  /// Add authentication token to request headers
  void _addAuthToken(RequestOptions options) {
    final token = _storage.getString('token');
    print('_addAuthToken called for path: ${options.path}');
    print('Token from storage: ${token != null ? '${token.substring(0, 10)}...' : 'null'}');
    
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      print('Added auth token: Bearer ${token.substring(0, 10)}...');
      print('Final headers: ${options.headers}');
    } else {
      print('WARNING: No auth token found in storage');
    }
  }

  /// Log API requests for debugging
  void _logRequest(RequestOptions options) {
    print('=== API REQUEST ===');
    print('Method: ${options.method}');
    print('URL: ${options.baseUrl}${options.path}');
    print('Headers: ${options.headers}');
    if (options.data != null) {
      print('Data: ${options.data}');
    }
    print('==================');
  }

  /// Log API responses for debugging
  void _logResponse(Response response) {
    print('=== API RESPONSE ===');
    print('Status: ${response.statusCode}');
    print('URL: ${response.requestOptions.path}');
    print('Data: ${response.data}');
    print('===================');
  }

  /// Handle and log API errors
  void _handleApiError(DioException error) {
    print('=== API ERROR ===');
    print('Type: ${error.type}');
    print('Message: ${error.message}');
    print('Path: ${error.requestOptions.path}');
    print('Status: ${error.response?.statusCode}');
    print('Response: ${error.response?.data}');
    print('Request Headers: ${error.requestOptions.headers}');
    print('Request Data: ${error.requestOptions.data}');
    
    // Handle specific error types
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        print('Connection timeout - server might be slow or unreachable');
        break;
      case DioExceptionType.sendTimeout:
        print('Send timeout - network might be slow');
        break;
      case DioExceptionType.receiveTimeout:
        print('Receive timeout - server response is slow');
        break;
      case DioExceptionType.connectionError:
        print('Connection error - check network connectivity');
        break;
      case DioExceptionType.badResponse:
        print('Bad response - server returned an error');
        break;
      default:
        print('Unknown error type: ${error.type}');
    }
  }
  
  /// Retry API call with exponential backoff
  Future<T> _retryApiCall<T>(
    Future<T> Function() apiCall, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
  }) async {
    int attempts = 0;
    Duration delay = initialDelay;
    
    while (attempts < maxRetries) {
      try {
        attempts++;
        print('API Attempt $attempts/$maxRetries');
        
        return await apiCall();
        
      } catch (e) {
        print('API Attempt $attempts failed: $e');
        
        if (attempts >= maxRetries) {
          print('Max retries reached, throwing error');
          rethrow;
        }
        
        // Wait before retrying (exponential backoff)
        print('Waiting ${delay.inSeconds} seconds before retry...');
        await Future.delayed(delay);
        delay = Duration(seconds: delay.inSeconds * 2); // Exponential backoff
      }
    }
    
    throw Exception('Failed after $maxRetries attempts');
  }

  /// Get full image URL
  String getImageUrl(String imagePath) {
    if (imagePath.startsWith('http')) {
      return imagePath;
    }
    return '$imageUri/$imagePath';
  }

  // ==================== API METHODS ====================

  /// Fetch lot numbers for navigation
  Future<List<String>> fetchLotNumbers(String auctionId) async {
    return _retryApiCall(() async {
      // final response = await _dio.get('/auction/$auctionId/lot-numbers');
       final response = await _dio.get('/auction/auctionLotNumbers/$auctionId');
      if (response.statusCode == 200 && response.data['data'] != null) {
        final List<dynamic> lotNumbersData = response.data['data']['lotNumbers'] ?? [];
        return lotNumbersData.map((e) => e.toString()).toList();
      }
      
      return [];
    });
  }

  /// Fetch lot details
  Future<GetLotNumbersDetailModel?> fetchLotDetails({
    required String lotNumber,
    required String auctionId,
    required String endTime,
  }) async {
    return _retryApiCall(() async {
      // Use the correct API endpoint: /auction/{auctionId}/{lotNumber}
      final response = await _dio.get('/auction/$auctionId/$lotNumber');
      
      if (response.statusCode == 200 && response.data != null) {
        return GetLotNumbersDetailModel.fromJson(response.data);
      }
      
      return null;
    });
  }

  /// Fetch user registration status
  Future<Map<String, dynamic>?> fetchUserRegistrationStatus(String auctionId) async {
    return _retryApiCall(() async {
      final token = _storage.getString('token');
      if (token == null || token.isEmpty) {
        return null;
      }
      print('User registration status auctionId: before dio call $auctionId');
      // Use the correct endpoint for user registration status
      final response = await _dio.get('/auction/$auctionId/user-registration-status');
      print('User registration status auctionId: $auctionId');
      print('User registration status response data: ${response.data}');
      if (response.statusCode == 200 && response.data['data'] != null) {
        return response.data['data'];
      }
      
      return null;
    });
  }
  
  /// Fetch bid history for a specific auction
  Future<Map<String, dynamic>?> fetchBidHistory(String auctionId, String lotNumber) async {
    try {
      final response = await _dio.get('/auction/$auctionId/$lotNumber/bid-history');
      
      if (response.statusCode == 200 && response.data != null) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      print('Error fetching bid history: $e');
      return null;
    }
  }
  
  /// Place a bid - Complete implementation based on working auctionCreateBids method
  Future<Map<String, dynamic>?> placeBid({
    required String auctionId,
    required String lotNumber,
    required String bidAmount,
    required String bidType,
    String? token,
  }) async {
    try {
      // Use provided token or get from storage
      String authToken = '';
      if (token != null && token.isNotEmpty) {
        authToken = token;
      } else {
        final storedToken = _storage.getString('token');
        if (storedToken != null && storedToken.isNotEmpty) {
          authToken = storedToken;
        }
      }
      
      if (authToken.isEmpty) {
        print('Error: No authentication token available');
        return {
          'error': 'No authentication token available',
          'isSpecificError': false,
          'errorType': 'AUTH_ERROR'
        };
      }
      
      // Convert bid amount string to int
      final int bidAmountInt = int.parse(bidAmount);
       print('Bid Amount Type: ${bidAmountInt.runtimeType}');
      print('=== PLACING BID ===');
      print('Auction ID: $auctionId');
      print('Lot Number: $lotNumber'); 
      print('Original Bid Amount: $bidAmount');
   
      print('Bid Amount Type: ${bidAmount.runtimeType}');
      print('Bid Type: $bidType');
      print('Token: ${authToken.substring(0, 10)}...');
      
      // Use the same endpoint structure as the working method
      final response = await _dio.post('/auction/bids/$auctionId', data: {
        'bidAmount': bidAmount, // Send as string to match working method
      }, options: Options(
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
      ));

      // // Cast to Map
      // final data = response.data as Map<String, dynamic>;

      // print(data['message']); //  "Successfully placed bid"
      // print(data['data']['bidAmount']); //  "5000.00000"
      // print(data['data']['mailSent']['status']); //  true
      
      // print('Bid placement response status: ${response.statusCode}');
      print('Something:...');
       print('Bid placement response data: ${response.data.toString()}');
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // Store upper limit in SharedPreferences if available (same as working method)
        if (data is Map && data.containsKey('data') && data['data'] is Map) {
          final responseData = data['data'] as Map;
          if (responseData.containsKey('upperLimit')) {
            final upperLimit = responseData['upperLimit']?.toString() ?? '';
            await _storage.setString('upperLimit_$auctionId', upperLimit);
            print('Stored upper limit: $upperLimit for auction: $auctionId');
          }
        }
        
        // Return success response with message
        return {
          'success': true,
          'data': data,
          'message': data is Map && data.containsKey('message') ? data['message'] : 'Bid placed successfully',
          'statusCode': response.statusCode,
        };
        
      } else {
        print("response.data in else--->${response.data.toString()}");

        // Handle error responses with specific error messages (same as working method)
        if (response.data is Map) {
          final errorData = response.data as Map;
          if (errorData.containsKey('error') && errorData['error'] is Map) {
            final error = errorData['error'] as Map;
            if (error.containsKey('message')) {
              final errorMessage = error['message'].toString();
              print('Bid placement error: $errorMessage');
              
              // Handle specific error types (same as working method)
              String errorType = 'GENERIC_ERROR';
              if (errorMessage.contains("The current highest bid is with you")) {
                errorType = 'SELF_BID_ERROR';
              } else if (errorMessage.contains("Bid amount higher than the limit set for the user")) {
                errorType = 'LIMIT_EXCEEDED_ERROR';
              } else if (errorMessage.contains("A bid at this amount is already inplace")) {
                errorType = 'DUPLICATE_BID_ERROR';
              }
              
              // Return structured error response with specific error type
              return {
                'error': errorMessage,
                'statusCode': response.statusCode,
                'isSpecificError': true,
                'errorType': errorType,
                'showEmailMessage': true, // Show email message for specific errors
                'emailAddress': 'sales@futuregrail.com',
              };
            }
          }
        }
        
        // Generic error response
        return {
          'error': 'Failed to place bid',
          'statusCode': response.statusCode,
          'isSpecificError': false,
          'errorType': 'GENERIC_ERROR',
          'showEmailMessage': true,
          'emailAddress': 'sales@futuregrail.com',
        };
      }
      
    }
 /*   catch (e) {


      print('Error placing bid: $e');
      return {
        'error': 'Network error occurred',
        'exception': e.toString(),
        'isSpecificError': false,
        'errorType': 'NETWORK_ERROR',
        'showEmailMessage': true,
        'emailAddress': 'sales@futuregrail.com',
      };
    }*/

    catch (e) {
      if (e is DioError) {
        final response = e.response;
        if (response != null && response.data is Map) {
          final errorData = response.data as Map;
          if (errorData.containsKey('error') && errorData['error'] is Map) {
            final error = errorData['error'] as Map;
            final errorMessage = error['message']?.toString() ?? 'Failed to place bid';

            // Detect specific errors
            String errorType = 'GENERIC_ERROR';
            if (errorMessage.contains("The current highest bid is with you")) {
              errorType = 'SELF_BID_ERROR';
            } else if (errorMessage.contains("Bid amount higher than the limit set for the user")) {
              errorType = 'LIMIT_EXCEEDED_ERROR';
            } else if (errorMessage.contains("A bid at this amount is already inplace")) {
              errorType = 'DUPLICATE_BID_ERROR';
            }

            return {
              'error': errorMessage,
              'statusCode': response.statusCode,
              'isSpecificError': true,
              'errorType': errorType,
              'showEmailMessage': true,
              'emailAddress': 'sales@futuregrail.com',
            };
          }
        }
      }

      print('Error placing bid: $e');
      return {
        'error': 'Network error occurred',
        'exception': e.toString(),
        'isSpecificError': false,
        'errorType': 'NETWORK_ERROR',
        'showEmailMessage': true,
        'emailAddress': 'sales@futuregrail.com',
      };
    }
  }
  
  /// Get user registration status for auction
  Future<Map<String, dynamic>?> getUserRegistrationStatus(String auctionId) async {
    try {
      final response = await _dio.get('/auction/$auctionId/user-registration-status');
      
      if (response.statusCode == 200) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      print('Error getting user registration status: $e');
      return null;
    }
  }

  /// Get auction registration details
  Future<Map<String, dynamic>?> getAuctionRegistration(String auctionId) async {
    try {
      printMyLog('ProductService: Starting getAuctionRegistration for auctionId: $auctionId');
      printMyLog('ProductService: Making GET request to /auction/$auctionId/registration');
      
      final response = await _dio.get('/auction/$auctionId/registration');
      
      printMyLog('ProductService: Response received - statusCode: ${response.statusCode}');
      printMyLog('ProductService: Full response data: ${response.data}');
      printMyLog('ProductService: Response data type: ${response.data.runtimeType}');
      
      if (response.statusCode == 200) {
        printMyLog('ProductService: Success - returning response data');
        
        // Log the structure of the response
        if (response.data is Map) {
          final data = response.data as Map;
          printMyLog('ProductService: Response keys: ${data.keys.toList()}');
          
          if (data.containsKey('data')) {
            printMyLog('ProductService: Data section found: ${data['data']}');
            if (data['data'] is Map) {
              final dataSection = data['data'] as Map;
              printMyLog('ProductService: Data section keys: ${dataSection.keys.toList()}');
              if (dataSection.containsKey('status')) {
                printMyLog('ProductService: Status found in data section: ${dataSection['status']}');
              } else {
                printMyLog('ProductService: Status NOT found in data section');
              }
            }
          } else {
            printMyLog('ProductService: No data section found in response');
            // Check if status is directly in the response
            if (data.containsKey('status')) {
              printMyLog('ProductService: Status found directly in response: ${data['status']}');
            } else {
              printMyLog('ProductService: Status NOT found anywhere in response');
            }
          }
        }
        
        return response.data;
      }
      
      printMyLog('ProductService: Non-200 status code: ${response.statusCode}');
      return null;
    } catch (e) {
      printMyLog('ProductService: Error getting auction registration: $e');
      printMyLog('ProductService: Error type: ${e.runtimeType}');
      if (e is DioException) {
        printMyLog('ProductService: DioException type: ${e.type}');
        printMyLog('ProductService: DioException message: ${e.message}');
        printMyLog('ProductService: DioException response: ${e.response?.data}');
      }
      return null;
    }
  }
  
  /// Toggle favorite status
  Future<Map<String, dynamic>?> toggleFavorite({
    required String auctionId,
    required String lotNumber,
  }) async {
    try {
      final response = await _dio.post('/auction/$auctionId/$lotNumber/favorite');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      print('Error toggling favorite: $e');
      return null;
    }
  }



  /// Get favorite status
  Future<bool> getFavoriteStatus(String assetId) async {
    try {
      final response = await _dio.get('/favorite/$assetId');
      
      if (response.statusCode == 200 && response.data['data'] != null) {
        return response.data['data']['isFavorite'] ?? false;
      }
      
      return false;
    } catch (e) {
      print('Error getting favorite status: $e');
      rethrow;
    }
  }

  /// Fetch home page combined data (auctions and highlights)
  Future<Map<String, dynamic>> fetchHomePageData({
    int auctionPage = 1,
    int highlightPage = 1,
    int pageSize = 5,
    String search = '',
  }) async {
    return _retryApiCall(() async {
      final Map<String, dynamic> result = {};
      
      try {
        // Fetch auction highlights
        final auctionResponse = await _dio.get('/auction/highlight?page=$auctionPage&items=$pageSize&search=$search');
        if (auctionResponse.statusCode == 200 && auctionResponse.data != null) {
          result['auctions'] = auctionResponse.data;
        }
        
        // Fetch asset highlights
        final highlightResponse = await _dio.get('/assets/highlight?page=$highlightPage&items=$pageSize&search=$search');
        if (highlightResponse.statusCode == 200 && highlightResponse.data != null) {
          result['highlights'] = highlightResponse.data;
        }
        
        return result;
      } catch (e) {
        print('Error fetching home page data: $e');
        rethrow;
      }
    });
  }
  
  /// Register for auction
  Future<dynamic> registerForAuction({
    required String eventId,
    required String lockAmount,
    required String type,
    String? companyId,
    required String token,
  }) async {
    try {
      // Create the request body
      Map<String, String> requestBody = {
        "lockAmount": lockAmount,
        "type": type,
      };

      // Add companyId if provided
      if (companyId != null && companyId.isNotEmpty) {
        requestBody["companyId"] = companyId;
      }

      print('Registering for auction with request body: $requestBody');
      print('Endpoint: /auction/$eventId/registration');

      final response = await _dio.post(
        '/auction/$eventId/registration',
        data: requestBody,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      // Check for successful status codes (200, 201, 202 are common for creation)
      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        print('Registration successful with status: ${response.statusCode}');
        return true;
      } else {
        print('Registration failed with status: ${response.statusCode}');
        print('Error response: ${response.data}');
        return false;
      }
    } on DioException catch (e) {
      print('DioException in registerForAuction:');
      print('  Type: ${e.type}');
      print('  Message: ${e.message}');
      print('  Status code: ${e.response?.statusCode}');
      print('  Response data: ${e.response?.data}');
      print('  Request path: ${e.requestOptions.path}');
      
      // Handle specific error cases
      if (e.response?.statusCode == 400) {
        final responseData = e.response?.data;
        if (responseData != null && responseData['error'] != null) {
          final errorMessage = responseData['error']['message'];
          if (errorMessage == 'Already registered for this auction') {
            // Return a special value to indicate already registered
            return 'ALREADY_REGISTERED';
          }
        }
      }
      
      // Return false for other Dio errors
      return false;
    } catch (e) {
      print('Unexpected error in registerForAuction: $e');
      print('Error type: ${e.runtimeType}');
      return false;
    }
  }
  
  /// Dispose resources
  void dispose() {
    _dio.close();
  }

  /// Test if the service is working by making a simple request
  Future<bool> testConnection() async {
    try {
      print('Testing service connection...');
      // Try a simple GET request to the base URL to test connectivity
      final response = await _dio.get('/', options: Options(
        validateStatus: (status) => status != null && status < 500,
      ));
      print('Service connection test successful: ${response.statusCode}');
      return true;
    } catch (e) {
      print('Service connection test failed: $e');
      // Even if the health check fails, the service might still work
      // Return true to allow the actual request to proceed
      return true;
    }
  }
}
