import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/io.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shaerylproject/utils/constants/constants.dart';

/// V1 Auction Socket Service - Based on working original implementation
/// Handles real-time WebSocket connections for auction updates
class AuctionSocketServiceV1 with ChangeNotifier {
  final String auctionId;
  final String apiUrl;
  
  IOWebSocketChannel? _webSocketChannel;
  Map<String, dynamic>? wsBidHistory;
  Map<String, dynamic>? wsAuctionDetails;
  
  bool isLoading = true;
  bool isDisposed = false;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  Timer? _pingTimer;
  




  // Callbacks for real-time updates
  Function(Map<String, dynamic>)? onAuctionDataReceived;
  Function(Map<String, dynamic>)? onBidHistoryReceived;
  Function(String)? onError;
  Function()? onConnected;
  Function()? onDisconnected;
  
  AuctionSocketServiceV1({
    required this.auctionId,
    required this.apiUrl,
    this.onAuctionDataReceived,
    this.onBidHistoryReceived,
    this.onError,
    this.onConnected,
    this.onDisconnected,
  }) {
    debugPrint("WebSocket: === CONSTRUCTOR CALLED ===");
    debugPrint("WebSocket: auctionId: $auctionId");
    debugPrint("WebSocket: apiUrl: $apiUrl");
    debugPrint("WebSocket: About to call _initializeWebSocket...");
    // Initialize WebSocket connection immediately like the working original
    _initializeWebSocket();
    debugPrint("WebSocket: _initializeWebSocket() called from constructor");
  }

  /// Initialize WebSocket with new URL for bid increments (when user is authenticated and approved)
  void initializeForBidIncrements() async {
    _reconnectAttempts = 0; // Reset reconnect attempts on successful connection

    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? retrievedToken = preferences.getString("token");
    debugPrint("WebSocket: Token for bid increments=====$retrievedToken");

    if (retrievedToken == null || retrievedToken.isEmpty) {
      debugPrint("WebSocket: Cannot establish bid increments WebSocket connection without a token!");
      return;
    }

    try {
      // Use the new WebSocket URL specifically for bid increments
      final uri = Uri.parse('wss://asn-api-uat.shaeryldatatech.in/?token=$retrievedToken');
      printMyLog("Connecting to bid increments WebSocket at $uri");
      _webSocketChannel = IOWebSocketChannel.connect(uri);

      // Connected
      _startPingTimer();

      _webSocketChannel?.stream.listen((event) {
        printMyLog("Received bid increments message: $event");
        _onMessageReceived(event);
      }, onError: (error) {
        printMyLog('Bid increments WebSocket error: $error');
        _reconnect();
      }, onDone: () {
        printMyLog('Bid increments WebSocket connection closed.');
        _reconnect();
      });

      _subscribeToAuction();
    } catch (e) {
      printMyLog("Bid increments WebSocket connection failed: $e");
      _reconnect();
    }
  }

  IOWebSocketChannel? get getSocketChannel => _webSocketChannel;
  Map<String, dynamic>? get getBidHistory => wsBidHistory;
  Map<String, dynamic>? get getAuctionDetails => wsAuctionDetails;
  bool get getIsLoading => isLoading;
  bool get isConnected => _webSocketChannel != null && !isDisposed;

  /// Check and log WebSocket connection status
  void debugConnectionStatus() {
    debugPrint("WebSocket: === CONNECTION STATUS DEBUG ===");
    debugPrint("WebSocket: _webSocketChannel: ${_webSocketChannel != null}");
    debugPrint("WebSocket: isDisposed: $isDisposed");
    debugPrint("WebSocket: isConnected: $isConnected");
    debugPrint("WebSocket: isLoading: $isLoading");
    debugPrint("WebSocket: _reconnectAttempts: $_reconnectAttempts");
    debugPrint("WebSocket: auctionId: $auctionId");
    debugPrint("WebSocket: apiUrl: $apiUrl");
    debugPrint("WebSocket: === END CONNECTION STATUS DEBUG ===");
  }

  /// Initialize WebSocket connection - using the working approach
  void _initializeWebSocket() async {
    _reconnectAttempts = 0; // Reset reconnect attempts on successful connection

    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? retrievedToken = preferences.getString("token");
    debugPrint("WebSocket: Token=====$retrievedToken");

    if (retrievedToken == null || retrievedToken.isEmpty) {
      debugPrint("WebSocket: Cannot establish WebSocket connection without a token!");
      return;
    }

    // try {
    //   final uri = Uri.parse('wss://${apiUrl.split("//")[1]}?token=$retrievedToken');
    //   debugPrint("WebSocket: Connecting to WebSocket at $uri");
    //   _webSocketChannel = IOWebSocketChannel.connect(uri);

    //   // Connected
    //   _startPingTimer();
    //   _startActivityMonitoring(); // Start monitoring WebSocket activity

    //   _webSocketChannel?.stream.listen((event) {
    //     debugPrint("WebSocket: Raw event received: $event");
    //     _onMessageReceived(event);
    //   }, onError: (error) {
    //     debugPrint('WebSocket error: $error');
    //     _reconnect();
    //   }, onDone: () {
    //     debugPrint('WebSocket connection closed.');
    //     _reconnect();
    //   });

    //   _subscribeToAuction();
    // } catch (e) {
    //   debugPrint("WebSocket connection failed: $e");
    //   _reconnect();
    // }
      try {
        final uri = Uri.parse('wss://${apiUrl.split("//")[1]}?token=$retrievedToken');
        printMyLog("Connecting to WebSocket at $uri");
        _webSocketChannel = IOWebSocketChannel.connect(uri);

      // Connected
      _startPingTimer();

      _webSocketChannel?.stream.listen((event) {
        printMyLog("Received message: $event");
        _onMessageReceived(event);
      }, onError: (error) {
        printMyLog('WebSocket error: $error');
        _reconnect();
      }, onDone: () {
        printMyLog('WebSocket connection closed.');
        _reconnect();
      });

      _subscribeToAuction();
    } catch (e) {
      printMyLog("WebSocket connection failed: $e");
      _reconnect();
    }
  }

  /// Subscribe to auction updates - using the working original format
  void _subscribeToAuction() {
    debugPrint("WebSocket: _subscribeToAuction() called");
    debugPrint("WebSocket: _webSocketChannel is null: ${_webSocketChannel == null}");
    
    if (_webSocketChannel != null) {
      final subscriptionData = {
        'action': 'subscribe',
        'subscriptionType': 'auction',
        'subscriptionId': auctionId,
      };
      debugPrint("WebSocket: Subscription data: $subscriptionData");
      debugPrint("WebSocket: About to send subscription message...");
      
      try {
        _webSocketChannel?.sink.add(jsonEncode(subscriptionData));
        debugPrint("WebSocket: Subscription message sent to server");
        debugPrint("WebSocket: Subscribed to auction with ID: $auctionId");
      } catch (e) {
        debugPrint("WebSocket: ERROR sending subscription message: $e");
      }
    } else {
      debugPrint("WebSocket: ERROR - Cannot subscribe, _webSocketChannel is null!");
    }
    debugPrint("WebSocket: _subscribeToAuction() completed");
  }

  /// Handle received WebSocket messages - using the working original logic
  void _onMessageReceived(String message) {
    debugPrint("WebSocket: _onMessageReceived() called with message: $message");
    
    // Track message activity
    _lastMessageReceived = true;
    _lastMessageTime = DateTime.now();
    debugPrint("WebSocket: Message activity tracked - last message at: $_lastMessageTime");
    
    if (isDisposed) {
      debugPrint("WebSocket: Service is disposed, ignoring message");
      return;
    }
    
    try {
      Map<String, dynamic> data = json.decode(message);
      debugPrint("WebSocket: Received message: $data");

      if (data['type'] == 'auctionData' && data['data'] != null) {
        // Handle auction data
        if (data['data']['bidIncrements'] != null && data['data']['bidIncrements'].isNotEmpty) {
          List<Map<String, dynamic>> bidIncrements = [];
          for (var increment in data['data']['bidIncrements']) {
            bidIncrements.add({'value': increment, 'label': increment});
          }
          data['data']['bidIncrements'] = bidIncrements;
        }
        wsAuctionDetails = data['data'];
        
        // Always notify listeners about auction data
        onAuctionDataReceived?.call(wsAuctionDetails!);
        notifyListeners();
        
      } else if (data['data'] != null && data['data']['bidHistory'] != null && data['data']['bidHistory']['rows'] != null) {
        // Handle bid history
        wsBidHistory = data['data']['bidHistory'];
        onBidHistoryReceived?.call(wsBidHistory!);
        notifyListeners();
      }
      
    } catch (e) {
      debugPrint("WebSocket: Error parsing WebSocket message: $e");
    }
  }

  /// Start ping timer to keep connection alive
  void _startPingTimer() {
    debugPrint("WebSocket: _startPingTimer() called");
    _pingTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (_webSocketChannel != null && !isDisposed) {
        _webSocketChannel?.sink.add(jsonEncode({'action': 'ping'}));
        debugPrint("WebSocket: Sent ping message");
      }
    });
    debugPrint("WebSocket: _startPingTimer() completed");
  }
  
  /// Handle WebSocket reconnection - using the working original approach
  void _reconnect() {
    if (isDisposed || _reconnectAttempts >= _maxReconnectAttempts) return;
    _reconnectAttempts++;

    int delaySeconds = _reconnectAttempts * 2; // Exponential backoff
    debugPrint("WebSocket: Attempting to reconnect in $delaySeconds seconds... (Attempt $_reconnectAttempts)");

    Future.delayed(Duration(seconds: delaySeconds), () {
      if (!isDisposed) {
        _initializeWebSocket();
      }
    });
  }

  /// Manually reconnect WebSocket
  void reconnect() {
    if (isDisposed) return;
    _reconnectAttempts = 0;
    _initializeWebSocket();
  }

  /// Get authentication status for debugging
  Future<Map<String, dynamic>> getAuthenticationStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      
      return {
        'hasToken': token != null && token.isNotEmpty,
        'tokenLength': token?.length ?? 0,
        'isConnected': isConnected,
        'isLoading': isLoading,
        'reconnectAttempts': _reconnectAttempts,
      };
    } catch (e) {
      return {
        'hasToken': false,
        'tokenLength': 0,
        'isConnected': false,
        'isLoading': false,
        'reconnectAttempts': _reconnectAttempts,
        'error': e.toString(),
      };
    }
  }

  /// Test WebSocket connection manually
  Future<void> testConnection() async {
    debugPrint("WebSocket: === TESTING CONNECTION ===");
    debugPrint("WebSocket: Current state:");
    debugConnectionStatus();
    
    if (_webSocketChannel == null) {
      debugPrint("WebSocket: No WebSocket channel available");
      return;
    }
    
    try {
      debugPrint("WebSocket: Testing connection by sending ping...");
      _webSocketChannel?.sink.add(jsonEncode({'action': 'ping', 'test': true}));
      debugPrint("WebSocket: Ping sent successfully");
      
      // Wait a moment to see if we get any response
      await Future.delayed(const Duration(seconds: 2));
      debugPrint("WebSocket: Connection test completed");
    } catch (e) {
      debugPrint("WebSocket: Error testing connection: $e");
    }
  }

  /// Force a test message to check if the stream listener is working
  void forceTestMessage() {
    debugPrint("WebSocket: === FORCE TEST MESSAGE ===");
    if (_webSocketChannel != null && !isDisposed) {
      try {
        final testMessage = {
          'action': 'force_test',
          'message': 'Force test message',
          'timestamp': DateTime.now().toIso8601String(),
        };
        debugPrint("WebSocket: Sending force test message: $testMessage");
        _webSocketChannel?.sink.add(jsonEncode(testMessage));
        debugPrint("WebSocket: Force test message sent");
      } catch (e) {
        debugPrint("WebSocket: Error sending force test message: $e");
      }
    } else {
      debugPrint("WebSocket: Cannot send force test message - WebSocket not connected or service disposed");
    }
  }

  /// Check if WebSocket is actually connected and can send messages
  void checkConnectionHealth() {
    debugPrint("WebSocket: === CONNECTION HEALTH CHECK ===");
    debugPrint("WebSocket: _webSocketChannel exists: ${_webSocketChannel != null}");
    debugPrint("WebSocket: isDisposed: $isDisposed");
    debugPrint("WebSocket: isConnected: $isConnected");
    
    if (_webSocketChannel != null && !isDisposed) {
      try {
        // Try to send a simple ping to test connection
        final pingMessage = {'action': 'ping', 'health_check': true};
        debugPrint("WebSocket: Sending health check ping: $pingMessage");
        _webSocketChannel?.sink.add(jsonEncode(pingMessage));
        debugPrint("WebSocket: Health check ping sent successfully");
      } catch (e) {
        debugPrint("WebSocket: ERROR sending health check ping: $e");
      }
    } else {
      debugPrint("WebSocket: Cannot send health check - WebSocket not available");
    }
  }

  /// Manually test the subscription to see if the server responds
  void testSubscription() {
    debugPrint("WebSocket: === TESTING SUBSCRIPTION ===");
    if (_webSocketChannel != null && !isDisposed) {
      try {
        final subscriptionData = {
          'action': 'subscribe',
          'subscriptionType': 'auction',
          'subscriptionId': auctionId,
        };
        debugPrint("WebSocket: Sending test subscription: $subscriptionData");
        _webSocketChannel?.sink.add(jsonEncode(subscriptionData));
        debugPrint("WebSocket: Test subscription sent");
        
        // Wait a moment to see if we get any response
        Future.delayed(const Duration(seconds: 3), () {
          debugPrint("WebSocket: Test subscription completed - check if any messages were received");
        });
      } catch (e) {
        debugPrint("WebSocket: ERROR sending test subscription: $e");
      }
    } else {
      debugPrint("WebSocket: Cannot test subscription - WebSocket not available");
    }
  }

  /// Check if WebSocket is supported (always true for this implementation)
  bool get isWebSocketSupported => true;

  /// Monitor WebSocket activity and detect if no data is being sent
  bool _lastMessageReceived = false;
  DateTime? _lastMessageTime;
  Timer? _activityMonitorTimer;
  
  /// Start monitoring WebSocket activity
  void _startActivityMonitoring() {
    _activityMonitorTimer = Timer.periodic(Duration(seconds: 10), (timer) {
      _checkWebSocketActivity();
    });
  }
  
  /// Check if WebSocket is actively receiving data
  void _checkWebSocketActivity() {
    if (_webSocketChannel == null || isDisposed) return;
    
    debugPrint("WebSocket: === ACTIVITY MONITORING ===");
    debugPrint("WebSocket: Last message received: $_lastMessageReceived");
    debugPrint("WebSocket: Last message time: $_lastMessageTime");
    debugPrint("WebSocket: Time since last message: ${_getTimeSinceLastMessage()}");
    
    // If no message received for more than 30 seconds, flag as inactive
    final secondsSinceLastMessage = _getTimeSinceLastMessageInSeconds();
    if (_lastMessageTime != null && secondsSinceLastMessage > 30) {
      debugPrint("WebSocket: WARNING - No messages received for ${_getTimeSinceLastMessage()} seconds!");
      debugPrint("WebSocket: WebSocket may be inactive or disconnected");
      
      // Try to send a ping to check if connection is alive
      _sendTestPing();
    }
  }
  
  /// Get time since last message was received in seconds
  int _getTimeSinceLastMessageInSeconds() {
    if (_lastMessageTime == null) return -1; // -1 means never
    final difference = DateTime.now().difference(_lastMessageTime!);
    return difference.inSeconds;
  }
  
  /// Get time since last message was received as formatted string
  String _getTimeSinceLastMessage() {
    if (_lastMessageTime == null) return "Never";
    final seconds = _getTimeSinceLastMessageInSeconds();
    return "$seconds seconds";
  }
  
  /// Send a test ping to check connection
  void _sendTestPing() {
    if (_webSocketChannel != null && !isDisposed) {
      try {
        final pingMessage = {
          'action': 'ping',
          'timestamp': DateTime.now().toIso8601String(),
          'test': true
        };
        _webSocketChannel?.sink.add(jsonEncode(pingMessage));
        debugPrint("WebSocket: Test ping sent to check connection");
      } catch (e) {
        debugPrint("WebSocket: ERROR sending test ping: $e");
        debugPrint("WebSocket: Connection may be broken - attempting reconnect");
        _reconnect();
      }
    }
  }
  
  /// Check if WebSocket is actually sending/receiving data
  bool get isWebSocketActive => _lastMessageReceived && _lastMessageTime != null;
  
  /// Get detailed connection status including activity
  Map<String, dynamic> getConnectionStatus() {
    return {
      'isConnected': isConnected,
      'isActive': isWebSocketActive,
      'lastMessageReceived': _lastMessageReceived,
      'lastMessageTime': _lastMessageTime?.toIso8601String(),
      'timeSinceLastMessage': _getTimeSinceLastMessage(),
      'webSocketChannelExists': _webSocketChannel != null,
      'isDisposed': isDisposed,
      'reconnectAttempts': _reconnectAttempts,
    };
  }

  @override
  void dispose() {
    isDisposed = true;
    
    if (_pingTimer != null) {
      _pingTimer!.cancel();
    }
    
    if (_activityMonitorTimer != null) {
      _activityMonitorTimer!.cancel();
    }
    
    if (_webSocketChannel != null) {
      _webSocketChannel!.sink.close();
    }
    
    super.dispose();
  }
}
