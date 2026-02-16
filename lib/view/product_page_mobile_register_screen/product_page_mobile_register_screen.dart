import 'dart:async';
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart' as getX;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shaerylproject/controller/auction_controller/auction_mobile_controller.dart';
import 'package:shaerylproject/model/auction_lot_numbers_id_model/auction_lot_numbers_id_model.dart';
import 'package:shaerylproject/model/get_lot_numbers_detail_model/get_lot_numbers_detail_model.dart';
import 'package:shaerylproject/utils/widgets/common_footer_side.dart';
import 'package:shaerylproject/controller/product_controller/product_controller.dart';
// import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_register_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:toastification/toastification.dart';
import '../../controller/home_controller/home_controller.dart';
import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/button.dart';
// import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import '../view_image_list_and_zoom_screen/view_image_list_and_zoom_screen.dart';
import 'auction_socket_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shaerylproject/utils/widgets/common_app_bar.dart' as commonAppBar;
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_register_form_screen.dart' as registerForm;
// final ProductController productController = Get.put(ProductController());
List<String>? arr;
// String? currentUsertNumbeLor;
String? currentUserLotNumber;
class ProductPageMobileRegister extends StatefulWidget {
  final String? endTime;
  final String? refNo;
  final String? id;
  final String? assetId;
  final String? auctionId;
  final String? currentLotNumber;
  final String? status;
  final int? cardIndex;
  // final String? selectedCalendar;

    const ProductPageMobileRegister({
    super.key,
    this.refNo,
    this.id,
    this.assetId,
    this.endTime,
    this.auctionId,
    this.currentLotNumber,
    this.status,
    this.cardIndex
    // this.selectedCalendar,
  });

  @override
  State<ProductPageMobileRegister> createState() => _ProductPageMobileRegisterState();
}

class _ProductPageMobileRegisterState extends State<ProductPageMobileRegister> {
  final HomePageController homePageController = Get.put(HomePageController());
  AuctionController auctionController = Get.put(AuctionController());
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ProductController productController = Get.put(ProductController(), tag: UniqueKey().toString());
  // late Timer _timer;
  Timer _timer = Timer.periodic(const Duration(seconds: 1), (timer) {});
  String? previous;
  String? next;
  String? token;
  final _scrollController2 = ScrollController();
  bool isNavigating = false;
  bool _isDisposed = false;
 double _lastScrollOffset = 0.0;
  String? _currentLotNumber;
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      // if (mounted) {
      //   // Check if the widget is still in the widget tree
      //   await _determineButtonText();
      //   setState(() {});
      // }
      if (_isDisposed) {
        timer.cancel();
        return;
      }
    await _determineButtonText();
    });
  }

  @override
  void dispose()  {
    // SharedPreferences preferences = await SharedPreferences.getInstance();
    _timer.cancel();
    _scrollController.dispose();
    _scrollController2.dispose();
    productController.removeStatusValue(widget.id);
    // await preferences.remove("routeName");
    // await preferences.remove("routeName2");
    // Save the current auctionId before navigating
     _isDisposed = true;
     Get.delete<ProductController>();
    super.dispose();
    // Run async cleanup without blocking dispose
    Future.microtask(() async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove("routeName");
      await prefs.remove("routeName2");
    });
  }

  
  Map<String, dynamic> getPrevAndNext(List<String> arr, String value) {
    if (int.tryParse(value) == null) {
      printMyLog('Invalid value: $value');
      return {'previous': null, 'next': null};
    }

    // 🔹 Convert only valid numbers & sort them
    List<String> validArr = arr.where((item) => int.tryParse(item) != null).toList();
    validArr.sort((a, b) => int.parse(a).compareTo(int.parse(b))); // Ensure correct order

    int index = validArr.indexOf(value); // Find the index of the current value

    if (index == -1) {
      printMyLog("Value not found in list: $value");
      return {'previous': null, 'next': null};
    }

    String? previous = (index > 0) ? validArr[index - 1] : null; // Get previous lot
    String? next = (index < validArr.length - 1) ? validArr[index + 1] : null; // Get next lot

    printMyLog("Previous Lot: $previous, Next Lot: $next");

    return {'previous': previous, 'next': next};
  }

  nextPrevImage({bool fromNext = true}) {
    var list = productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData ?? [];

    if (fromNext) {
      if (productController.selectedImageIndex.value < list.length) {
        productController.selectedImageIndex.value = productController.selectedImageIndex.value + 1;
      }
    } else {
      if (productController.selectedImageIndex.value > 0) {
        productController.selectedImageIndex.value = productController.selectedImageIndex.value - 1;
      }
    }
  }

  Future<void> _determineButtonText() async {
    if (_isDisposed) return;
    SharedPreferences preferences = await SharedPreferences.getInstance();
    // if (_isDisposed) return;
    String userID = preferences.getString("UserID") ?? '';
    printMyLog('1======>${productController.statusValue.value}');
    printMyLog('userID======>$userID');
    token = preferences.getString("token") ?? '';
    printMyLog("Token1===$token");
    bool isTokenExpired = await homePageController.isTokenExpired();
    debugPrint("_isDisposed: $_isDisposed, mounted: $mounted, isTokenExpired: $isTokenExpired, token: $token, userID: $userID");
    if (_isDisposed) return;
    if (!mounted) return;
    setState(() {debugPrint("Setting button text productController.statusValue.value ${productController.statusValue.value}");
     debugPrint("productController.statusValue.value : ${productController.statusValue.value}");
      if (productController.statusValue.value == "Pending") {
        buttonText = "Pending Admin Approval";
        productController.isLoading.value = false;
      } else {
        buttonText = (token!.isEmpty || userID.isEmpty || isTokenExpired) ? StringFile.signIn : StringFile.registerNow;
      }
    });
    // refreshPage();
  }

  Future<void> _handleButtonTap() async {debugPrint("Button tapped for the first time");
    SharedPreferences preferences = await SharedPreferences.getInstance();
    // The userID and token are stored in SharedPreferences, typically after a successful login.
    // Example (usually in your login logic):
    // await preferences.setString("UserID", userIdFromApi);
    // await preferences.setString("token", tokenFromApi);

    String userID = preferences.getString("UserID") ?? '';
    token = preferences.getString("token") ?? '';
    printMyLog("Token===$token");
    if (token!.isEmpty || userID.isEmpty || await homePageController.isTokenExpired()) {
      Get.toNamed(Pages.routeLoginPage);

    } else {debugPrint("Button tapped for the second time");
      Get.toNamed(
        Pages.routeProductPageRegisterForm,
        arguments: {
          'eventId': widget.id,
          'determineButtonTextCallback': _determineButtonText,
        },
      )?.then(
        (value) {
          refreshPage();
          productController.getAuctionLotNumbersIdCall(widget.auctionId).then((_) {
            // Ensure arr is populated from the API response
            arr = productController.auctionLotNumbersIdModel.value.data?.lotNumbers ?? [];
            if (arr != null && (arr?.isNotEmpty ?? false)) {
              // If currentLotNumber is empty, set it to the first lot in the array
              if (currentUserLotNumber == null || (currentUserLotNumber?.isEmpty ?? true)) {
                currentUserLotNumber = arr?.first; // Set to the first lot if currentLotNumber is not available
              }

              // Now call the API to get the lot number details
              productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime, '_handleButtonTap', productController.previousAuctionId?.value ?? '');
              print("SiyaRam : productController.getLotNumberUserDetail call 1");
            }
            // Set isActive to true after processing the data
            setState(() {
              _determineButtonText();
            });
            productController.isLoading.value = true;
          });
        },
      );
    }
  }

  String formatBidAmount(String bidAmount) {
    double amount = double.tryParse(bidAmount) ?? 0.0;

    NumberFormat formatter = NumberFormat('#,###');

    return '\$${formatter.format(amount)}';
  }

 // Placeholder for loading state
Widget _buildPlaceholder() {
  return Container(
    height: 361.h,
    width: double.infinity,
    color: Colors.white,
    child: const Center(child: CircularProgressIndicator()),
  );
}

// Safely clear cache (Prevents null error)
Future<void> _clearImageCache(String? url) async {
  if (url != null && url.isNotEmpty) { //  Check for null before using
    await CachedNetworkImage.evictFromCache(url);
  }
}

Widget _buildStableCachedImage(String imageUrl) {
  return CachedNetworkImage(
    key: ValueKey(imageUrl), 
    imageUrl: imageUrl,
    fit: BoxFit.cover,
    fadeInDuration: const Duration(milliseconds: 300), 
    placeholder: (context, url) => _buildPlaceholder(),
    errorWidget: (context, url, error) => const Icon(Icons.error),
  );
}

  @override
  void initState() {
    super.initState();
    productController.isLoading.value = true;
     _currentLotNumber = widget.currentLotNumber;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      productController.isLoading.value = true;
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _startAnimating();
        }
      });
      await productController.getAuctionRegistration(widget.id);
       productController.statusValue.value = '';
      await _determineButtonText();
      productController.isLoading.value = true;
      _initializePage();
      printMyLog("token===>$token");
      await _determineButtonText();
      await _loadUserID(widget.id);
      _startTimer();
      currentUserLotNumber = productController.currentUserLotNumber?.value;
      // currentUserLotNumber = widget.currentLotNumber ?? '';
      currentUserLotNumber = _currentLotNumber  ?? '';
      printMyLog('productController.statusValue.value${productController.statusValue.value}');
      productController.isStep2Active.value = false;
      productController.myBidsValue.value = false;
      productController.isTaxesInfoVisible.value = false;
      productController.isPriceInfoVisible.value = false;
      productController.auctionId!.value = widget.auctionId!;
      debugPrint("productController.auctionId!.value${productController.auctionId!.value}");
      debugPrint("previous auction id ${productController.previousAuctionId?.value}");
     // 1. Create a method to serialize your route data
      Map<String, dynamic> serializeProductPageRoute({
        required String id,
        required String assetId,
        required String endTime,
        required String auctionId,
        required String currentLotNumber,
        required String status,
      }) {
        return {
          'route': 'ProductPageMobileRegister',
          'parameters': {
            'id': id,
            'assetId': assetId,
            'endTime': endTime,
            'auctionId': auctionId,
            'currentLotNumber': currentLotNumber,
            'status': status,
          }
        };
      }

      // 2. Store the route
      final SharedPreferences prefs = await SharedPreferences.getInstance();
     
      final routeData = serializeProductPageRoute(
        id: widget.id!,
        assetId: widget.assetId!,
        endTime: widget.endTime.toString(),
        auctionId: widget.auctionId!,
        // currentLotNumber: widget.currentLotNumber!,
        currentLotNumber: _currentLotNumber ?? '',
        status: widget.status!,
      );
      await prefs.setString('routeName',  Pages.routeProductPage);
      await prefs.setString('routeName2', jsonEncode(routeData));
    });
  }

  void _startAnimating() {
    // Method to reset scroll position if called later
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(10); // Reset scroll position to top
    }
  }

  @override
void didUpdateWidget(covariant ProductPageMobileRegister oldWidget) {
  super.didUpdateWidget(oldWidget);
  
  // Only reload if the lot number changed (same auction)
  if (widget.auctionId == oldWidget.auctionId && 
      widget.currentLotNumber != oldWidget.currentLotNumber) {
    _currentLotNumber = widget.currentLotNumber;
    _initializePage();
  }
}

  Future<void> _initializePage() async {
    // Reset controller state before loading new data
     _currentLotNumber = widget.currentLotNumber;
    // productController.getLotNumbersDetailModel.value = GetLotNumbersDetailModel();
    // productController.statusValue.value = '';
    // productController.isLoading.value = true;
  
  // Rest of your initialization code...
  // AuctionSocketService(auctionId: "${widget.id}", apiUrl: baseUri, productController: productController);

    AuctionSocketService(auctionId: "${widget.id}", apiUrl: baseUri,  productController: productController,);
    // Safely handle the `endTime` string from the API or widget
    printMyLog("date====${widget.endTime}");
    SharedPreferences preferences = await SharedPreferences.getInstance();
    // productController.statusValue.value =
    //     preferences.getString('status_${widget.id}') ?? '';
    printMyLog('1======>${productController.statusValue.value}');
    final endTimeStr = widget.endTime?.isNotEmpty == true ? widget.endTime : "${productController.getLotNumbersDetailModel.value.data?.auction?.endTime}";
    // Check if `endTimeStr` is null or empty
    if (endTimeStr == null || endTimeStr.isEmpty) {
      printMyLog("End time is missing");
      productController.endTime = DateTime.now(); // Default to current time if end time is missing
    } else {
      try {
        // Attempt to parse the end time
        productController.endTime = DateTime.parse(endTimeStr); // Handle invalid formats
      } catch (e) {
        printMyLog("Error parsing end time: $e");
        productController.endTime = DateTime.now();
      }
    }
    await productController.getAuctionRegistration(widget.id);
    await _determineButtonText();
    _loadUserID(widget.id);
    _startTimer();
    // currentUserLotNumber = widget.currentLotNumber ?? '';
     currentUserLotNumber = _currentLotNumber ?? '';
    await productController.getAuctionRegistration(widget.id);
    await _determineButtonText();
    if (!productController.isFetchingLotDetails.value) {
    productController.getAuctionLotNumbersIdCall(widget.auctionId).then((_) {
      // Ensure arr is populated from the API response
      arr = productController.auctionLotNumbersIdModel.value.data?.lotNumbers ?? [];
      debugPrint("Current lot number: $currentUserLotNumber");
      String route = preferences.getString("routeName") ?? "";
      debugPrint("Route name: $route");
      // if (arr != null && (arr?.isNotEmpty ?? false)) {
      if (arr != null && (arr?.isNotEmpty ?? false) && route != Pages.routeLoginPage) {
        // If currentLotNumber is empty, set it to the first lot in the array
        if (currentUserLotNumber == null || (currentUserLotNumber?.isEmpty ?? true)) {
          currentUserLotNumber = arr?.first; // Set to the first lot if currentLotNumber is not available
        }
      debugPrint("Current lot number: $currentUserLotNumber");
      debugPrint("Current id number: ${productController.getLotNumbersDetailModel.value.data?.auction?.id}");
        // Now call the API to get the lot number details
         // Reset controller state
        productController.isLoading.value = true;
        // productController.getLotNumbersDetailModel.value = GetLotNumbersDetailModel(); // or an empty model
        // productController.statusValue.value = '';
        // Reset controller state
        productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime, '_initializePage', productController.previousAuctionId?.value ?? '');
        print("SiyaRam : productController.getLotNumberUserDetail call 2");
      }
      // Set isActive to true after processing the data
    });
    }
  }

  String? buttonText;

  String userID = '';
  String currentBidDataUserId = '';
  String upperLimit = "";
  var acutionStatus = '';

  Future<void> _loadUserID(String? id) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? storedUpperLimit = preferences.getString('upperLimit_$id');
    setState(() {
      userID = preferences.getString("UserID") ?? '';
      upperLimit = storedUpperLimit ?? ""; 
      currentBidDataUserId = "${productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData?.userId}";
    });
    printMyLog('userID1====>$userID');
    printMyLog('currentBidDataUserId====>$currentBidDataUserId');
  }

  Future<void> refreshPage() async {
    // productController.statusValue.value;
    productController.getAuctionRegistration(widget.id);
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String s = preferences.getString('status_${widget.id}') ?? '';
    productController.statusValue.value = s;
    // Call this method after the API response
    _initializePage(); // This should be the method to refresh/reload data
  }
  
  @override
  Widget build(BuildContext context) {
      print("ProductPageMobileRegister build: ${DateTime.now()}");
    return ChangeNotifierProvider( 
      create: (_) => AuctionSocketService(auctionId: "${widget.id}", apiUrl: baseUri,  productController: productController,),
      child: WillPopScope(
        onWillPop: () async {
           SharedPreferences preferences = await SharedPreferences.getInstance();
           String route = preferences.getString("routeName") ?? "";
           debugPrint("routeName is: $route");
           if(route == Pages.routeProductPage){
            // Get.offAllNamed(Pages.routeAuction); 
             Get.offNamed(Pages.routeAuction);
            return false;
           }else{
            productController.statusValue.value = '';
            await productController.removeStatusValue(widget.id);
            productController.update();
            productController.selectedText.value = '';
            productController.isTaxesInfoVisible.value = false;
            productController.isPriceInfoVisible.value = false;
            debugPrint("Calling Get.back with cardIndex: ${widget.cardIndex}");
            Get.back(result: {
              'userId': widget.id,
              'cardIndex': widget.cardIndex,
            });
           _determineButtonText();
            return true;
           }
          // productController.statusValue.value = '';
          // await productController.removeStatusValue(widget.id);
          // if (!_isDisposed) {
          // productController.update();
          // }
          // // productController.update();
          // productController.selectedText.value = '';
          // productController.isTaxesInfoVisible.value = false;
          // productController.isPriceInfoVisible.value = false;
          // debugPrint("Calling Get.back with cardIndex: ${widget.cardIndex}");
          // Get.back(result: {
          //   'userId': widget.id,
          //   'cardIndex': widget.cardIndex,
          // });
          //  _determineButtonText();
          // return true;
        },
        child: Scaffold(
          backgroundColor: backgroundColor,
          key: _scaffoldKey,
          appBar: commonAppBar.CommonAppBar1(
            scaffoldKey: _scaffoldKey,
            scrollController: _scrollController,
          ),
          drawer: Drawer(
            width: double.infinity,
            backgroundColor: black131313,
            child: const commonAppBar.DrawerOpen(),
          ),
          body: GestureDetector(
            behavior: HitTestBehavior.opaque, // Detect taps anywhere
            onTap: () {
              if (productController.isTooltipVisible) {
                productController.hideTooltip(); // Close the tooltip when tapping anywhere
              }
              productController.isTaxesInfoVisible.value = false;
              productController.isPriceInfoVisible.value = false;
            },
            child: Obx(
              () { printMyLog("productController.isLoading.value======>${productController.isLoading.value}");
                return productController.isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : Consumer<AuctionSocketService>(
                        builder: (context, auctionService, child) {
                          // Assuming wsAuctionDetails is a Map
                          var auctionDetails = auctionService.wsAuctionDetails;
                          printMyLog("bidIncrements======>$auctionDetails");
                          var bidIncrements = auctionDetails?['bidIncrements'] ?? [];
                          printMyLog("bidIncrements======>$bidIncrements");
                          printMyLog("auctionDetails======>$auctionDetails");
                          var bid = auctionService.wsBidHistory?['rows'] ?? [];

                          ///Working code
                          final now = DateTime.now();
                         //@214
                          // var endTime = auctionDetails?['endTime'] ?? [];
                          // late DateTime endTime;
                            DateTime? endTime ;

                          String? endTimeString = auctionDetails?['endTime'];
                          printMyLog("endTimeString======>hfff-->$endTimeString");
                          if (endTimeString != null && endTimeString.isNotEmpty) {
                            endTime = DateTime.parse(endTimeString);
                          } else {
                            endTime = DateTime.now(); // Default value to avoid errors
                          }

                          final differenceSocket = endTime.difference(DateTime.now());
                          // print("Time Difference: $difference");
                          final difference = productController.endTime.difference(DateTime.now());
                          printMyLog("Now: $now");
                          printMyLog("End Time: ${productController.endTime}");
                          printMyLog("differenceSocket: $differenceSocket");
                          printMyLog("productController.endTime: ${productController.endTime}");


                          ///experiment 2
/*                          final now = DateTime.now().toUtc();

                          late DateTime endTime;
                          String? endTimeString = auctionDetails?['endTime'];
                          printMyLog("endTimeString======>$endTimeString");

                          if (endTimeString != null && endTimeString.isNotEmpty) {
                            // Parse and fix backend's -8hr offset
                            endTime = DateTime.parse(endTimeString).add(Duration(hours: 8));
                          } else {
                            endTime = now; // fallback
                          }

// Also adjust productController.endTime by +8h
                          final adjustedControllerEndTime = productController.endTime.add(Duration(hours: 3));

// Time difference calculations
                          final differenceSocket = endTime.difference(now);
                          final difference = adjustedControllerEndTime.difference(now);

// Logging
                          printMyLog("Now: $now");

                          printMyLog("productController.endTime: ${productController.endTime}");
                          printMyLog("adjustedControllerEndTime: $adjustedControllerEndTime");
                          printMyLog("Difference : $difference");

                          printMyLog("Now Local: ${now.toLocal()}");

                          printMyLog("productController.endTime (adjusted): ${adjustedControllerEndTime.toLocal()}");
                          printMyLog("Difference from productController.endTime: ${difference}");*/

                          // Track the latest user bid index and timestamp
                          int latestUserBidIndex = -1;
                          DateTime? latestUserBidTime;
                          
                          for (int i = 0; i < bid.length; i++) {
                            if (bid[i]['userId'] == userID) {
                              final bidTime = DateTime.parse(bid[i]['createdAt']);
                              if (latestUserBidTime == null || bidTime.isAfter(latestUserBidTime!)) {
                                latestUserBidTime = bidTime;
                                latestUserBidIndex = i;
                              }
                            }
                          }

                          // Get current bid from WebSocket first, fallback to controller
                          final currentBidData = auctionService.wsAuctionDetails?['currentBidData'] ?? productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData;

                          final currentBidAmount = currentBidData is Map ? currentBidData['bidAmount']?.toString() : currentBidData?.bidAmount?.toString() ?? productController.getLotNumbersDetailModel.value.data?.auction?.bidAmount?.toString() ?? '0';

                          // int? myMaxBid = bid
                          //     .where((bidItem) => bidItem['userId'] == userID)
                          //     .map<int?>((bidItem) => num.tryParse(bidItem['bidAmount'].toString())?.toInt())
                          //     .fold<int?>(null, (int? max, int? bidAmount) =>
                          //         (max == null || (bidAmount != null && bidAmount > max)) ? bidAmount : max
                          //     );

                          // int? otherMaxBid = bid
                          //     .where((bidItem) => bidItem['userId'] != userID)
                          //     .map<int?>((bidItem) => num.tryParse(bidItem['bidAmount'].toString())?.toInt())
                          //     .fold<int?>(null, (int? max, int? bidAmount) =>
                          //         (max == null || (bidAmount != null && bidAmount > max)) ? bidAmount : max
                          //     );
                          int myMaxBid = bid.where((bidItem) => bidItem['userId'] == userID).map<int?>((bidItem) => num.tryParse(bidItem['bidAmount'].toString())?.toInt()).fold<int>(0, (int max, int? bidAmount) => bidAmount != null && bidAmount > max ? bidAmount : max);

                          int otherMaxBid = bid.where((bidItem) => bidItem['userId'] != userID).map<int?>((bidItem) => num.tryParse(bidItem['bidAmount'].toString())?.toInt()).fold<int>(0, (int max, int? bidAmount) => bidAmount != null && bidAmount > max ? bidAmount : max);

                          //  final dynamicPhaseCount = auctionService.wsAuctionDetails?['dynamicPhaseCount'];
                          final int dynamicPhaseCount = (auctionService.wsAuctionDetails?['dynamicPhaseCount'] as int?) ?? 0;

                          String getReserveStatus() {
                            String? reservePrice = productController.getLotNumbersDetailModel.value.data?.auction?.reservePrice;
                            String? bidAmount = productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData?.bidAmount;
                            printMyLog('reservePrice (before parse): $reservePrice');
                            printMyLog('bidAmount (before parse): $bidAmount');
                            if (reservePrice == null) {
                              return '';
                            }
                            if (bidAmount == null) {
                              return 'Reserve Not Met';
                            }
                            if (productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData == null) {
                              return '';
                            }

                            if (reservePrice != null) {
                              reservePrice = reservePrice.trim().replaceAll(RegExp(r'[^\d]'), '');

                              bidAmount = bidAmount.trim().replaceAll(RegExp(r'[^\d]'), '');

                              int reservePriceValue = int.tryParse(reservePrice) ?? 0;
                              int bidAmountValue = int.tryParse(bidAmount) ?? 0;

                              printMyLog('Parsed reservePriceValue: $reservePriceValue');
                              printMyLog('Parsed bidAmountValue: $bidAmountValue');

                              if (bidAmountValue >= reservePriceValue) {
                                return 'Reserve Met';
                              } else {
                                return 'Reserve Not Met';
                              }
                            }
                            return '';
                          }

                          currentBidDataUserId = "${productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData?.userId}";
                          printMyLog('userID1====>$userID');
                          printMyLog('currentBidDataUserId====>$currentBidDataUserId');

                          double calculateAverage(String bidAmount, String upperLimit) {
                            double bid = double.tryParse(bidAmount) ?? 0.0;
                            double upper = double.tryParse(upperLimit) ?? 0.0;

                            return bid + ((bid * 6) / 100);
                          }
                        
                          String currentBidDataUserIdFromSocket = auctionDetails?['currentBidData']?['userId']?.toString() ?? "0";
                          

                          String? bidAmount = auctionDetails?['currentBidData']?['bidAmount']?.toString() ?? "0";
                          String? upperLimit = auctionDetails?['currentBidData']?['upperLimit']?.toString() ?? "0";
                          double parsedBidAmount = double.tryParse(bidAmount) ?? 0.00000;
                          
                          // String bidAmount = "${productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData?.bidAmount}";
                          // String upperLimit = "${productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData?.upperLimit}";
      
                          double average = calculateAverage(bidAmount, upperLimit);
                          printMyLog('bidAmount======>Ram$bidAmount');
                          printMyLog('upperLimit======>Ram$upperLimit');
               
                        // Caluclaion of avgerage when user is logout
                        final auctionData = productController.getLotNumbersDetailModel.value.data?.auction;
                        final currentBidDataFromAPI = auctionData?.currentBidData;
                        final bidAmountStr = currentBidDataFromAPI?.bidAmount?.toString() ?? '0';
                        final upperLimitStr = currentBidDataFromAPI?.upperLimit?.toString() ?? '0';
                        double averageFromAPI = 0.0;
                        if (currentBidData != null) {
                          averageFromAPI = calculateAverage(bidAmountStr, upperLimitStr);
                        }
                          // String displayMessage = (bidAmount == 'null' || bidAmount.isEmpty || upperLimit == 'null' || upperLimit.isEmpty) ? formatBidAmount("${productController.getLotNumbersDetailModel.value.data?.auction?.bidAmount}") : formatBidAmount('$average');
                         String displayMessage = (bidAmount == 'null' || bidAmount.isEmpty || bidAmount == '0' || upperLimit == 'null' || upperLimit.isEmpty || upperLimit == '0') ? formatBidAmount("${productController.getLotNumbersDetailModel.value.data?.auction?.bidAmount}") : formatBidAmount('$average');

                          print("bidAmount == 'null' ${bidAmount == 'null'}");
                          print("bidAmount.isEmpty  ${bidAmount.isEmpty }");
                          print("upperLimit == 'null' |${upperLimit == 'null'}");
                          print("upperLimit.isEmpty: ${upperLimit.isEmpty}");

                          var thumbnailUrl = productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.mainAssetUrl;
                          var imageUrl = thumbnailUrl == null || thumbnailUrl.isEmpty ? null : getImagePath(thumbnailUrl);
                          var selectedImage = productController.selectedImageUrl.isEmpty ? imageUrl : productController.selectedImageUrl.value;
                          String capitalizeWords(String text) {
                            if (text.isEmpty) return text;
                            return text
                                .split(' ') // Split the string into words
                                .map((word) => word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}') // Capitalize each word
                                .join(' '); // Join the words back into a single string
                          }
                          return SingleChildScrollView(
                            controller: _scrollController,
                            child: Obx(
                              () {
                                return Stack(
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                          child: Column(
                                            children: [
                                              verSpace(50.h),
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: InkWell(
                                                  onTap: () async {
                                                    productController
                                                        .statusValue.value = '';
                                                    await productController
                                                        .removeStatusValue(
                                                            widget.id);
                                                    productController.update();
                                                    Get.back();
                                                  },
                                                  child: Container(
                                                    padding: EdgeInsets.all(8.0),
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[200],
                                                      borderRadius: BorderRadius.circular(8.0),
                                                    ),
                                                    child: const Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(Icons.arrow_back_ios, color: Colors.black, size : 16),
                                                         SizedBox(width: 5),
                                                         Text('Back', style: TextStyle(fontSize: 16, color: Colors.black)),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              verSpace(5.h),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  InkWell(
                                                    // onTap: () async {
                                                    //   if (isNavigating) return; // prevent multiple rapid taps
                                                    //    isNavigating = true;
                                                    //   setState(() {
                                                    //     nextPrevImage(fromNext: false);
                                                    //      });
                                                    //     if (arr != null && arr!.isNotEmpty && currentUserLotNumber != null && currentUserLotNumber!.isNotEmpty) {
                                                    //       var result = getPrevAndNext(arr ?? [], currentUserLotNumber ?? '');
                                                    //       if (result['previous'] != null) {
                                                    //         currentUserLotNumber = result['previous']!;
                                                    //            productController.isPreviousNextIconClicked.value = true;
                                                    //         //  if (productController.isFetchingLotDetails.value) {
                                                    //         //   debugPrint("Ignored: Already fetching lot details");
                                                    //         //   return;
                                                    //         // }
                                                    //          if (currentUserLotNumber!.isNotEmpty || widget.auctionId != null || widget.auctionId!.isNotEmpty) {
                                                    //           //added
                                                    //           setState(() {
                                                    //             _currentLotNumber = result['next'] ?? result['previous'];
                                                    //             currentUserLotNumber = _currentLotNumber;
                                                    //           });
                                                    //            //added
                                                    //           await productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime, 'previous', productController.previousAuctionId?.value ?? '');
                                                    //           print("SiyaRam : productController.getLotNumberUserDetail call 3");
                                                    //         } 
                                                    //         // await productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime);
                                                           
                                                    //         productController.isLoading.value = true;
                                                    //         //  final newId = productController.getLotNumbersDetailModel.value.data!.auction?.id;
                                                    //         // Get.off(() => ProductPageMobileRegister(
                                                    //         //     key: UniqueKey(),
                                                    //         //     id: newId,
                                                    //         //     assetId: productController.getLotNumbersDetailModel.value.data!.auction?.assetEdition?.assetsData?.id,
                                                    //         //     endTime: productController.getLotNumbersDetailModel.value.data!.auction?.endTime.toString(),
                                                    //         //     auctionId:  productController.getLotNumbersDetailModel.value.data!.auction?.auctionId,
                                                    //         //     currentLotNumber: currentUserLotNumber,
                                                    //         //     status: productController.getLotNumbersDetailModel.value.data!.auction?.status,
                                                    //         //   ),);
                                                    //         // await Future.delayed(const Duration(milliseconds: 100));
                                                    //          // 1. Create a method to serialize your route data
                                       
                                                    //        final auctionData = productController.getLotNumbersDetailModel.value.data?.auction;
                                                    //         if (auctionData != null  && auctionData.id != null && auctionData.lotNumber == currentUserLotNumber) {
                                                    //           productController.isLoading.value = true;
                                                    //           productController.getLotNumbersDetailModel.value = GetLotNumbersDetailModel(); // or with default values
                                                    //           productController.statusValue.value = '';
                                                    //           Navigator.pushReplacement(
                                                    //             context,
                                                    //             MaterialPageRoute(
                                                    //               builder: (context) => ProductPageMobileRegister(
                                                    //                 key: UniqueKey(),
                                                    //                 id: auctionData.id,
                                                    //                 assetId: auctionData.assetEdition?.assetsData?.id,
                                                    //                 endTime: auctionData.endTime?.toString(),
                                                    //                 auctionId: auctionData.auctionId,
                                                    //                 currentLotNumber: currentUserLotNumber,
                                                    //                 status: auctionData.status,
                                                    //               ),
                                                    //             ),
                                                    //           );
                                                    //         } else {
                                                    //           debugPrint(" Auction data not ready. Lot: $currentUserLotNumber");
                                                    //         }
                                                    //       }
                                                    //     }
                                                    //   isNavigating = false;
                                                    //   printMyLog("Current lot number:  $currentUserLotNumber");
                                                    //   printMyLog("Current id number:  ${productController.getLotNumbersDetailModel.value.data!.auction?.id}");
                                                    // },
                                                   
                                                    onTap: () async {
                                                      if(auctionData == null){
                                                        print('Ram.... auctionData is null');
                                                      }
                                                         if (auctionData != null && auctionData.id != null) {
                                                        print('Ram.... controller.id.value: ${auctionData.id}');
    print('Ram.... controller.assetId:214 ${auctionData.assetEdition?.assetsData?.id}');
    print('Ram.... controller.endTime.value: ${auctionData.endTime?.toString()}');
    print('Ram.... controller.auctionId: ${auctionData.auctionId}');
    print('Ram.... controller.previousLotNumber: ${currentUserLotNumber}');
    print('Ram.... controller.statusValue: ${auctionData.status}');
                                                         }
                                                      if (isNavigating) return;
                                                      isNavigating = true;

                                                      if (arr != null && arr!.isNotEmpty && currentUserLotNumber != null && currentUserLotNumber!.isNotEmpty) {
                                                        var result = getPrevAndNext(arr ?? [], currentUserLotNumber ?? '');
                                                        String? newLotNumber = result['previous'];
                                                      
                                                        if (newLotNumber != null) {
                                                          currentUserLotNumber = newLotNumber;
                                                          final auctionData = productController.getLotNumbersDetailModel.value.data?.auction;
                                                          if (auctionData != null && auctionData.id != null) {
                                                            Navigator.pushReplacement(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder: (context) => ProductPageMobileRegister(
                                                                  key: UniqueKey(),
                                                                  id: auctionData.id,
                                                                  assetId: auctionData.assetEdition?.assetsData?.id,
                                                                  endTime: auctionData.endTime?.toString(),
                                                                  auctionId: auctionData.auctionId,
                                                                  currentLotNumber: currentUserLotNumber,
                                                                  status: auctionData.status,
                                                                ),
                                                              ),
                                                            );
                                                          }
                                                        }
                                                      }
                                                      isNavigating = false;
                                                    },
                                                    child: SizedBox(
                                                      height: 50.h,
                                                      width: 50.w,
                                                      child: const Row(
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        children: [
                                                          Icon(
                                                            Icons.arrow_back_ios,
                                                            size: 16,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  getCustomText(
                                                    "${StringFile.lotNo} ${currentUserLotNumber ?? ''}",
                                                    14.sp,
                                                    black131313,
                                                  ),
                                                  InkWell(
                                                    // onTap: () async {
                                                    //   if (isNavigating) return; // prevent multiple rapid taps
                                                    //    isNavigating = true;
                                                    //   setState(()  {
                                                    //     nextPrevImage();
                                                    //       });
                                                    //     if (arr != null && arr!.isNotEmpty && currentUserLotNumber != null && currentUserLotNumber!.isNotEmpty) {
                                                    //       var result = getPrevAndNext(arr ?? [], currentUserLotNumber ?? '');
                                                    //       if (result['next'] != null) {
                                                    //         currentUserLotNumber = result['next']!;
                                                    //            productController.isPreviousNextIconClicked.value = true;
                                                    //         // if (productController.isFetchingLotDetails.value) {
                                                    //         //   debugPrint("Ignored: Already fetching lot details");
                                                    //         //   return;
                                                    //         // }
                                                    //           if (currentUserLotNumber!.isNotEmpty || widget.auctionId != null || widget.auctionId!.isNotEmpty) {
                                                    //           await productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime, 'next', productController.previousAuctionId?.value ?? '');
                                                    //           print("SiyaRam : productController.getLotNumberUserDetail call 3");
                                                    //         } 
                                                    //         // await productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime);
                                                           
                                                    //         productController.isLoading.value = true;
                                                    //         // final newId = productController.getLotNumbersDetailModel.value.data!.auction?.id;
                                                    //         // Get.off(() => ProductPageMobileRegister(
                                                    //         //     key: UniqueKey(),
                                                    //         //     id: newId,
                                                    //         //     assetId: productController.getLotNumbersDetailModel.value.data!.auction?.assetEdition?.assetsData?.id,
                                                    //         //     endTime: productController.getLotNumbersDetailModel.value.data!.auction?.endTime.toString(),
                                                    //         //     auctionId:  productController.getLotNumbersDetailModel.value.data!.auction?.auctionId,
                                                    //         //     currentLotNumber: currentUserLotNumber,
                                                    //         //     status: productController.getLotNumbersDetailModel.value.data!.auction?.status,
                                                    //         //   ),);
                                    
                                                    //         final auctionData = productController.getLotNumbersDetailModel.value.data?.auction;
                                                    //         if (auctionData != null && auctionData.id != null && auctionData.lotNumber == currentUserLotNumber) {
                                                    //           Navigator.pushReplacement(
                                                    //             context,
                                                    //             MaterialPageRoute(
                                                    //               builder: (context) => ProductPageMobileRegister(
                                                    //                 key: UniqueKey(),
                                                    //                 id: auctionData.id,
                                                    //                 assetId: auctionData.assetEdition?.assetsData?.id,
                                                    //                 endTime: auctionData.endTime?.toString(),
                                                    //                 auctionId: auctionData.auctionId,
                                                    //                 currentLotNumber: currentUserLotNumber,
                                                    //                 status: auctionData.status,
                                                    //               ),
                                                    //             ),
                                                    //           );
                                                    //         } else {
                                                    //           debugPrint(" Auction data not ready. Lot: $currentUserLotNumber");
                                                    //         }
                                                    //         }
                                                    //     }
                                                    //    isNavigating = false;
                                                    //   printMyLog("Current lot number:   $currentUserLotNumber");
                                                    //    printMyLog("Current id number:  ${productController.getLotNumbersDetailModel.value.data!.auction?.id}");
                                                    // },
                                                    onTap: () async {
                                                    if (isNavigating) return;
                                                    isNavigating = true;

                                                    if (arr != null && arr!.isNotEmpty && currentUserLotNumber != null && currentUserLotNumber!.isNotEmpty) {
                                                      var result = getPrevAndNext(arr ?? [], currentUserLotNumber ?? '');
                                                      String? newLotNumber = result['next'];
                                                      if (newLotNumber != null) {
                                                        currentUserLotNumber = newLotNumber;
                                                        final auctionData = productController.getLotNumbersDetailModel.value.data?.auction;
                                                        if (auctionData != null && auctionData.id != null) {
                                                          Navigator.pushReplacement(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => ProductPageMobileRegister(
                                                                key: UniqueKey(),
                                                                id: auctionData.id,
                                                                assetId: auctionData.assetEdition?.assetsData?.id,
                                                                endTime: auctionData.endTime?.toString(),
                                                                auctionId: auctionData.auctionId,
                                                                currentLotNumber: currentUserLotNumber,
                                                                status: auctionData.status,
                                                              ),
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    }
                                                    isNavigating = false;
                                                    },
                                                    child: Container(
                                                      height: 50.h,
                                                      width: 50.w,
                                                      child: const Row(
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        mainAxisAlignment: MainAxisAlignment.end,
                                                        children: [
                                                          Icon(
                                                            Icons.arrow_forward_ios,
                                                            size: 16,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              verSpace(5.h),
                                              // Stack(
                                              //   children: [
                                              //     Obx(
                                              //       () {
                                              //           // Precache the image
                                              //         // precacheImage(NetworkImage(selectedImage!), context);
                                              //         // CachedNetworkImage.evictFromCache(selectedImage!);
                                              //         var selectedImageValue = productController.selectedImageUrl.isEmpty ? imageUrl : productController.selectedImageUrl.value;
                                              //         if (selectedImage == null || selectedImage.isEmpty) {
                                              //           // CachedNetworkImage.evictFromCache(selectedImage!);
                                              //           return Container(
                                              //             height: 361.h,
                                              //             width: double.infinity,
                                              //             color: whiteColor,
                                              //             child: const Center(
                                              //               child: CircularProgressIndicator(),
                                              //             ),
                                              //           );
                                              //         } else {
                                              //           return Container(
                                              //             height: 361.h,
                                              //             width: double.infinity,
                                              //             color: whiteColor,
                                              //             child: CachedNetworkImage(
                                              //              imageUrl: selectedImage,
                                              //              fit: BoxFit.cover,
                                              //               placeholder: (context, url) => Container(
                                              //               width: double.infinity,
                                              //               height: 300,
                                              //               color: Colors.white, // Placeholder to maintain size
                                              //             ),
                                              //               errorWidget: (context, url, error) => Icon(Icons.error),
                                              //             ),
                                              //             // child: Center(
                                              //             //   child: Image.network(
                                              //             //     selectedImage,
                                              //             //     height: 361.h,
                                              //             //     width: 361.w,
                                              //             //     fit: BoxFit.cover,
                                              //             //     errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                                              //             //       return SizedBox(
                                              //             //         height: 297.h,
                                              //             //         width: 297.w,
                                              //             //         child: Column(
                                              //             //           mainAxisAlignment: MainAxisAlignment.center,
                                              //             //           children: [
                                              //             //             Row(
                                              //             //               mainAxisAlignment: MainAxisAlignment.center,
                                              //             //               children: [
                                              //             //                 Image.asset(
                                              //             //                   AppImages.brokenImage,
                                              //             //                   height: 40.h,
                                              //             //                   width: 40.w,
                                              //             //                 ),
                                              //             //                 SizedBox(width: 6.w),
                                              //             //                 const Text(
                                              //             //                   'Watch',
                                              //             //                   style: TextStyle(fontSize: 20),
                                              //             //                 ),
                                              //             //               ],
                                              //             //             ),
                                              //             //           ],
                                              //             //         ),
                                              //             //       );
                                              //             //     },
                                              //             //     loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                              //             //       if (loadingProgress == null) {
                                              //             //         return child;
                                              //             //       }
                                              //             //       return Center(
                                              //             //         child: CircularProgressIndicator(
                                              //             //           value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                              //             //         ),
                                              //             //       );
                                              //             //     },
                                              //             //   ),
                                              //             // ),
                                              //           );
                                              //         }
                                              //       },
                                              //     ),
                                                  // Positioned(
                                                  //   left: 8.w,
                                                  //   bottom: 8.h,
                                                  //   child: InkWell(
                                                  //     onTap: () {
                                                  //       List<String> imageList = productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData?.map((media) => "${media.filePath}").toList() ?? [];
                                                  //       List<String> imageUrls = imageList.map((filePath) {
                                                  //         return filePath.startsWith('http') ? filePath : "$imageUri/$filePath";
                                                  //       }).toList();
                                                  //       String image = "$imageUri/${productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.thumbnailUrl}";
                                                  //       var thumbnailUrl = getImagePath(image);
                                                  //       Get.to(() => ViewImageListAndZoomScreen(
                                                  //             image: selectedImage ?? "",
                                                  //             imageList: imageUrls,
                                                  //           ));
                                                  //     },
                                                  //     child: Container(
                                                  //       height: 25.h,
                                                  //       width: 25.h,
                                                  //       color: black131313,
                                                  //       child: Center(
                                                  //         child: Image.asset(
                                                  //           AppImages.zoomOut,
                                                  //           height: 18.h,
                                                  //           width: 18.w,
                                                  //         ),
                                                  //       ),
                                                  //     ),
                                                  //   ),
                                                  // ),
                                            
                                              //   ],
                                              // ),
                                              Stack(
                                              children: [
                                              Obx(() {
                                                  String? selectedImageValue = productController.selectedImageUrl.isEmpty
                                                      ? imageUrl
                                                      : productController.selectedImageUrl.value;
                                                  print("LotNumbersDetailModel: ${productController.getLotNumbersDetailModel.value}");
                                                  print("Auction data: ${productController.getLotNumbersDetailModel.value.data?.auction}");
                                                  if (productController.isLoading.value) {
                                                    return CircularProgressIndicator();
                                                  }
                                                  if (productController.getLotNumbersDetailModel.value.data == null) {
                                                    return Text("No data found");
                                                  }
                                                  if (selectedImageValue == null || selectedImageValue.isEmpty) {
                                                    return _buildPlaceholder();
                                                  } else {
                                                    return FutureBuilder(
                                                      future: _clearImageCache(selectedImageValue), 
                                                      builder: (context, snapshot) {
                                                        return _buildStableCachedImage(selectedImageValue);
                                                      },
                                                    );
                                                  }
                                                }),  
                                                  Positioned(
                                                    left: 8.w,
                                                    bottom: 8.h,
                                                    child: InkWell(
                                                      onTap: () {
                                                        List<String> imageList = productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData?.map((media) => "${media.filePath}").toList() ?? [];
                                                        List<String> imageUrls = imageList.map((filePath) {
                                                          return filePath.startsWith('http') ? filePath : "$imageUri/$filePath";
                                                        }).toList();
                                                        String image = "$imageUri/${productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.thumbnailUrl}";
                                                        var thumbnailUrl = getImagePath(image);
                                                        Get.to(() => ViewImageListAndZoomScreen(
                                                              image: selectedImage ?? "",
                                                              imageList: imageUrls,
                                                            ));
                                                      },
                                                      child: Container(
                                                        height: 25.h,
                                                        width: 25.h,
                                                        color: black131313,
                                                        child: Center(
                                                          child: Image.asset(
                                                            AppImages.zoomOut,
                                                            height: 18.h,
                                                            width: 18.w,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        verSpace(15.h),
                                        Stack(
                                          children: [
                                            SingleChildScrollView(
                                              controller: _scrollController2,
                                              scrollDirection: Axis.horizontal,
                                              child: Padding(
                                                // padding: EdgeInsets.only(left: 16.0.w),
                                                padding: EdgeInsets.only(left: 16.0.w, right: 16.0.w), // Add right pa
                                                child: Row(
                                                  children: List.generate(
                                                    productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData?.length ?? 0,
                                                    (index) {
                                                      var filePath = productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData?[index].filePath;
                                            
                                                      var imageUrl = getImagePath(filePath);
                                                      return InkWell(
                                                        onTap: () {
                                                          productController.selectedImageUrl.value = imageUrl;
                                                        },
                                                        child: Container(
                                                          height: 100.h,
                                                          width: 100.w,
                                                          margin: const EdgeInsets.only(right: 10),
                                                          decoration: BoxDecoration(
                                                            color: whiteColor,
                                                          ),
                                                          child: CachedNetworkImage(
                                                            imageUrl: imageUrl,
                                                            fit: BoxFit.cover,
                                                            // fit: BoxFit.contain,
                                                            placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                                            // placeholder: (context, url) => CircularProgressIndicator(),
                                                            errorWidget: (context, url, error) => Icon(Icons.error),
                                                          ),
                                                          // child: Image.network(
                                                          //   height: 297.h,
                                                          //   width: 297.w,
                                                          //   fit: BoxFit.cover,
                                                          //   imageUrl,
                                                          //   errorBuilder:
                                                          //       (BuildContext context,
                                                          //           Object exception,
                                                          //           StackTrace?
                                                          //               stackTrace) {
                                                          //     return SizedBox(
                                                          //       height: 297.h,
                                                          //       width: 297.w,
                                                          //       child: Column(
                                                          //         mainAxisAlignment:
                                                          //             MainAxisAlignment
                                                          //                 .center,
                                                          //         children: [
                                                          //           Row(
                                                          //             mainAxisAlignment:
                                                          //                 MainAxisAlignment
                                                          //                     .center,
                                                          //             children: [
                                                          //               Image.asset(
                                                          //                 AppImages
                                                          //                     .brokenImage,
                                                          //                 height: 20.h,
                                                          //                 width: 20.w,
                                                          //               ),
                                                          //               horSpace(6.w),
                                                          //               Text(
                                                          //                 'Watch',
                                                          //                 style: TextStyle(
                                                          //                     fontSize:
                                                          //                         16.sp),
                                                          //               ),
                                                          //             ],
                                                          //           ),
                                                          //         ],
                                                          //       ),
                                                          //     );
                                                          //   },
                                                          //   loadingBuilder: (BuildContext
                                                          //           context,
                                                          //       Widget child,
                                                          //       ImageChunkEvent?
                                                          //           loadingProgress) {
                                                          //     if (loadingProgress ==
                                                          //         null) return child;
                                                          //     return Center(
                                                          //       child:
                                                          //           CircularProgressIndicator(
                                                          //         value: loadingProgress
                                                          //                     .expectedTotalBytes !=
                                                          //                 null
                                                          //             ? loadingProgress
                                                          //                     .cumulativeBytesLoaded /
                                                          //                 loadingProgress
                                                          //                     .expectedTotalBytes!
                                                          //             : null,
                                                          //       ),
                                                          //     );
                                                          //   },
                                                          // ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if ((productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData?.length ?? 0) > 3)
                                            Positioned(
                                              left: 15,
                                              top: 0,
                                              bottom: 0,
                                              child: Center(
                                                child: Material(
                                                  color: Colors.transparent,
                                                  child: InkWell(
                                                    onTap: () {
                                                      setState(() {
                                                        _scrollController2.animateTo(
                                                        _scrollController2.offset - 110.w, 
                                                          duration: const Duration(milliseconds: 300),
                                                          curve: Curves.easeOut,
                                                        );
                                                      });
                                                    },
                                                    borderRadius: BorderRadius.circular(20.r),
                                                    child: Container(
                                                      width: 45.w,
                                                      height: 45.w,
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFF374151),
                                                        borderRadius: BorderRadius.circular(2.r),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black.withOpacity(0.2),
                                                            blurRadius: 6,
                                                            offset: Offset(0, 3),
                                                          )
                                                        ],
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          'Prev',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 12.sp,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            
                                            if ((productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData?.length ?? 0) > 3)
                                            Positioned(
                                              right: 15,
                                              top: 0,
                                              bottom: 0,
                                              child: Center(
                                                child: Material(
                                                  color: Colors.transparent,
                                                  child: InkWell(
                                                    onTap: () {
                                                      _scrollController2.animateTo(
                                                        _scrollController2.offset + 110.w, 
                                                        duration: const Duration(milliseconds: 300),
                                                        curve: Curves.easeOut,
                                                      );
                                                    },
                                                    borderRadius: BorderRadius.circular(20.r),
                                                    child: Container(
                                                      width: 45.w,
                                                      height: 45.w,
                                                      decoration: BoxDecoration(
                                                        color: Color(0xFF374151),
                                                        borderRadius: BorderRadius.circular(2.r),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black.withOpacity(0.2),
                                                            blurRadius: 6,
                                                            offset: Offset(0, 3),
                                                          )
                                                        ],
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          'Next',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 12.sp,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                           // Addedat 19/07/2025
                                          ],
                                        ),
                                                      
                                        // SingleChildScrollView(
                                        //   scrollDirection: Axis.horizontal,
                                        //   child: Padding(
                                        //     padding: EdgeInsets.only(left: 16.0.w),
                                        //     child: Row(
                                        //       children: List.generate(
                                        //         productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData?.length ?? 0,
                                        //         (index) {
                                        //           var filePath = productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData?[index].filePath;
                                    
                                        //           var imageUrl = getImagePath(filePath);
                                        //           return InkWell(
                                        //             onTap: () {
                                        //               productController.selectedImageUrl.value = imageUrl;
                                        //             },
                                        //             child: Container(
                                        //               height: 100.h,
                                        //               width: 100.w,
                                        //               margin: const EdgeInsets.only(right: 10),
                                        //               decoration: BoxDecoration(
                                        //                 color: whiteColor,
                                        //               ),
                                        //               child: CachedNetworkImage(
                                        //                 imageUrl: imageUrl,
                                        //                 fit: BoxFit.cover,
                                        //                 // placeholder: (context, url) => CircularProgressIndicator(),
                                        //                 errorWidget: (context, url, error) => Icon(Icons.error),
                                        //               ),
                                        //               // child: Image.network(
                                        //               //   height: 297.h,
                                        //               //   width: 297.w,
                                        //               //   fit: BoxFit.cover,
                                        //               //   imageUrl,
                                        //               //   errorBuilder:
                                        //               //       (BuildContext context,
                                        //               //           Object exception,
                                        //               //           StackTrace?
                                        //               //               stackTrace) {
                                        //               //     return SizedBox(
                                        //               //       height: 297.h,
                                        //               //       width: 297.w,
                                        //               //       child: Column(
                                        //               //         mainAxisAlignment:
                                        //               //             MainAxisAlignment
                                        //               //                 .center,
                                        //               //         children: [
                                        //               //           Row(
                                        //               //             mainAxisAlignment:
                                        //               //                 MainAxisAlignment
                                        //               //                     .center,
                                        //               //             children: [
                                        //               //               Image.asset(
                                        //               //                 AppImages
                                        //               //                     .brokenImage,
                                        //               //                 height: 20.h,
                                        //               //                 width: 20.w,
                                        //               //               ),
                                        //               //               horSpace(6.w),
                                        //               //               Text(
                                        //               //                 'Watch',
                                        //               //                 style: TextStyle(
                                        //               //                     fontSize:
                                        //               //                         16.sp),
                                        //               //               ),
                                        //               //             ],
                                        //               //           ),
                                        //               //         ],
                                        //               //       ),
                                        //               //     );
                                        //               //   },
                                        //               //   loadingBuilder: (BuildContext
                                        //               //           context,
                                        //               //       Widget child,
                                        //               //       ImageChunkEvent?
                                        //               //           loadingProgress) {
                                        //               //     if (loadingProgress ==
                                        //               //         null) return child;
                                        //               //     return Center(
                                        //               //       child:
                                        //               //           CircularProgressIndicator(
                                        //               //         value: loadingProgress
                                        //               //                     .expectedTotalBytes !=
                                        //               //                 null
                                        //               //             ? loadingProgress
                                        //               //                     .cumulativeBytesLoaded /
                                        //               //                 loadingProgress
                                        //               //                     .expectedTotalBytes!
                                        //               //             : null,
                                        //               //       ),
                                        //               //     );
                                        //               //   },
                                        //               // ),
                                        //             ),
                                        //           );
                                        //         },
                                        //       ),
                                        //     ),
                                        //   ),
                                        // ),
                                       
                                        verSpace(30.h),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        flex: 3,
                                                        child: getIvyPrestoCustomText(
                                                          capitalizeWords(
                                                            (productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.name ?? '').replaceAll(RegExp(r'\s+'), ' ').trim(),
                                                          ),
                                                          28.sp,
                                                          black131313,
                                                          weight: FontWeight.w600,
                                                          letterSpacing: 1.1,
                                                        ),
                                                      ),
                                                      const Spacer(),
                                                      AuctionFavorite(
                                                        assetId: '${productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetId}',
                                                        auctionId: '${widget.auctionId}',
                                                        endTime: '${widget.endTime}',
                                                        productController: productController,
                                                      )
                                                    ],
                                                  ),
                                                  verSpace(30.h),
                                                  getCustomText(
                                                    productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.refNo ?? '',
                                                    16.sp,
                                                    black131313,
                                                  ),
                                                  verSpace(5.h),
                                                  getCustomText(
                                                    "${StringFile.lotNo} ${productController.getLotNumbersDetailModel.value.data?.auction?.lotNumber ?? ''}",
                                                    16.sp,
                                                    black131313,
                                                  ),
                                                  verSpace(5.h),
                                                  getCustomText(
                                                    "(c) ${productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.year ?? ''}",
                                                    16.sp,
                                                    black131313,
                                                  ),
                                                  verSpace(12.h),
                                                  Obx(
                                                    () {
                                                      print("differenceSocket---->${differenceSocket}");
                                                      return Stack(
                                                        clipBehavior: Clip.none,
                                                        children: [
                                                          InkWell(
                                                            splashColor: Colors.transparent,
                                                            onTap: () {
                                                              productController.isTaxesInfoVisible.value = !productController.isTaxesInfoVisible.value;
                                                            },
                                                            child: Row(
                                                              children: [
                                                                getCustomText(
                                                                  'Taxes',
                                                                  15.sp,
                                                                  black131313,
                                                                ),
                                                                horSpace(10.w),
                                                                Icon(
                                                                  Icons.info_outline,
                                                                  color: black131313,
                                                                  size: 20,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          // if (productController.isTaxesInfoVisible.value)
                                                          //   Positioned(
                                                          //     left: 0.w,
                                                          //     top: -20.h,
                                                          //     child: Card(
                                                          //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.r)),
                                                          //       color: whiteColor,
                                                          //       child: Padding(
                                                          //         padding: const EdgeInsets.all(8.0),
                                                          //         child: getCustomText(
                                                          //           productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.fourthLine ?? '',
                                                          //           10.sp,
                                                          //           black131313,
                                                          //         ),
                                                          //       ),
                                                          //     ),
                                                          //   ),
                                                          if (productController.isTaxesInfoVisible.value)
                                                          Positioned(
                                                            left: 0.w,
                                                            right: 0.w,  // Add right constraint
                                                            top: -20.h,
                                                            child: Card(
                                                              elevation: 4,  // Add shadow for better visibility
                                                              shape: RoundedRectangleBorder(
                                                                borderRadius: BorderRadius.circular(8.r),  // Increased radius
                                                              ),
                                                              color: whiteColor,
                                                              margin: EdgeInsets.symmetric(horizontal: 8.w),  // Add side margins
                                                              child: Padding(
                                                                padding: EdgeInsets.all(12.w),  // Increased padding
                                                                child: SingleChildScrollView(  // Add scroll if content is long
                                                                  child: getCustomText(
                                                                    productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.fourthLine ?? '',
                                                                    12.sp,  // Slightly larger font
                                                                    black131313,
                                                                    maxLines: 10,  // Increase max lines
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      );
                                                    },
                                                  ),
                                                  verSpace(30.h),
                                                  Row(
                                                    children: [
                                                      getCustomText(
                                                        StringFile.estimatePrice,
                                                        15.sp,
                                                        taupeGray,
                                                      ),
                                                      horSpace(10.w),
                                                      Obx(
                                                        () {
                                                          return Stack(
                                                            clipBehavior: Clip.none,
                                                            children: [
                                                              InkWell(
                                                                splashColor: Colors.transparent,
                                                                onTap: () {
                                                                  productController.isPriceInfoVisible.value = !productController.isPriceInfoVisible.value;
                                                                },
                                                                child: Icon(
                                                                  Icons.info_outline,
                                                                  color: black131313,
                                                                  size: 20,
                                                                ),
                                                              ),
                                                              if (productController.isPriceInfoVisible.value)
                                                                Positioned(
                                                                  left: 0.w,
                                                                  top: -22.h,
                                                                  child: Card(
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.r)),
                                                                    color: whiteColor,
                                                                    child: Padding(
                                                                      padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 7.h),
                                                                      child: getCustomText(
                                                                        'All Prices are in USD',
                                                                        12.sp,
                                                                        black131313,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                            ],
                                                          );
                                                        },
                                                      )
                                                    ],
                                                  ),
                                                  verSpace(5.h),
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      getCustomText(
                                                        productController.formatBidAmount(productController.getLotNumbersDetailModel.value.data?.auction?.minPrice ?? '0'),
                                                        22.sp,
                                                        black131313,
                                                        weight: FontWeight.w600,
                                                      ),
                                                      Container(
                                                        height: 1.h,
                                                        width: 120.w,
                                                        color: black131313,
                                                      ),
                                                      getCustomText(
                                                        productController.formatBidAmount(productController.getLotNumbersDetailModel.value.data?.auction?.maxPrice ?? '0'),
                                                        22.sp,
                                                        black131313,
                                                        weight: FontWeight.w600,
                                                      ),
                                                    ],
                                                  ),
                                                  verSpace(35.h),
                                                  // Text('${productController.getLotNumbersDetailModel.value.data?.auction?.status}'),
                                                  productController.getLotNumbersDetailModel.value.data?.auction?.status == 'expired'
                                                      ? Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            getCustomText(
                                                              "Realised : ",
                                                              15.sp,
                                                              taupeGray,
                                                            ),
                                                            getCustomText(
                                                               (getReserveStatus() == 'Reserve Not Met') ? "Pass" : displayMessage,
                                                              // formatBidAmount('$average'),
                                                              22.sp,
                                                              black131313,
                                                              weight: FontWeight.w600,
                                                            ),
                                                          ],
                                                        )
                                                      : (productController.getLotNumbersDetailModel.value.data?.auction?.status == 'ended') || difference.isNegative || difference == Duration.zero
                                                          ? Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                getCustomText(
                                                                  "Realised : ",
                                                                  15.sp,
                                                                  taupeGray,
                                                                ),                                                                             
                                                               (difference.isNegative || difference == Duration.zero) && (getReserveStatus() == 'Reserve Not Met') 
                                                               ? getCustomText("Pass", 20.sp, Colors.black, weight: FontWeight.bold, textAlign: TextAlign.justify) : getCustomText(
                                                                  formatBidAmount('$averageFromAPI'),
                                                                  22.sp,
                                                                  black131313,
                                                                  weight: FontWeight.w600,
                                                                ) ,
                                                              ],
                                    
                                                            )
                                                          : Row(
                                                              children: [
                                                                Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: [
                                                                     getCustomText(
                                                                      (productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData != null || parsedBidAmount != 0.0) ? StringFile.currentBid : StringFile.startingBid,
                                                                      15.sp,
                                                                      taupeGray,
                                                                    ),
                                                                    verSpace(5.h),
                                                                    // getCustomText(
                                                                    //   productController.formatBidAmount(
                                                                    //     productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData != null ? productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData?.bidAmount ?? '0' : productController.getLotNumbersDetailModel.value.data?.auction?.bidAmount ?? '0',
                                                                    //   ),
                                                                    //   22.sp,
                                                                    //   black131313,
                                                                    //   weight: FontWeight.w600,
                                                                    // ),
                                                                    getCustomText(
                                                                      productController.formatBidAmount(currentBidAmount!),
                                                                      22.sp,
                                                                      black131313,
                                                                      weight: FontWeight.w600,
                                                                    )
                                                                  ],
                                                                ),
                                                                SizedBox(width: 60.w),
                                                                // Text("${productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData?.upperLimit}"),
                                                                // (productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData != null && userID == currentBidDataUserId && (difference.inSeconds > 180 || difference.inSeconds < 0)) 
                                                                    //  (userID == currentBidDataUserIdFromSocket && (differenceSocket.inSeconds > 180 || differenceSocket.inSeconds < 0))
                                                                     (userID == currentBidDataUserIdFromSocket)
                                                                    ? Column(
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        children: [
                                                                          getCustomText(
                                                                            StringFile.currentMaxBid,
                                                                            15.sp,
                                                                            taupeGray,
                                                                          ),
                                                                          verSpace(5.h),
                                                                          ///old code
                                                                          getCustomText(
                                                                           /* productController.formatBidAmount(
                                                                              "${productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData?.upperLimit}",//upperLimit
                                                                            ),*/
                                                                            ///pan code
                                                                          productController.formatBidAmount(
                                                                            "${auctionDetails?['currentBidData']?['upperLimit']?.toString()}",//upperLimit
                                                                          ),
                                    
                                                                            22.sp,
                                                                            black131313,
                                                                            weight: FontWeight.w600,
                                                                          ),
                                                                        ],
                                                                      )
                                                                    : const SizedBox(),
                                                              ],
                                                            ),
                                                  verSpace(20.h),
                                                  getCustomText(
                                                    getReserveStatus(),
                                                    15.sp,
                                                    black131313,
                                                    weight: FontWeight.w500,
                                                  ),
                                                  verSpace(35.h),//widget.status confirmed
                                                  // difference.isNegative || difference == Duration.zero
                                                  //     ? const SizedBox()
                                                  //     :
                                                  // widget.selectedCalendar == 'Upcoming'
                                                   difference.isNegative || difference == Duration.zero ? const SizedBox() :
                                                   widget.status == 'confirmed'
                                                      ? getCustomText(
                                                          // StringFile.auctionEndsIn,
                                                          "Auction Start In",
                                                          15.sp,
                                                          taupeGray,
                                                        )
                                                      : Row(
                                                          children: [
                                                            getCustomText(
                                                              (difference.isNegative || difference == Duration.zero) ? "" : StringFile.auctionEndsIn,
                                                              15.sp,
                                                              taupeGray,
                                                            ),
                                                            horSpace(15.h),
                                                            getCustomText(
                                                              // StringFile.auctionEndsIn,
                                                              ((difference.isNegative || difference == Duration.zero) || (dynamicPhaseCount != 6) || differenceSocket.inDays.isNegative || differenceSocket.inHours.remainder(24).isNegative || differenceSocket.inMinutes.remainder(60).isNegative || differenceSocket.inSeconds.remainder(60).isNegative) ? "" : "( Last Chance )",
                                                              15.sp,
                                                              Colors.red,
                                                            ),
                                                          ],
                                                        ),
                                                  
                                                  verSpace(10.h),
                                                  difference.isNegative || difference == Duration.zero
                                                      ? getCustomText("Auction has Ended!!!", 20.sp, Colors.black, weight: FontWeight.bold, textAlign: TextAlign.justify)
                                                      : Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            TimeSetClass(
                                                              // time: '${difference.inDays}',
                                                              // time: auctionDetails == null  ?'${difference.inDays}' :'${differenceSocket.inDays}',
                                                              time: auctionDetails == null || differenceSocket.inDays.isNegative ?'${difference.inDays}' :'${differenceSocket.inDays}',
                                                              timeName: StringFile.dAYS,
                                                              dynamicPhaseCount: dynamicPhaseCount,
                                                              differenceSocket : differenceSocket,
                                                            ),
                                                            TimeSetClass(
                                                              // time: '${difference.inHours.remainder(24)}',
                                                               time: auctionDetails == null || differenceSocket.inHours.remainder(24).isNegative ?'${difference.inHours.remainder(24)}' :'${differenceSocket.inHours.remainder(24)}',
                                                              timeName: StringFile.hOURS,
                                                              dynamicPhaseCount: dynamicPhaseCount,
                                                              differenceSocket : differenceSocket,
                                                            ),
                                                            TimeSetClass(
                                                              // time: '${difference.inMinutes.remainder(60)}',
                                                               time: auctionDetails == null || differenceSocket.inMinutes.remainder(60).isNegative ?'${difference.inMinutes.remainder(60)}' :'${differenceSocket.inMinutes.remainder(60)}',
                                                              timeName: StringFile.minutes,
                                                              dynamicPhaseCount: dynamicPhaseCount,
                                                              differenceSocket : differenceSocket,
                                                            ),
                                                            TimeSetClass(
                                                              // time: '${difference.inSeconds.remainder(60)}',
                                                              time: auctionDetails == null || differenceSocket.inSeconds.remainder(60).isNegative ?'${difference.inSeconds.remainder(60)}' :'${differenceSocket.inSeconds.remainder(60)}',
                                                              timeName: StringFile.seconds,
                                                              dynamicPhaseCount: dynamicPhaseCount,
                                                              differenceSocket : differenceSocket,
                                                            ),
                                                          ],
                                                        ),
                                                  verSpace(40.h),
                                                  // difference.isNegative || difference == Duration.zero || widget.status == 'In Review' || widget.status == 'confirmed'
                                                   difference.isNegative || difference == Duration.zero || widget.status == 'In Review'
                                                      ? const SizedBox()
                                                      : Obx(
                                                          () {
                                                            return productController.statusValue.value == "Accepted" 
                                                            // return productController.statusValue.value == "Accepted" || widget.status == 'confirmed'
                                                                ? Column(
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                      productController.isStep2Active.value && bidIncrements.length > 0
                                                                          ? Container(
                                                                              width: double.infinity,
                                                                              decoration: BoxDecoration(
                                                                                border: Border.all(color: black131313),
                                                                              ),
                                                                              child: Column(
                                                                                children: [
                                                                                  SizedBox(height: 18.h),
                                                                                  InkWell(
                                                                                    onTap: () {
                                                                                      productController.isStep2Active.value = false;
                                                                                    },
                                                                                    child: Row(
                                                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                                                      children: [
                                                                                        getCustomText(
                                                                                          StringFile.selectBid,
                                                                                          16.sp,
                                                                                          darkGray,
                                                                                        ),
                                                                                        SizedBox(width: 10.w),
                                                                                        Icon(
                                                                                          Icons.arrow_upward,
                                                                                          color: black131313,
                                                                                          size: 20,
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                  ),
                                                                                  verSpace(10.h),
                                                                                  Divider(color: taupeGray),
                                                                                  SizedBox(
                                                                                    height: 400.h,
                                                                                    child: ListView.builder(
                                                                                      itemCount: bidIncrements.length,
                                                                                      itemBuilder: (context, index) {
                                                                                        return InkWell(
                                                                                          onTap: () {
                                                                                            productController.selectedText.value = bidIncrements[index]["value"].toString();
                                                                                            printMyLog('selectedText=====>${productController.selectedText.value}');
                                                                                            productController.isStep2Active.value = false;
                                                                                            setState(() {});
                                                                                          },
                                                                                          child: Column(
                                                                                            children: [
                                                                                              Padding(
                                                                                                padding: const EdgeInsets.symmetric(vertical: 5.0),
                                                                                                child: getCustomText(
                                                                                                  "${bidIncrements[index]["value"]}",
                                                                                                  20.sp,
                                                                                                  black131313,
                                                                                                  weight: FontWeight.w500,
                                                                                                ),
                                                                                              ),
                                                                                              if (index != bidIncrements.length - 1)
                                                                                                Divider(
                                                                                                  color: taupeGray,
                                                                                                ),
                                                                                            ],
                                                                                          ),
                                                                                        );
                                                                                      },
                                                                                    ),
                                                                                  ),
                                                                                  verSpace(8.h),
                                                                                ],
                                                                              ),
                                                                            )
                                                                          : CustomAppButton(
                                                                              text: productController.selectedText.value == '' ? StringFile.selectBid : productController.selectedText.value.toString(),
                                                                              color: backgroundColor,
                                                                              textColor: black131313,
                                                                              border: Border.all(color: black131313),
                                                                              buttonTapped: () {
                                                                                if (productController.isStep2Active.value) {
                                                                                  productController.isStep2Active.value = false;
                                                                                } else {
                                                                                  productController.isStep2Active.value = true;
                                                                                }
                                    
                                                                                setState(() {});
                                                                              },
                                                                              rightChild: Padding(
                                                                                padding: EdgeInsets.only(left: 8.0.w),
                                                                                child: Icon(
                                                                                  Icons.arrow_downward_sharp,
                                                                                  color: black131313,
                                                                                  size: 20,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                      verSpace(15.h),
                                                                      CustomAppButton(
                                                                        text: StringFile.placeBid,
                                                                        color: productController.selectedText.value == '' ? Colors.grey : const Color(0xFF747373),
                                                                        // color: productController.selectedText.value == '' ? Colors.grey : const Color(0xFFC83636),
                                    
                                                                        textColor: backgroundColor,
                                                                        buttonTapped: productController.selectedText.value == ''
                                                                            ? () {}
                                                                            : () {
                                                                                _lastScrollOffset = _scrollController.offset;
                                                                                productController.auctionCreateBids(context, widget.id).then((value) {
                                                                                  // refreshPage();
                                                                                  // productController.isLoading.value = true;
                                    
                                                                                });
                                                                                refreshPage();
                                                                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                                                                  if (_scrollController.hasClients) {
                                                                                    _scrollController.jumpTo(_lastScrollOffset);
                                                                                  }
                                                                                });
                                                                                //  productController.isLoading.value = true;
                                                                              },
                                                                        rightChild: Padding(
                                                                          padding: EdgeInsets.only(left: 8.0.w),
                                                                          child: Icon(
                                                                            Icons.check,
                                                                            color: backgroundColor,
                                                                            size: 20,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      verSpace(15.h),
                                                                      getCustomText(
                                                                        StringFile.bidsWillBe,
                                                                        14.sp,
                                                                        taupeGray,
                                                                      ),
                                                                      verSpace(15.h),
                                                                      widget.status != 'confirmed' && productController.formatBidAmount((myMaxBid).toString()) != '\$0' ? Row(
                                                                        children: [
                                                                          getCustomText(
                                                                              // StringFile.bidsWillBe,
                                                                              "Your Bid : ",
                                                                              18.sp,
                                                                              (myMaxBid ?? 0) > (otherMaxBid ?? 0) ? Colors.green : const Color(0xFFA9A9A9),
                                                                              weight: FontWeight.bold),
                                                                          //  getCustomText(
                                                                          //  productController.formatBidAmount(myMaxBid.toString()),
                                                                          //   18.sp,
                                                                          //   (myMaxBid ?? 0) > (otherMaxBid ?? 0) ? Colors.green : Colors.red,
                                                                          //   weight: FontWeight.bold
                                                                          // ),
                                                                          getCustomText(productController.formatBidAmount((myMaxBid ?? 0).toString()), 18.sp, (myMaxBid ?? 0) > (otherMaxBid ?? 0) ? Colors.green : const Color(0xFFA9A9A9), weight: FontWeight.bold),
                                                                        ],
                                                                      ) : const SizedBox(),
                                                                      widget.status != 'confirmed'  && productController.formatBidAmount((myMaxBid).toString()) != '\$0' && productController.formatBidAmount((otherMaxBid ?? 0).toString()) != '\$0' ?  Row(
                                                                        children: [
                                                                          getCustomText(
                                                                              // StringFile.bidsWillBe,
                                                                              "Against you : ",
                                                                              18.sp,
                                                                              const Color(0xFFA9A9A9),
                                                                              weight: FontWeight.bold),
                                                                          getCustomText(productController.formatBidAmount((otherMaxBid ?? 0).toString()), 18.sp, const Color(0xFFA9A9A9), weight: FontWeight.bold),
                                                                        ],
                                                                      ): const SizedBox(),
                                                                    ],
                                                                  )
                                                                : productController.statusValue.value == "Rejected"
                                                                    ? CustomAppButton(
                                                                        text: 'Rejected',
                                                                        color: black131313,
                                                                        textColor: backgroundColor,
                                                                        border: Border.all(color: black131313),
                                                                        buttonTapped: () {},
                                                                      )
                                                                    : CustomAppButton(
                                                                        text: '$buttonText',
                                                                        color: buttonText == "Pending Admin Approval" ? Colors.transparent : black131313,
                                                                        textColor: buttonText == "Pending Admin Approval" ? coolGray : backgroundColor,
                                                                        border: Border.all(
                                                                          color: buttonText == "Pending Admin Approval" ? coolGray : black131313,
                                                                        ),
                                                                        buttonTapped: buttonText == "Pending Admin Approval" ? () {} : _handleButtonTap,
                                                                        leftChild: buttonText == "Pending Admin Approval"
                                                                            ? Padding(
                                                                                padding: EdgeInsets.only(right: 8.0.w),
                                                                                child: getAssetImage(AppImages.lock, 15.w, 20.h),
                                                                              )
                                                                            : const SizedBox(),
                                                                      );
                                                          },
                                                        ),
                                                ],
                                              ),
                                            ),
                                            verSpace(20.h),

                                            ///Biding table
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                verSpace(60.h),
                                                Padding(
                                                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                                  child: Row(
                                                    children: [
                                                      getCustomText(
                                                      bid.length == 0 ? 'Bids (${productController.getLotNumbersDetailModel.value.data?.bidHistoryCount})':'Bids (${bid.length})',
                                                        15.sp,
                                                        darkGray,
                                                      ),
                                                      const Spacer(),
                                                      Text.rich(
                                                        TextSpan(
                                                          children: [
                                                           registerForm.LinkTextSpan(
                                                              url: StringFile.biddingTablePdf,
                                                              text: 'Bidding Table',
                                                              style: TextStyle(
                                                                fontSize: 13.sp,
                                                                color: darkGray,
                                                                fontWeight: FontWeight.w500,
                                                                decoration: TextDecoration.underline,
                                                                decorationColor: Colors.black,
                                                                decorationThickness: 1.5,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      horSpace(7.w),
                                                      Text.rich(
                                                        TextSpan(
                                                          children: [
                                                            registerForm.LinkTextSpan(
                                                              url: StringFile.biddingTablePdf,
                                                              text: 'How Bidding Works',
                                                              style: TextStyle(
                                                                fontSize: 13.sp,
                                                                color: darkGray,
                                                                fontWeight: FontWeight.w500,
                                                                decoration: TextDecoration.underline,
                                                                decorationColor: Colors.black,
                                                                decorationThickness: 1.5,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      horSpace(7.w),
                                                      InkWell(
                                                        onTap: () {
                                                          productController.myBidsValue.value = !productController.myBidsValue.value;
                                                        },
                                                        child: Icon(
                                                          productController.myBidsValue.value == true ? Icons.remove : Icons.add,
                                                          color: darkGray,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                                  child: commonContainer(),
                                                ),
                                                verSpace(10.h),
                                                productController.myBidsValue.value == true
                                                    ? (token == null || token!.isEmpty)
                                                        ? Padding(
                                                            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                                            child: getCustomText(
                                                              StringFile.bidsNoLoginText,
                                                              17.sp,
                                                              height: 2.h,
                                                              taupeGray,
                                                            ),
                                                          )
                                                        : (bid.isEmpty || productController.getLotNumbersDetailModel.value.data?.auction?.status == 'ended' || difference.isNegative || difference == Duration.zero)
                                                            ? Padding(
                                                                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                                                child: getCustomText(
                                                                  StringFile.noBidsAvailable,
                                                                  17.sp,
                                                                  height: 2.h,
                                                                  taupeGray,
                                                                ),
                                                              )
                                                            : Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  SingleChildScrollView(
                                                                    scrollDirection: Axis.horizontal,
                                                                    child: DataTable(
                                                                      columnSpacing: 15.0.w,
                                                                      dividerThickness: 0,
                                                                      // dataRowColor: WidgetStateProperty.all<Color>(Color(0xFFF8D2D8)),
                                                                      columns: <DataColumn>[
                                                                        DataColumn(
                                                                          label: commonColumnData('S No'),
                                                                        ),
                                                                        DataColumn(
                                                                          label: commonColumnData('Paddle No'),
                                                                        ),
                                                                        DataColumn(
                                                                          label: commonColumnData('Date'),
                                                                        ),
                                                                        DataColumn(
                                                                          label: commonColumnData('Time'),
                                                                        ),
                                                                        DataColumn(
                                                                          label: commonColumnData('Bid'),
                                                                        ),
                                                                      ],
                                                                      // rows: List<DataRow>.generate(
                                                                      //   bid.length,
                                                                      //   (index) => DataRow(
                                                                      //     color: WidgetStateProperty.resolveWith<Color?>(
                                                                      //       (Set<WidgetState> states) {
                                                                      //         // Check if the current row belongs to the logged-in user
                                                                      //         if (userID == bid[index]['userId']) {
                                                                      //           if (index == latestUserBidIndex) {
                                                                      //             return const Color(0xFFF8D2D8);
                                                                      //           } else {
                                                                      //             //c4eac4
                                                                      //             return const Color(0xFFC4EAC4);
                                                                      //           }
                                                                      //         }
                                                                      //         return const Color(0xFFFFFFFF); // Use default color (from dataRowColor)
                                                                      //       },
                                                                      //     ),
                                                                      //     cells: <DataCell>[
                                                                      //       DataCell(getCustomText(
                                                                      //         '${index + 1}',
                                                                      //         16.sp,
                                                                      //         black131313,
                                                                      //         textDecoration: (bid[index]['isRejected'] == true) ? TextDecoration.lineThrough : TextDecoration.none,
                                                                      //         decorationColor: black131313,
                                                                      //         decorationThickness: 2,
                                                                      //       )),
                                                                      //       DataCell(
                                                                      //         getCustomText(
                                                                      //           "${bid[index]['paddleNumber']}",
                                                                      //           16.sp,
                                                                      //           black131313,
                                                                      //           textDecoration: (bid[index]['isRejected'] == true) ? TextDecoration.lineThrough : TextDecoration.none,
                                                                      //           decorationColor: black131313,
                                                                      //           decorationThickness: 2,
                                                                      //         ),
                                                                      //       ),
                                                                      //       DataCell(getCustomText(
                                                                      //         commonDate(bid[index]['createdAt']),
                                                                      //         16.sp,
                                                                      //         black131313,
                                                                      //         textDecoration: (bid[index]['isRejected'] == true) ? TextDecoration.lineThrough : TextDecoration.none,
                                                                      //         decorationColor: black131313,
                                                                      //         decorationThickness: 2,
                                                                      //       )),
                                                                      //       DataCell(getCustomText(
                                                                      //         // commonTime(bid[index]['createdAt']),
                                                                      //         formatDate(bid[index]['createdAt']),
                                                                      //         16.sp,
                                                                      //         black131313,
                                                                      //         textDecoration: (bid[index]['isRejected'] == true) ? TextDecoration.lineThrough : TextDecoration.none,
                                                                      //         decorationColor: black131313,
                                                                      //         decorationThickness: 2,
                                                                      //       )),
                                                                      //       DataCell(
                                                                      //         Row(
                                                                      //           children: [
                                                                      //             getCustomText(
                                                                      //               productController.formatBidAmount(
                                                                      //                 bid[index]['bidAmount'],
                                                                      //               ),
                                                                      //               16.sp,
                                                                      //               black131313,
                                                                      //               textDecoration: (bid[index]['isRejected'] == true) ? TextDecoration.lineThrough : TextDecoration.none,
                                                                      //               decorationColor: black131313,
                                                                      //               decorationThickness: 2,
                                                                      //             ),
                                                                      //             if (userID == bid[index]['userId']) // Condition to show "My Bids"
                                                                      //               Padding(
                                                                      //                 padding: const EdgeInsets.only(left: 8.0),
                                                                      //                 child: getCustomText(
                                                                      //                   StringFile.myBids,
                                                                      //                   16.sp,
                                                                      //                   black131313,
                                                                      //                 ),
                                                                      //               ),
                                                                      //           ],
                                                                      //         ),
                                                                      //       ),
                                                                      //     ],
                                                                      //   ),
                                                                      // ),
                                                                      rows: bid.map<DataRow>((bidItem) {
                                                                        int index = bid.indexOf(bidItem);
                                    
                                                                        return DataRow(
                                                                          color: WidgetStateProperty.resolveWith<Color?>(
                                                                            (Set<WidgetState> states) {
                                                                              var highestBidder;
                                                                              if(productController.getLotNumbersDetailModel.value.data?.auction?.currentBidData !=  null){
                                                                                highestBidder = productController.getLotNumbersDetailModel.value.data?.auction!.currentBidData?.bidAmount;
                                                                              }
                                                                              // if (userID == bidItem['userId']) {
                                                                              //   return index == latestUserBidIndex ? const Color(0xFFC4EAC4) : const Color(0xFFFF8686);
                                                                              // }
                                                                              // // return const Color(0xFFD3D3D3);
                                                                              // return const Color(0xFFFFFFFF);
                                                                              // ((difference.isNegative || difference == Duration.zero) || (dynamicPhaseCount != 6) || differenceSocket.inDays.isNegative || differenceSocket.inHours.remainder(24).isNegative || differenceSocket.inMinutes.remainder(60).isNegative || differenceSocket.inSeconds.remainder(60).isNegative) ? "" : "( Last Chance )",
                                                                              final userHasBid = bid.any((bid) => bid['userId'] == userID);
                                    
                                                                                if (!userHasBid) {
                                                                                  return const Color(0xFFFFFFFF); // White
                                                                                }
                                                                              //  else if (bidItem['bidAmount'] == highestBidder && bidItem['userId'] == userID && index == 0) {
                                                                              else if (bidItem['userId'] == userID && index == 0) {
                                                                                  return const Color(0xFFC4EAC4); // Green
                                                                                }
                                                                               else if (bidItem['userId'] == userID && index != 0) {
                                                                                  return const Color(0xFFFF8686); // Red
                                                                                }
                                                                               else{
                                                                                // if(!((difference.isNegative || difference == Duration.zero) || (dynamicPhaseCount != 6) || differenceSocket.inDays.isNegative || differenceSocket.inHours.remainder(24).isNegative || differenceSocket.inMinutes.remainder(60).isNegative || differenceSocket.inSeconds.remainder(60).isNegative) && bidItem['userId'] == userID && index == 0){
                                                                                //    return const Color(0xFFC4EAC4); // Green
                                                                                // }
                                                                                return const Color(0xFFD3D3D3); // Gray
                                                                               } 
                                                                            },
                                                                          ),
                                                                          cells: [
                                                                            DataCell(Text('${index + 1}')),
                                                                            DataCell(Text("${bidItem['paddleNumber']}")),
                                                                            DataCell(Text(commonDate(bidItem['createdAt']))),
                                                                            DataCell(Text(formatDate(bidItem['createdAt']))),
                                                                            DataCell(
                                                                              Row(
                                                                                children: [
                                                                                  Text(
                                                                                    productController.formatBidAmount(bidItem['bidAmount']),
                                                                                    style: TextStyle(
                                                                                      decoration: (bidItem['isRejected'] == true) ? TextDecoration.lineThrough : TextDecoration.none,
                                                                                    ),
                                                                                  ),
                                                                                  if (userID == bidItem['userId'])
                                                                                    Padding(
                                                                                      padding: const EdgeInsets.only(left: 8.0),
                                                                                      child: Text(StringFile.myBids),
                                                                                    ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        );
                                                                      }).toList(),
                                                                    ),
                                                                  ),
                                                                ],
                                                              )
                                                    : const SizedBox(),
                                                productController.myBidsValue.value == true ? verSpace(20.h) : const SizedBox(),
                                              ],
                                            ),
                                            verSpace(10.h),
                                            Padding(
                                              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                              child: Column(
                                                children: List.generate(
                                                  productController.dataList.length,
                                                  (index) => ProductDataOpenClass(
                                                    index: index,
                                                    description: "${productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.description}",
                                                  ),
                                                ),
                                              ),
                                            ),
                                             //@214
                                          verSpace(30.h),

                                          ///'Other Highlights
                                          Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: backgroundColor
                                            ),
                                            child: Padding(
                                              padding: EdgeInsets.only(left: 16.0.w),
                                              child: Column(
                                                // crossAxisAlignment: CrossAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  Padding(
                                                    padding: EdgeInsets.only(right: 16.0.w),
                                                    child: getIvyPrestoCustomText(
                                                      // StringFile.featured,
                                                      'Other Highlights',
                                                      38.sp,
                                                      Colors.black,
                                                      weight: FontWeight.w600,
                                                      letterSpacing: 2.5,
                                                    ),
                                                  ),
                                                  verSpace(25.h),
                                                  Obx(
                                                    () {
                                                      final auctionList = HomePageController.to.featuredDataHomePageModel.value.data?.auctions;
                                                      return homePageController.isActive.value
                                                          ? Center(
                                                              child: SizedBox(
                                                                width: double.infinity,
                                                                height: 300.h,
                                                                child: const Center(child: CircularProgressIndicator()),
                                                              ),
                                                            )
                                                          : (auctionList == null || auctionList.isEmpty)
                                                              ? const SizedBox()
                                                              : Column(
                                                                  children: List.generate(
                                                                    HomePageController.to.featuredDataHomePageModel.value.data?.auctions?.length ?? 0,
                                                                    (index) {
                                                                      final auction = HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index];
                                                                      String? name = auction?.assetEdition?.assetsData!.name;
                                                                      var status = auction?.status;
                                                                       var auctionEndDate = DateFormat('dd/MM/yyyy').format(DateTime.parse(auction!.endTime.toString()));
                                                                      return Padding(
                                                                        padding: EdgeInsets.only(
                                                                          right: 16.w,
                                                                        ),
                                                                        child: InkWell(
                                                                          onTap: ()  {
                                                                            printMyLog("id========${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].id}");
                                                                            printMyLog("RAM....${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].assetEdition?.assetsData?.name}");
                                                                          Navigator.pushReplacement(
                                                                            context,
                                                                            MaterialPageRoute(
                                                                              builder: (context) => ProductPageMobileRegister(
                                                                                id: HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].id,
                                                                                assetId: '${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].assetEdition?.assetsData?.id}',
                                                                                endTime: HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].endTime.toString(),
                                                                                auctionId: HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].auctionId,
                                                                                currentLotNumber: HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].lotNumber,
                                                                                status: HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].status,
                                                                              ),
                                                                            ),
                                                                          );
                                    
                                                                            printMyLog('Ram .... id===>${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].id}');
                                                                          },
                                                                          child: Column(
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            children: [
                                                                              Container(
                                                                                // height: 300.h,
                                                                                width: double.infinity.w,
                                                                                color: backgroundColor,
                                                                                child: Center(
                                                                                  // child: Image.network(
                                                                                  //   "$imageUri/${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].assetEdition?.assetsData?.thumbnailUrl}",
                                                                                  //   // height: 300.h,
                                                                                  //   width: double.infinity.w,
                                                                                  //   fit: BoxFit.cover,
                                                                                  //   loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                                                                  //     if (loadingProgress == null) {
                                                                                  //       return child;
                                                                                  //     }
                                                                                  //     return Center(
                                                                                  //       child: CircularProgressIndicator(
                                                                                  //         color: colorBlue,
                                                                                  //         value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                                                                  //       ),
                                                                                  //     );
                                                                                  //   },
                                                                                  //   errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                                                                                  //     return SizedBox(
                                                                                  //       height: 297.h,
                                                                                  //       width: 297.w,
                                                                                  //       child: Column(
                                                                                  //         mainAxisAlignment: MainAxisAlignment.center,
                                                                                  //         children: [
                                                                                  //           Row(
                                                                                  //             mainAxisAlignment: MainAxisAlignment.center,
                                                                                  //             children: [
                                                                                  //               Image.asset(
                                                                                  //                 AppImages.brokenImage,
                                                                                  //                 height: 40.h,
                                                                                  //                 width: 40.w,
                                                                                  //               ),
                                                                                  //               horSpace(6.w),
                                                                                  //               const Text(
                                                                                  //                 'Watch',
                                                                                  //                 style: TextStyle(fontSize: 20),
                                                                                  //               ),
                                                                                  //             ],
                                                                                  //           ),
                                                                                  //         ],
                                                                                  //       ),
                                                                                  //     );
                                                                                  //   },
                                                                                  // ),
                                                                                  child: CachedNetworkImage(
                                                                                    imageUrl: "$imageUri/${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].assetEdition?.assetsData?.thumbnailUrl}",
                                                                                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                                                                    errorWidget: (context, url, error) => const Icon(Icons.error),
                                                                                    fit: BoxFit.cover,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                              verSpace(15.h),
                                                                         
                                                                            Row(
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              children: [
                                                                                Expanded(
                                                                                  child: Column(
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                      getCustomText(name ?? '', 18.sp, Colors.black),
                                                                                      verSpace(10.h),
                                                                                      getCustomText(
                                                                                        "(c) ${productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.year ?? ''}",
                                                                                        16.sp,
                                                                                        black131313,
                                                                                      ),
                                                                                      verSpace(10.h),
                                                                                      // Removed inner Expanded if not necessary; use Padding directly.
                                                                                      Padding(
                                                                                        padding: EdgeInsets.only(right: 16.0.w),
                                                                                        child: getCustomText(
                                                                                          "${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].assetEdition?.assetsData?.refNo}",
                                                                                          15.sp,
                                                                                          taupeGray,
                                                                                          weight: FontWeight.w300,
                                                                                          maxLines: 2,
                                                                                          overflow: TextOverflow.ellipsis,
                                                                                        ),
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                                Expanded(
                                                                                  child: Column(
                                                                                    children: [
                                                                                      Row(
                                                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                                                        children: [
                                                                                          Container(width: 2, height: 30, color: Colors.black),
                                                                                          const SizedBox(width: 8),
                                                                                          Flexible(
                                                                                            child: getCustomText(
                                                                                              auction?.lotNumber ?? '',
                                                                                              16.sp,
                                                                                              black131313,
                                                                                              maxLines: 1,
                                                                                              overflow: TextOverflow.ellipsis,
                                                                                            ),
                                                                                          ),
                                                                                          const SizedBox(width: 8),
                                                                                          Container(width: 2, height: 30, color: Colors.black),
                                                                                          const SizedBox(width: 20),
                                                                                          Column(
                                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                                            children: [
                                                                                              getCustomText(
                                                                                                auctionEndDate,
                                                                                                14.sp,
                                                                                                black131313,
                                                                                              ),
                                                                                              getCustomText(
                                                                                                // (status == "expired" || status == "ended")
                                                                                                //     ? "Realised : "
                                                                                                //     : "${auction?.currentBidData == null ? StringFile.startingBid : StringFile.currentBid} : ",
                                                                                                StringFile.startingBid,
                                                                                                14.sp,
                                                                                                black131313,
                                                                                              ),
                                                                                              getCustomText(
                                                                                                // status == "ended"
                                                                                                //     ? formatBidAmount('$average')
                                                                                                    // : 
                                                                                                    formatBidAmount(
                                                                                                        auction?.currentBidData == null
                                                                                                            ? (auction?.bidAmount ?? '')
                                                                                                            : (auction?.currentBidData?.bidAmount ?? ''),
                                                                                                      ),
                                                                                                15.sp,
                                                                                                black131313,
                                                                                                weight: FontWeight.w600,
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                             verSpace(30.h),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      );
                                                                    },
                                                                  ),
                                                                );
                                                    },
                                                  ),
                                                  verSpace(10.h),
                                                  Padding(
                                                    padding: EdgeInsets.only(right: 15.0.w),
                                                    child: CustomAppButton(
                                                      // text: StringFile.goToAuction,
                                                      text : 'View All',
                                                      color: black131313,
                                                      textColor: backgroundColor,
                                                      buttonTapped: () async {
                                                         await productController.getHighlightRedirection();
                                                          auctionController.showCatalogueAuctionWidget.value = true;
                                                          routeToScreen(productController.redirectionScreen.value);
                                                        // Get.toNamed(Pages.routeFaqPage);
                                                      },
                                                    ),
                                                  ),
                                                  verSpace(50.h),
                                                ],
                                              ),
                                            ),
                                          ),
                                        //End @214
                                          ],
                                        ),
                                        
                                        verSpace(70.h),
                                        const FooterBarMobile(),
                                      ],
                                    ),
                                   // Loading overlay
                                    if (productController.isLoading.value)
                                      Positioned.fill(
                                        child: Container(
                                          color: Colors.white.withOpacity(0.7), // Optional: dim background
                                          child: const Center(child: CircularProgressIndicator()),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          );
                        },
                      );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget commonColumnData(String title) {
    return getCustomText(title, 15.sp, black131313, weight: FontWeight.w500);
  }
  
 void routeToScreen(String redirectionScreen) { 
  
  final Map<String, String> screenToRoute = {
    'Services': Pages.routeServices,
    'Home': Pages.routeHomev1,
    'auctions': Pages.routeAuction,
    'Buy': Pages.routeBuyPage,
    'Sell': Pages.routeSellPage,
    'Museum': Pages.routeMuseumMobilePage,
    'Media': Pages.routeMediaPage,
    'Events': Pages.routeEventsScreen,
    'About': Pages.routeAboutUsPage,
    'ConnectWithUs': Pages.routeContactScreen,
    'Faqs': Pages.routeFaqPage,


    // 'MyProfile': Pages.routeMyProfile,
    // "MyDashboard":Pages.routeMyDashboard,
    // 'ProductPage': Pages.routeProductPage,
    // 'ProductBidNowPage': Pages.routeProductBidNowPage,
    // 'ProductPageRegisterForm': Pages.routeProductPageRegisterForm,
    // 'BuyNowDetail': Pages.routeBuyNowDetail,
    // 'ReadMorePage': Pages.routeEventsReadMoreScreen,
    // 'HostAnEventScreen': Pages.routeHostAnEventScreen,
    // 'FavoriteScreen': Pages.routeFavoriteScreen,
    // 'AuctionViewAllListScreen': Pages.routeAuctionViewAllListScreen,
    // 'Privacy_Policy': Pages.routePrivacyPolicy,
    // 'TermsAndConditions': Pages.routeTermsAndConditions,
    // 'SellYourWatch': Pages.routeSellYourWatch,
    // 'ForgetPasswordScreen': Pages.routeForgetPasswordScreen,
  };

  String routePath = screenToRoute[redirectionScreen] ?? Pages.routeHomev1;
  Get.toNamed(routePath);
}

}

class ProductDataOpenClass extends StatefulWidget {
  final index;
  final String description;

  const ProductDataOpenClass({super.key, this.index, required this.description});

  @override
  State<ProductDataOpenClass> createState() => _ProductDataOpenClassState();
}

class _ProductDataOpenClassState extends State<ProductDataOpenClass> {
  bool dataValue = false;
  @override
  Widget build(BuildContext context) {
    printMyLog("description=====>${widget.description}");
    return WillPopScope(
      onWillPop: () async {
        return true; // Allow back navigation
      },
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                dataValue = !dataValue;
              });
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    getCustomText("${commonAppBar.productController.dataList[widget.index]["title"]}", 17.sp, darkGray, weight: FontWeight.w400),
                    const Spacer(),
                    Icon(
                      dataValue == true ? Icons.remove : Icons.add,
                      color: darkGray,
                    ),
                  ],
                ),
                commonContainer(),
                dataValue == true
                    ? Padding(
                        padding: const EdgeInsets.only(top: 15.0),
                        child: widget.index == 0
                            ? FutureBuilder<List<WatchDetail>>(
                                // future: parseWatchDetails(widget.description.trim()),
                                future: parseWatchDetailsInBackground(widget.description.trim()),
                                builder: (context, snapshot) {
                                  if (snapshot.data == null) {
                                    return const SizedBox();
                                  }
                                  List<WatchDetail>? watchDetails1 = snapshot.data;
                                  print('Ram ... watchDetails1.lenght ${watchDetails1!.length}');
                                  final Map<String?, dynamic> filteredWatchDetails = {};
                                  for (var detail in watchDetails1!) {
                                    // If the title is already added but its value is null, replace it with a specific value if available
                                    if (filteredWatchDetails.containsKey(detail.title)) {
                                      if (filteredWatchDetails[detail.title] == null && detail.value != null) {
                                        filteredWatchDetails[detail.title] = detail.value;
                                      }
                                    } else {
                                      // Add the title and its value to the map
                                      filteredWatchDetails[detail.title] = detail.value;
                                    }
                                  }

                                  // Convert the filtered map back into a list
                                  final watchDetails2 = filteredWatchDetails.entries.map((entry) => WatchDetail(title: entry.key, value: entry.value)).toList();

                                  watchDetails2.removeWhere((element) => element.title == null);

                                  return (watchDetails2.isEmpty)
                                      ? getCustomText("Brand\nModel\nRetailed By\nReference\nMovement\nYear\nCalibre\nCase\nMaterial\nBracelet\nBuckle\nDimensions\nThickness\nLength\nWeight\nSignature\nAccessories", 16.sp, black131313, weight: FontWeight.w400, height: 2.h)
                                      : Column(
                                          children: List.generate(
                                            watchDetails2!.length,
                                            (index) {
                                              return Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                    child: getCustomText(
                                                      "${watchDetails2[index].title}",
                                                      16.sp,
                                                      black131313,
                                                      weight: FontWeight.w400,
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: getCustomText(
                                                      watchDetails2[index].value,
                                                      16.sp,
                                                      black131313,
                                                      weight: FontWeight.w400,
                                                    ),
                                                  ),
                                                ],
                                              ).marginOnly(top: 10.h);
                                            },
                                          ),
                                        );
                                },
                              )
                            : widget.index == 1
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      verSpace(5.h),
                                      getCustomText(
                                        commonAppBar.productController.getLotNumbersDetailModel.value.data?.auction?.lotAssay ?? '',
                                        14.sp,
                                        black131313,
                                      ),
                                    ],
                                  )
                                : widget.index == 2
                                    ? Column(children: [
                                        getCustomText(
                                          commonAppBar.productController.getLotNumbersDetailModel.value.data?.auction?.conditionalReportUrl ?? '',
                                          14.sp,
                                          black131313,
                                        ),
                                      ])
                                    : Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          verSpace(5.h),
                                          getCustomText(
                                            commonAppBar.productController.getLotNumbersDetailModel.value.data?.auction?.biography ?? '',
                                            14.sp,
                                            black131313,
                                          ),
                                          verSpace(17.h),
                                        ],
                                      ),
                      )
                    : const SizedBox(),
                verSpace(20.h),
              ],
            ),
          ),
        ],
      ),
    );
  }


Future<List<WatchDetail>> parseWatchDetailsInBackground(String input) async {
  return compute(parseWatchDetails, input);
}

List<WatchDetail> parseWatchDetails(String input) {
  List<WatchDetail> details = [];
  List<String> genericDescriptions = [];

  RegExp regex = RegExp(r"^(\w[\w\s/]*?)\s*\t(.*)$", multiLine: true);
  List<String> lines = input.split('\n');

  for (String line in lines) {
    RegExpMatch? match = regex.firstMatch(line);
    if (match != null && match.groupCount == 2) {
      String title = match.group(1)?.trim() ?? '';
      String value = match.group(2)?.trim() ?? '';
      if (title.isNotEmpty) {
        details.add(WatchDetail(title: title, value: value));
      }
    } else if (line.trim().isNotEmpty) {
      genericDescriptions.add(line.trim());
    }
  }

  for (String description in genericDescriptions) {
    details.add(WatchDetail(value: description));
  }

  return details;
}
  Widget detailsData(String title, String titleName) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.0.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          getCustomText(
            title,
            14.sp,
            darkGray,
          ),
          verSpace(2.h),
          getCustomText(titleName, 16.sp, black131313, weight: FontWeight.w400),
        ],
      ),
    );
  }
}

class AuctionFavorite extends StatefulWidget {
  final String assetId;
  final String auctionId;
  final String endTime;
  final ProductController productController;

  const AuctionFavorite({super.key, required this.assetId, required this.auctionId, required this.endTime, required this.productController});

  @override
  State<AuctionFavorite> createState() => _AuctionFavoriteState();
}

class _AuctionFavoriteState extends State<AuctionFavorite> {
  RxBool favoriteData = false.obs;

  @override
  void initState() {
    print("this ine");
    super.initState();
    if(!widget.productController.isPreviousNextIconClicked.value  && !widget.productController.isFetchingLotDetails.value){
     widget.productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime, 'AuctionFavorite', widget.productController.previousAuctionId?.value ?? '');
    }
    // productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime);
    print("SiyaRam : widget.productController.getLotNumberUserDetail call 4");
    _loadFavoriteState();
  }

  Future<void> _loadFavoriteState() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool isFavorite = preferences.getBool('favorite_${widget.assetId}') ?? false;
    print("isFavorite pan===>${isFavorite}");
    favoriteData.value = isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      _loadFavoriteState2();
      return InkWell(
        onTap: () async {
          print("see here===>1");
          SharedPreferences preferences = await SharedPreferences.getInstance();
          String? token = preferences.getString("token");


          String userID = preferences.getString("UserID") ?? '';
          print("see here===>3");
          if (token == null || userID.isEmpty) {
            print("see here===>4");
            Get.toNamed(Pages.routeLoginPage);
          } else {
            print("see here====5");
            await favoriteApi(widget.assetId);
          }
          print("see here on detail===>${widget.productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.isFavorite}");
        },
        child: favoriteData.value //|| productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.isFavorite == true
            ? const Icon(Icons.bookmark)
            : Icon(
          Icons.bookmark_border,//bookmark_border
          color: black131313,
        ),
      );
    });
  }
  Future<void> _loadFavoriteState2() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool isFavorite = preferences.getBool('favorite_${widget.assetId}') ?? false;

    favoriteData.value = isFavorite;
  }
  Future<void> favoriteApi(String? assetId) async {
    print("show dlg===========>1");
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
              child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ));
        });

    SharedPreferences preferences = await SharedPreferences.getInstance();

    String? token = preferences.getString("token");

    var response = await http.post(Uri.parse("$baseUri/favorite"), headers: {
      "Accept": "application/json",
      'Authorization': 'Bearer $token',
    }, body: {
      "assetId": assetId
    });

    printMyLog("isFavoriteStatusCode=====${response.statusCode}");
    printMyLog("body=====${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      printMyLog("response=====${response.body}");
      printMyLog('value====>${data['data']['isFavorite']}');
      //214@
      bool newFavoriteStatus = data['data']['isFavorite'] == true;

      // Update observable list and refresh
      widget.productController.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.isFavorite = newFavoriteStatus;
      // auctionController.auctionsCatalogueListById.refresh();

      // Update local state and preferences
      favoriteData.value = newFavoriteStatus;
      preferences.setBool('favorite_${widget.assetId}', newFavoriteStatus);
      //End 214@
      Navigator.of(context).pop();
      printMyLog("AKJ===1");
      showCustomToast(
        title: 'Success',
        description: '${data["message"]}',
        type: ToastificationType.success,
        borderColor: greenColor,
        progressColor: greenColor,
        icon: Icons.check_circle,
      );
      await widget.productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime, 'favoriteApi', widget.productController.previousAuctionId?.value ?? '');
      print("SiyaRam : productController.getLotNumberUserDetail call 5");
      await widget.productController.getAuctionLotNumbersIdCall(widget.auctionId).then((_) async {
        arr = widget.productController.auctionLotNumbersIdModel.value.data?.lotNumbers ?? [];
        if (arr != null && (arr?.isNotEmpty ?? false)) {
          if (currentUserLotNumber == null || (currentUserLotNumber?.isEmpty ?? true)) {
            currentUserLotNumber = arr?.first;
          }

          await widget.productController.getLotNumberUserDetail(currentUserLotNumber, widget.auctionId, widget.endTime, 'favoriteApi', widget.productController.previousAuctionId?.value ?? '');
          print("SiyaRam : productController.getLotNumberUserDetail call 6");
        }
      });
      favoriteData.value = data['data']['isFavorite'] == true;

      preferences.setBool('favorite_${widget.assetId}', favoriteData.value);
    } else {
      Navigator.of(context).pop();
      final data = json.decode(response.body);
      String errorMessage = data['error']["message"] ?? "Unknown error";

      printMyLog("AKJ===2");
      printMyLog("AKJ===3 $errorMessage");

      getX.Get.snackbar(
        "Error",
        errorMessage,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        colorText: black131313,
        backgroundColor: whiteColor,
      );

      if (errorMessage == "Invalid token!") {
        Get.toNamed(Pages.routeLoginPage);
      }
    }
  }


}

class WatchDetail {
  String? title;
  String value;

  WatchDetail({this.title, required this.value});
}

class TimeSetClass extends StatelessWidget {
  final String time;
  final String timeName;
  final int? dynamicPhaseCount;
  final Duration differenceSocket;

  const TimeSetClass({super.key, required this.time, required this.timeName, required this.dynamicPhaseCount, required this.differenceSocket});

  @override
  Widget build(BuildContext context) {
    int phaseCount = dynamicPhaseCount ?? 0;
    return Column(
      children: [
        getCustomText(
          time,
          20.sp,
          phaseCount != 6 || differenceSocket.inDays.isNegative || differenceSocket.inHours.remainder(24).isNegative || differenceSocket.inMinutes.remainder(60).isNegative || differenceSocket.inSeconds.remainder(60).isNegative ? black131313 : Colors.red,
          weight: FontWeight.w600,
        ),
        Container(
          height: 1.h,
          width: 60.w,
          color: black131313,
        ),
        verSpace(5.h),
        getCustomText(
          timeName,
          15.sp,
          phaseCount != 6 || differenceSocket.inDays.isNegative || differenceSocket.inHours.remainder(24).isNegative || differenceSocket.inMinutes.remainder(60).isNegative || differenceSocket.inSeconds.remainder(60).isNegative ? taupeGray : Colors.red,
        ),
      ],
    );
  }
}
