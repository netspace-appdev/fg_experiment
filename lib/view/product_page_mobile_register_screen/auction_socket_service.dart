import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shaerylproject/controller/product_controller/product_controller.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';

import 'package:web_socket_channel/io.dart';
import 'package:shared_preferences/shared_preferences.dart';

// class AuctionSocketService with ChangeNotifier {
//   final String auctionId;
//   final String apiUrl;
//   IOWebSocketChannel? _webSocketChannel;
//   Map<String, dynamic>? wsBidHistory;
//   Map<String, dynamic>? wsAuctionDetails;
//   String _dataToken = '';
//   bool isLoading = true;
//   bool isDisposed = false;

//   AuctionSocketService({required this.auctionId, required this.apiUrl}) {
//     // @214 start
//     _initializeWebSocket();
//     //@214 end
//   }
//   IOWebSocketChannel? get getSocketChannel => _webSocketChannel;
//   // Step 2: Initialize WebSocket
//   void _initializeWebSocket() async {
//     // await _initializeToken();
//     SharedPreferences preferences = await SharedPreferences.getInstance();
//     // _dataToken = preferences.getString("token") ?? "";
//     String? retrievedToken = preferences.getString("token");
//     printMyLog("token=====$_dataToken");
//     // if (_dataToken.isNotEmpty) {
//     if (retrievedToken!.isNotEmpty) {
//       try {
//         // final uri = Uri.parse('wss://${apiUrl.split("//")[1]}?token=$_dataToken');
//         final uri = Uri.parse('wss://${apiUrl.split("//")[1]}?token=$retrievedToken');
//         printMyLog("Connecting to WebSocket at $uri");
//         _webSocketChannel = IOWebSocketChannel.connect(uri);

//         print('Ram .... Connected');
//         // Step 3: Listen for WebSocket events
//         _webSocketChannel?.stream.listen((event) {
//           _onMessageReceived(event);
//         }, onError: (error) {
//           printMyLog('WebSocket error: $error');
//           _reconnect();
//         }, onDone: () {
//           printMyLog('WebSocket connection closed.');
//           // _reconnect();
//         });

//         _subscribeToAuction();
//       } catch (e) {
//         printMyLog("WebSocket connection failed: $e");
//         _reconnect(); // Attempt reconnection
//       }
//     } else {
//       printMyLog("Cannot establish WebSocket connection without a token!");
//     }
//   }

//   // Step 4: Subscribe to the auction
//   void _subscribeToAuction() {
//     if (_webSocketChannel != null) {
//       final subscriptionData = {
//         'action': 'subscribe',
//         'subscriptionType': 'auction',
//         'subscriptionId': auctionId,
//       };
//       _webSocketChannel?.sink.add(jsonEncode(subscriptionData));
//       printMyLog("Subscribed to auction with ID: $auctionId");
//     }
//   }

//   // Step 5: Handle received WebSocket messages
//   void _onMessageReceived(String message) {
//     if (isDisposed) return;
//     productController.isLoading.value = true;
//     Map<String, dynamic> data = json.decode(message);
//     printMyLog("Received message: $data");

//     if (data['type'] == 'auctionData' && data['data'] != null) {
//       // Parse auction data and notify listeners
//       if (data['data']['bidIncrements'] != null && data['data']['bidIncrements'].isNotEmpty) {
//         List<Map<String, dynamic>> bidIncrements = [];
//         for (var increment in data['data']['bidIncrements']) {
//           bidIncrements.add({'value': increment, 'label': increment});
//         }
//         data['data']['bidIncrements'] = bidIncrements;
//       }
//       wsAuctionDetails = data['data'];
//       productController.isLoading.value = false;
//       // Add this to propagate bid updates
//       if (wsAuctionDetails?['currentBidData'] != null) {
//         notifyListeners();
//       }
//       if (isDisposed) return;
//     } else if (data['data']['bidHistory'] != null && data['data']['bidHistory']['rows'] != null) {
//       // Parse bid history and notify listeners
//       wsBidHistory = data['data']['bidHistory'];
//       print('Ram .... wsBidHistory: $wsBidHistory');
//       productController.isLoading.value = false;

//       // notifyListeners();
//       if (!isDisposed) notifyListeners();
//     }
//   }

//   // Step 6: Handle WebSocket reconnection
//   void _reconnect() {
//     if (isDisposed) return;
//     printMyLog("Attempting to reconnect...");
//     // Future.delayed(const Duration(seconds: 1), () {
//     Future.delayed(const Duration(seconds: 5), () {
//       // Increase delay for reconnection
//       // _initializeWebSocket();
//       if (!isDisposed) {
//         _initializeWebSocket();
//       }
//     });
//   }

//   @override
//   void dispose() {
//     isDisposed = true;
//     _webSocketChannel?.sink.close();
//     super.dispose();
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/io.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuctionSocketService with ChangeNotifier {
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
  final ProductController productController;
  
  AuctionSocketService({required this.auctionId, required this.apiUrl, required this.productController}) {
    _initializeWebSocket();
  }

  IOWebSocketChannel? get getSocketChannel => _webSocketChannel;

  void _initializeWebSocket() async {
    _reconnectAttempts = 0; // Reset reconnect attempts on successful connection

    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? retrievedToken = preferences.getString("token");
    printMyLog("token=====$retrievedToken");

    if (retrievedToken == null || retrievedToken.isEmpty) {
      printMyLog("Cannot establish WebSocket connection without a token!");
      return;
    }

    try {
      final uri = Uri.parse('wss://${apiUrl.split("//")[1]}?token=$retrievedToken');
      printMyLog("Connecting to WebSocket at $uri");
      _webSocketChannel = IOWebSocketChannel.connect(uri);

      // Connected
      _startPingTimer();

      _webSocketChannel?.stream.listen((event) {

        printMyLog("Received message: $event");

        print("step ws serv==>4");
        if (event is List<int>) {
          event = String.fromCharCodes(event);
        }
        print("event step ws serv========>$event");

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

  void _startPingTimer() {
    _pingTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (_webSocketChannel != null && !isDisposed) {
        _webSocketChannel?.sink.add(jsonEncode({'action': 'ping'}));
        printMyLog("Sent ping message");
      }
    });
  }

  void _subscribeToAuction() {
    if (_webSocketChannel != null) {
      final subscriptionData = {
        'action': 'subscribe',
        'subscriptionType': 'auction',
        'subscriptionId': auctionId,
      };
      printMyLog("subscriptionData=${subscriptionData}");
      _webSocketChannel?.sink.add(jsonEncode(subscriptionData));
      printMyLog("Subscribed to auction with ID: $auctionId");
    }
  }

  void _onMessageReceived(String message) {
    if (isDisposed) return;
    productController.isLoading.value = true;

    try {
      Map<String, dynamic> data = json.decode(message);
      printMyLog("Received message: $data");

      if (data['type'] == 'auctionData' && data['data'] != null) {
        if (data['data']['bidIncrements'] != null && data['data']['bidIncrements'].isNotEmpty) {
          List<Map<String, dynamic>> bidIncrements = [];
          for (var increment in data['data']['bidIncrements']) {
            bidIncrements.add({'value': increment, 'label': increment});
          }
          data['data']['bidIncrements'] = bidIncrements;
        }
        wsAuctionDetails = data['data'];
        productController.isLoading.value = false;

        if (wsAuctionDetails?['currentBidData'] != null) {
          notifyListeners();
        }
      } else if (data['data']['bidHistory'] != null && data['data']['bidHistory']['rows'] != null) {
        wsBidHistory = data['data']['bidHistory'];
        // wsBidHistory updated
        productController.isLoading.value = false;

        if (!isDisposed) notifyListeners();
      }
    } catch (e) {
      printMyLog("Error parsing WebSocket message: $e");
    }
  }

  void _reconnect() {
    if (isDisposed || _reconnectAttempts >= _maxReconnectAttempts) return;
    _reconnectAttempts++;

    int delaySeconds = _reconnectAttempts * 2; // Exponential backoff
    printMyLog("Attempting to reconnect in $delaySeconds seconds... (Attempt $_reconnectAttempts)");

    Future.delayed(Duration(seconds: delaySeconds), () {
      if (!isDisposed) {
        _initializeWebSocket();
      }
    });
  }

  @override
  void dispose() {
    isDisposed = true;
    _pingTimer?.cancel(); // Cancel the ping timer
    _webSocketChannel?.sink.close();
    super.dispose();
  }
}



//
// class AuctionPage extends StatelessWidget {
//   final String auctionId = '1629'; // Example auction ID
//   final String apiUrl = baseUri; // Replace with your API URL
//
//   const AuctionPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (_) => AuctionSocketService(auctionId: auctionId, apiUrl: apiUrl),
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('Auction Details'),
//         ),
//         body: Consumer<AuctionSocketService>(
//           builder: (context, auctionService, child) {
//             if (auctionService.wsAuctionDetails != null) {
//               // Assuming wsAuctionDetails is a Map
//               var auctionDetails = auctionService.wsAuctionDetails;
//               var bidIncrements = auctionDetails?['bidIncrements'];
//
//               return SingleChildScrollView(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Auction Details:',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(auctionDetails.toString()),
//                     const SizedBox(height: 16),
//
//                     // Displaying Bid Increments
//                     const Text(
//                       'Bid Increments:',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     bidIncrements != null && bidIncrements.isNotEmpty
//                         ? ListView.builder(
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       itemCount: bidIncrements.length,
//                       itemBuilder: (context, index) {
//                         return ListTile(
//                           title: Text('Increment: ${bidIncrements[index]}'),
//                         );
//                       },
//                     )
//                         : const Text('No bid increments available'),
//
//                     const SizedBox(height: 16),
//                     const Text(
//                       'Bid History:',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     auctionService.wsBidHistory != null
//                         ? ListView.builder(
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       itemCount: auctionService.wsBidHistory?['rows'].length ?? 0,
//                       itemBuilder: (context, index) {
//                         var bid = auctionService.wsBidHistory?['rows'][index];
//                         return ListTile(
//                           title: Text('Bid Amount: ${bid['bidAmount']}'),
//                           subtitle: Text(
//                             'Bidder: ${bid['userId']} - Time: ${bid['createdAt']}',
//                           ),
//                         );
//                       },
//                     )
//                         : const Text('No bid history available'),
//                   ],
//                 ),
//               );
//             }
//
//             return const Center(child: Text('No auction data available'));
//           },
//         ),
//       ),
//     );
//
//
//
//
//   }
// }
