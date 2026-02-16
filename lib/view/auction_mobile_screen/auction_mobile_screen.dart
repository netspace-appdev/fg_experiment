import 'dart:convert';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/controller/auction_controller/auction_asset_detail_controller.dart';
import 'package:shaerylproject/controller/product_controller/product_controller.dart';
import 'package:shaerylproject/model/auction_all_counts_model/auction_all_counts_model.dart';
import 'package:shaerylproject/model/auction_catalogue_Id_model/auction_catalogue_Id_model.dart';
import 'package:shaerylproject/model/get_lot_numbers_detail_model/get_lot_numbers_detail_model.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/utils/widgets/custom_dropdown.dart';
import 'package:shaerylproject/view/auction_mobile_screen/auction_filter_screen.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_register_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../../api_service/api_call.dart';


import '../../routes/navigation_routes.dart';
import '../../utils/app_images/app_images.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../controller/home_controller/home_controller.dart';
import '../../controller/auction_controller/auction_mobile_controller.dart';
import 'package:get/get.dart' as getX;
import 'dart:ui' as ui;
import 'package:flutter/gestures.dart';
import '../login_screen/login_screen.dart';
import 'you_tube_video/pages/youTube_video_screen.dart';
import 'package:http/http.dart' as http;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:carousel_slider/carousel_slider.dart' as carousel;

final AuctionController auctionController = Get.put(AuctionController());

class AuctionMobileScreen extends StatefulWidget {
  const AuctionMobileScreen({super.key});

  @override
  State<AuctionMobileScreen> createState() => _AuctionMobileScreenState();
}
RxInt catalogueAuctionListId = 0.obs;

class _AuctionMobileScreenState extends State<AuctionMobileScreen> with WidgetsBindingObserver {

  final ScrollController _scrollController = ScrollController();
  final ScrollController _gridScrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final HomePageController homePageController = Get.put(HomePageController());
  final PageController pageController = PageController();
  final ValueNotifier<int> currentPageNotifier = ValueNotifier<int>(0);
  bool isAtTop = true;
  final GlobalKey _gridKey = GlobalKey();
   final GlobalKey _catalogueKey = GlobalKey(); 
  final carousel.CarouselSliderController _carouselController = carousel.CarouselSliderController();
  int _currentIndex = 0;
  final ProductController productController = Get.put(ProductController());
  String? selectedValueOfMonth;
  String? selectedValueOfYear;
 
  var currentBidAmmount = ''.obs;
  var currentUserId = ''.obs;
  var acutionStatus = ''.obs;
  var bidType = ''.obs;
  
  List<String> dropdownItemsOfYear = List.generate(
    20,
    (index) => (DateTime.now().year - index - 1).toString(),
  );
 
  String? selectedMonth;
  String? selectedYear;
  String? openDropdown;

  final List<String> dropdownItemsOfMonth = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  final List<String> dropdownItemsOfYearCalendar = ['2024', '2025', '2026', '2027', '2028', '2029', '2030'];


  late List<String> dropdownItemsOfMonthResult;
  late List<String> dropdownItemsOfYearResult;


  String selectedValueOfMonthResult = 'All';
  String selectedValueOfYearResult = 'All';
  String selectedValueOfMonthCalendar = 'All'; 
  String selectedValueOfYearCalendar = 'All'; 


  int currentMonth = DateTime.now().month;
  int currentYear = DateTime.now().year;
  void _handleToggle(String? label) {
    setState(() {
      openDropdown = label; 
    });
  }

  String formatBidAmount(String bidAmount) {
    double amount = double.tryParse(bidAmount) ?? 0.0;

    NumberFormat formatter = NumberFormat('#,###');

    return '\$${formatter.format(amount)}';
  }

  double getTextWidth(List<String> texts, TextStyle style) {
    double totalWidth = 0.0;
    for (String text in texts) {
      final TextPainter textPainter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: 1,
        textDirection: ui.TextDirection.ltr,
      )..layout(minWidth: 0, maxWidth: double.infinity);

      totalWidth += textPainter.size.width;
    }
    return totalWidth;
  }

  String? scrollTo;

  bool isFullScreen = false;
  int n = 0, p = 0;
  YoutubePlayerController? _controller;

  @override
  void initState() {
    print("here I am");
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      auctionController.isActive.value = true;
      auctionController.isLotNumber.value = true;
      auctionController.isAuctionAllCounts.value = true;
      auctionController.isCategoryListData.value = true;
      auctionController.isCurrentPageLotNumber.value = true;
      auctionController.jumpToLot.value = false;
      selectedValueOfMonthCalendar = 'All';
      selectedValueOfYearCalendar = 'All'; 
      selectedValueOfMonthResult = 'All';
      selectedValueOfYearResult = 'All';
      dropdownItemsOfMonthResult = ['All', ...dropdownItemsOfMonth];
      dropdownItemsOfYearResult = ['All', ...dropdownItemsOfYearCalendar];
      filterAuctions();
      auctionController.selectedValue.value = 0;
      auctionController.getAuctionLotNumberCall(auctionController.selectedText.value);
      auctionController.getAuctionAllCountsCall(auctionController.isSearchingController.text);
      auctionController.getCategoryListData();
      auctionController.getBrandName();
      final arguments = Get.arguments;
      scrollTo = arguments != null ? arguments['scrollTo'] : null;

      if (scrollTo == 'upcomming') {
        Future.delayed(const Duration(seconds: 2), () {
          final context = auctionController.getLiveAuctionKey.currentContext;
          if (context != null) {
            Scrollable.ensureVisible(
              context,
              duration: const Duration(seconds: 1),
            );
          } else {
            printMyLog('Context is null. Ensure getLiveAuctionKey is correctly initialized.');
          }
        });
      }

      if (_scrollController.hasClients) {
        _startAnimating();
      }
      auctionController.getAuctionCaraousalsData();

      _scrollController.addListener(() {
      setState(() {
        isAtTop = _scrollController.position.pixels == 0;
      });
    });
      
    });
  }
  
  

  List<String> generateYearDropdownItems() {
    int currentYear = DateTime.now().year;
    List<String> years = ['All'];
    for (int year = currentYear; year >= currentYear - 19; year--) {
      years.add(year.toString());
    }
    return years;
  }

 
  List<ListElement> getPassedAuctionsByMonthYear1(List<ListElement> list, String? month, String? year) {
    const monthMap = {'January': 1, 'February': 2, 'March': 3, 'April': 4, 'May': 5, 'June': 6, 'July': 7, 'August': 8, 'September': 9, 'October': 10, 'November': 11, 'December': 12};

   
    if (month == 'All' && year == 'All') {
      return list.where((auction) {
        if (auction.auctionEndDate != null) {
          return auction.auctionEndDate!.isBefore(DateTime.now());
        }
        return false;
      }).toList();
    }
    if (month == 'All' && year != null) {
      int parsedYear = int.tryParse(year) ?? 0;
      return list.where((auction) {
        if (auction.auctionEndDate != null) {
          return auction.auctionEndDate!.isBefore(DateTime.now()) && auction.auctionEndDate!.year == parsedYear;
        }
        return false;
      }).toList();
    }
    if (month != null && year == 'All') {
      int parsedMonth = monthMap[month] ?? 0; 
      return list.where((auction) {
        if (auction.auctionEndDate != null) {
          return auction.auctionEndDate!.isBefore(DateTime.now()) && auction.auctionEndDate!.month == parsedMonth;
        }
        return false;
      }).toList();
    }
   
    if (month != null && year != null) {
      int parsedMonth = monthMap[month] ?? 0; 
      int parsedYear = int.tryParse(year) ?? 0; 

      return list.where((auction) {
        if (auction.auctionEndDate != null) {
          return auction.auctionEndDate!.isBefore(DateTime.now()) && auction.auctionEndDate!.month == parsedMonth && auction.auctionEndDate!.year == parsedYear;
        }
        return false;
      }).toList();
    }
    return [];
  }

  List<String> sources = [];
 
List<ListElement> getMergedAuctionsByMonthYear1(List<ListElement> list, String? month, String? year) {
  const monthMap = {
    'January': 1, 'February': 2, 'March': 3, 'April': 4, 'May': 5, 'June': 6,
    'July': 7, 'August': 8, 'September': 9, 'October': 10, 'November': 11, 'December': 12
  };

  DateTime now = DateTime.now();
  if (month == null || year == null) {
    return [];
  }

  int parsedMonth = monthMap[month] ?? 0;
  int parsedYear = int.tryParse(year) ?? 0;

  List<MapEntry<ListElement, String>> auctionEntries = [];

  if (month == 'All' && year == 'All') {
    list.forEach((auction) {
      if (auction.auctionStartDate != null) {
        if (auction.auctionEndDate != null && 
            auction.auctionStartDate!.isBefore(now) && 
            auction.auctionEndDate!.isAfter(now)) {
          auctionEntries.add(MapEntry(auction, 'Live'));
        } else if (auction.auctionStartDate!.isAfter(now)) {
          auctionEntries.add(MapEntry(auction, 'Upcoming'));
        }
      }
    });

    auctionEntries.sort((a, b) => b.key.auctionStartDate!.compareTo(a.key.auctionStartDate!));
    
    sources.clear();
    sources.addAll(auctionEntries.map((e) => e.value));
    
    return auctionEntries.map((e) => e.key).toList();
  }

  list.forEach((auction) {
    if (auction.auctionStartDate != null) {
      bool matchesMonth = month == 'All' || 
                         auction.auctionStartDate!.month == parsedMonth || 
                         (auction.auctionEndDate != null && auction.auctionEndDate!.month == parsedMonth);
      
      bool matchesYear = year == 'All' || 
                        auction.auctionStartDate!.year == parsedYear || 
                        (auction.auctionEndDate != null && auction.auctionEndDate!.year == parsedYear);

      if (matchesMonth && matchesYear) {
        if (auction.auctionEndDate != null && 
            auction.auctionStartDate!.isBefore(now) && 
            auction.auctionEndDate!.isAfter(now)) {
          auctionEntries.add(MapEntry(auction, 'Live'));
        } else if (auction.auctionStartDate!.isAfter(now)) {
          auctionEntries.add(MapEntry(auction, 'Upcoming'));
        }
      }
    }
  });

  auctionEntries.sort((a, b) => b.key.auctionStartDate!.compareTo(a.key.auctionStartDate!));
  
  // Update sources list in correct order
  sources.clear();
  sources.addAll(auctionEntries.map((e) => e.value));
  
  return auctionEntries.map((e) => e.key).toList();
}

   List<ListElement> passedAuctions = [];
  List<ListElement> mergedAuctions = [];

  List<ListElement> passedAuctions1 = [];
  List<ListElement> mergedAuctions1 = [];

 
  String? token;
  
  int? indexAuctionFavorite;
  
  String? idAuctionFavorite;

  void filterAuctions() async {
    auctionController.isLoading.value = true;
    await auctionController.getAuctionCatalogueData();

    if (auctionController.selectedTab.value != 'calendar') {
      selectedValueOfMonth = selectedValueOfMonthResult;
      selectedValueOfYear = selectedValueOfYearResult;
    } else {
      selectedValueOfMonth = selectedValueOfMonthCalendar;
      selectedValueOfYear = selectedValueOfYearCalendar;
    }
    setState(() {
      
      if (selectedValueOfMonth == 'All' && selectedValueOfYear == 'All') {
        passedAuctions1 = getPassedAuctionsByMonthYear1(auctionController.auctionsCatalogueList, selectedValueOfMonth, selectedValueOfYear);
        mergedAuctions1 = getMergedAuctionsByMonthYear1(auctionController.auctionsCatalogueList, selectedValueOfMonth, selectedValueOfYear);
      }
      
      else if (selectedValueOfMonth != null && (selectedValueOfYear == null || selectedValueOfYear == 'All')) {
        passedAuctions1 = []; 
        
      }
    
      else {
        mergedAuctions1 = getMergedAuctionsByMonthYear1(auctionController.auctionsCatalogueList, selectedValueOfMonth, selectedValueOfYear);
        passedAuctions1 = getPassedAuctionsByMonthYear1(auctionController.auctionsCatalogueList, selectedValueOfMonth, selectedValueOfYear);
      }
    });
     mergedAuctions1 = getMergedAuctionsByMonthYear1(
                auctionController.auctionsCatalogueList, selectedValueOfMonth, selectedValueOfYear);
            passedAuctions1 = getPassedAuctionsByMonthYear1(
                auctionController.auctionsCatalogueList, selectedValueOfMonth, selectedValueOfYear);
    auctionController.isLoading.value = false;
  }

  Future<void> refreshData() async {
    auctionController.isActive.value = true;
    // await auctionController.getAuctionData(
    //   auctionController.selectedText.value,
    //   auctionController.auctionController.selectedCategoryId.value,
    //   auctionController.isSearchingController.text,
    // );

    // await auctionController.getAuctionCatalogueData(
    //     // auctionController.selectedText.value,
    //     // auctionController.auctionController.selectedCategoryId.value,
    //     // auctionController.isSearchingController.text,
    //     );

    // auctionController.isActive.value = false;
  }

  void _startAnimating() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(10);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.detached || state == AppLifecycleState.paused) {
      stopActivity();
    }
  }

  void stopActivity() {
    if (_controller == null) {
      return;
    }
    _controller?.stopVideo();
    printMyLog("Activity stopped!");
  }
 
 void scrollToBottomFloatingActionButton() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void scrollToTopFloatingActionButton() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }
 void goToTopOfGridView(){
      WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null) {
        final position = box.localToGlobal(Offset.zero).dy;
        // Add an additional negative offset to scroll further up
         const extraOffset = -200.0; // Adjust this value as needed
        _scrollController.animateTo(
          position + _scrollController.offset  + extraOffset,
          duration: const Duration(milliseconds: 1),
          curve: Curves.easeInOut,
        );
      }
  });
  }
  void goToTopOfCatalogueView(){
      WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? box = _catalogueKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null) {
        final position = box.localToGlobal(Offset.zero).dy;
        // Add an additional negative offset to scroll further up
         const extraOffset = -200.0; // Adjust this value as needed
        _scrollController.animateTo(
          position + _scrollController.offset  + extraOffset,
          duration: const Duration(milliseconds: 1),
          curve: Curves.easeInOut,
        );
      }
  });
  }
  Future<void> _handleButtonTap(String auctionRegistrationUrl) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    token = preferences.getString("token") ?? '';
    Uri uri = Uri.parse(auctionRegistrationUrl);
    String queryParameters = uri.query; 
    String auctionId = uri.queryParameters['auctionId'] ?? ""; 
    List<String> parts = queryParameters.split('=');
    String keyParameter = parts[0]; 
    if (token!.isEmpty || userID.isEmpty || await homePageController.isTokenExpired()) {
      Get.toNamed(Pages.routeLoginPage);
    } else if(auctionRegistrationUrl.isEmpty ){
       Get.toNamed(Pages.routeAuction);
    } else if(keyParameter != "auctionId"){
       Get.toNamed(Pages.routeAuction);
    } else {
       Get.toNamed(
        Pages.routeProductPageRegisterForm,
        arguments: {
          'eventId': auctionId,
          'determineButtonTextCallback': _determineButtonText,
        },
      );
    } 
  }
 Future<void> _determineButtonText() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    token = preferences.getString("token") ?? '';
  }
  
  @override
  dispose() {
    _scrollController.dispose();
    _controller?.pauseVideo();
    WidgetsBinding.instance.removeObserver(this);
    stopActivity();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    auctionController.idList = [
      '',
      "${auctionController.categoryListModel.value.data?.categoryList?[3].id},${auctionController.categoryListModel.value.data?.categoryList?[2].id}",
      "${auctionController.categoryListModel.value.data?.categoryList?[1].id}",
      "${auctionController.categoryListModel.value.data?.categoryList?[0].id}",
    ];
    printMyLog("idList===$auctionController.idList");
    printMyLog("Pocket Watches = 1 : ${auctionController.categoryListModel.value.data?.categoryList?[0].name} ${auctionController.categoryListModel.value.data?.categoryList?[0].id}");
    return WillPopScope(
      onWillPop: () async {
        _controller?.pauseVideo();
        _controller?.close(); 
        // await auctionController.getAuctionCatalogueDataById(
        //         id: catalogueAuctionListId.value,
        //         categoryId: auctionController.selectedCategoryId.value,
        //         searchBrand: auctionController.isSearchingController.text,
        //         // fromTap: true,
        //       );
        auctionController.currentPage.value = 1;
        
        stopActivity();
        auctionController.isShowAll.value = false;
        auctionController.isActive.value = false;
        auctionController.jumpToLot.value = false;
        auctionController.isSearching.value = false;
        auctionController.isSearchingController.clear();
        auctionController.selectedValue.value = 0;
      //  AuctionFavorite(
      //           index: indexAuctionFavorite!,
      //           assetId: idAuctionFavorite!,
      //         );
        selectedValueOfMonthCalendar = 'All';
        selectedValueOfYearCalendar = 'All'; 
        selectedValueOfMonthResult = 'All';
        selectedValueOfYearResult = 'All';
        dropdownItemsOfMonthResult = ['All', ...dropdownItemsOfMonth];
        dropdownItemsOfYearResult = ['All', ...dropdownItemsOfYearCalendar];
         filterAuctions();  
        auctionController.selectedCategoryId.value = '';

        return true;
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawer: Drawer(
          width: double.infinity,
          backgroundColor: black131313,
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(top: 50.h, right: 16.w, left: 16.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () async {
                        Get.back();
                      },
                      child: Icon(
                        Icons.close,
                        color: backgroundColor,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Get.toNamed(Pages.routeHomev1);
                      },
                      child: SvgPicture.asset(
                        AppImages.logoImage,
                        height: 28.h,
                        width: 172.w,
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        SharedPreferences preferences = await SharedPreferences.getInstance();
                        String userID = preferences.getString("UserID") ?? '';
                        String token = preferences.getString("token") ?? '';
                        if (token.isEmpty || userID.isEmpty || await homePageController.isTokenExpired()) {
                          Get.offAll(() => const LoginScreen());
                        } else {
                          Get.toNamed(Pages.routeMyProfile);
                        }
                        stopActivity();
                      },
                      child: getAssetImage(AppImages.profilePic, 20.w, 20.h),
                    ),
                  ],
                ),
              ),
              verSpace(50.h),
              ...homePageController.drawerList.map((item) {
                return ListTile(
                  title: getCustomText(
                    item,
                    20.sp,
                    backgroundColor,
                  ),
                  onTap: () async {
                    auctionController.showCatalogueAuctionWidget.value = true;
                      if( loginController.emailController.text.isNotEmpty){
                        loginController.emailController.clear();
                      }
                      if(loginController.passwordController.text.isNotEmpty){
                        loginController.passwordController.clear();
                      }
                     if (item == StringFile.auction) {
                      auctionController.selectedAuction.value = 0;
                      auctionController.selectedTab.value = 'calendar';
                      selectedValueOfMonthCalendar = 'All';
                      selectedValueOfYearCalendar = 'All';
                      selectedValueOfMonthResult = 'All';
                      selectedValueOfYearResult = 'All';
                      dropdownItemsOfMonthResult = ['All', ...dropdownItemsOfMonth];
                      dropdownItemsOfYearResult = ['All', ...dropdownItemsOfYearCalendar];
                      auctionController.selectedValue.value = 0;
                      auctionController.selectedCategoryId.value = '';
                      printMyLog("Selected Category ID: ${auctionController.selectedCategoryId.value}");
                      filterAuctions();
                      goToTopOfCatalogueView();
                      auctionController.isSearchingController.clear();
                    }
                    // auctionController.selectedCategoryId.value = '';
                    // productController.previousAuctionId!.value = productController.auctionId!.value;
                    printMyLog("Pausing video...");
                    stopActivity();
                    SharedPreferences preferences = await SharedPreferences.getInstance();
                    preferences.setString("routeName", homePageController.routeMap[item] ?? Pages.routeDefaultPage);
                    String routeName = preferences.getString("routeName") ?? '';
                    Get.back();
                    Get.toNamed(homePageController.routeMap[item] ?? Pages.routeDefaultPage);
                  },
                );
              }).toList(),
            ],
          ),
        ),
        body: WillPopScope(
          onWillPop: () async {
            auctionController.selectedTab.value = 'calendar';
            auctionController.selectedAuction.value = 0;
            // if (auctionController.isCatalogueAuctionList.value == false) {
            //   auctionController.isCatalogueAuctionList.value = true;
            //   return false;
            // } else {
            //   return true;
            // }
            // Debug prints
              // Debug prints
              debugPrint("Back pressed - index: $indexAuctionFavorite, id: $idAuctionFavorite");
             if (auctionController.showCatalogueAuctionWidget.value == false) {
              auctionController.showCatalogueAuctionWidget.value = true;
              return false;
            } else {
              return true;
            }
          },
          child: GestureDetector(
            onTap: () {
              stopActivity();
            },
            child: Column(
              children: [
                Visibility(
                  visible: !isFullScreen,
                  child: CommonAppBar1(
                    scaffoldKey: _scaffoldKey,
                    scrollController: _scrollController,
                   ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    // controller: _gridScrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Visibility(
                          visible: !isFullScreen,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              verSpace(20.h),
                              // Obx(() {
                              //   final mobileAuctions = auctionController.auctionsCaraousalsList
                              //   .where((auction) => auction.datumFor == "mobile")
                              //   .toList();
                              //   if (mobileAuctions.isEmpty) {
                              //     return const SizedBox(
                              //       height: 220,
                              //       child: Center(child: Text("No Auctions Image Available")),
                              //     );
                              //   }
                              //   return CarouselSlider.builder(
                              //     itemCount: mobileAuctions.length,
                              //     itemBuilder: (context, index, realIndex) {
                              //       final auction = mobileAuctions[index];
                              //       return Column(
                              //         crossAxisAlignment: CrossAxisAlignment.start,
                              //         children: [
                              //           // Display image if available
                              //           auction.imageUrl.isNotEmpty
                              //                   ? CachedNetworkImage(
                              //                   imageUrl: auction.imageUrl,
                              //                   height: 400.h,
                              //                   width: double.infinity,
                              //                   fit: BoxFit.cover,
                              //                 )
                              //               : Container(
                              //                   height: 400.h,
                              //                   color: Colors.grey,
                              //                   child: const Center(
                              //                     child: Icon(Icons.image_not_supported),
                              //                   ),
                              //                 ),
                              //           const SizedBox(height: 8),
                              //           Padding(
                              //             padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              //             child: Text(
                              //               auction.heading ?? "No Heading",
                              //               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                              //               maxLines: 1,
                              //               overflow: TextOverflow.ellipsis,
                              //             ),
                              //           ),
                              //           const SizedBox(height: 4),
                              //           Padding(
                              //             padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              //             child: Text(
                              //               auction.text ?? "",
                              //               style: const TextStyle(fontSize: 15),
                              //               maxLines: 2,
                              //               overflow: TextOverflow.ellipsis,
                              //             ),
                              //           ),
                              //           verSpace(40.h),
                              //           Padding(
                              //                                         padding: const EdgeInsets.only(left: 10,right: 10),
                              //                                         child: CustomAppButton(
                              //                                           text:mobileAuctions[index].buttonText!,
                              //                                           color: black131313,
                              //                                           textColor: backgroundColor,
                              //                                           buttonTapped: () {
                              //                                             Get.toNamed(
                              //                                               Pages.routeServices,
                              //                                             );
                              //                                           },
                              //                                         ),
                              //                                       ),
                              //         ],
                              //       );
                              //     },
                              //     options: CarouselOptions(
                              //       height: 600.h,
                              //       autoPlay: true,
                              //       autoPlayInterval: const Duration(seconds: 3),
                              //       // autoPlayAnimationDuration: const Duration(milliseconds: 800),
                              //       // enlargeCenterPage: true,
                              //       viewportFraction: 1.0,
                              //     ),
                              //   );
                              // }),
                              Obx((){
                                // Filter the list to only include auctions for "mobile"
                                  final mobileAuctions = auctionController.auctionsCaraousalsList
                                      .where((auction) => auction.datumFor == "mobile")
                                      .toList();

                                  if (mobileAuctions.isEmpty) {
                                    return const SizedBox(
                                      height: 220,
                                      child: Center(child: Text("No Auctions Image Available")),
                                    );
                                  }
                                 return Container(
                                  color: backgroundColor,
                                   child: Column(
                                    children: [
                                      CarouselSlider.builder(
                                        key: _catalogueKey,
                                        carouselController: _carouselController,
                                        itemCount: mobileAuctions.length,
                                        itemBuilder: (context, index, realIndex) {
                                          final auction = mobileAuctions[index];
                                          return Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              auction.imageUrl.isNotEmpty
                                                  ? Container(
                                                     color: Colors.white,
                                                     margin: EdgeInsets.symmetric(horizontal: 8.w),
                                                    child: ConstrainedBox(
                                                      constraints: BoxConstraints(
                                                        maxWidth: MediaQuery.of(context).size.width,
                                                      ),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        SizedBox(
                                                          child: Row(
                                                            children: [
                                                              Flexible(
                                                              flex: 1,
                                                              child: Container(
                                                                margin: EdgeInsets.only(right: 4.w),
                                                                child:  CachedNetworkImage(
                                                                  ///pancode
                                                                  memCacheHeight: 300, //
                                                                imageUrl: auction.imageUrl,
                                                                width: double.infinity,
                                                                height: 400.h,
                                                                fit: BoxFit.cover,
                                                                placeholder: (context, url) =>  SizedBox(
                                                                  width: 40,
                                                                  height: 40,
                                                                  child: Transform.scale(
                                                                    scale: 0.1,
                                                                    child: const CircularProgressIndicator(
                                                                    ),
                                                                  ),
                                                                ),
                                                               errorWidget: (context, url, error) {
                                                               print("Image load error: $error for URL: $url");
                                                               return const Text("Failed to load image");
                                                                },
                                                                errorListener: (exception) {
                                                               print("CachedNetworkImage exception: $exception");
                                                                },
                                                              ),
                                                              ),
                                                                ),
                                                              Flexible(
                                                                flex: 1,
                                                                child: Container(
                                                                  margin: EdgeInsets.only(left: 4.w),
                                                                  child: CachedNetworkImage(
                                                                    ///pancode
                                                                    memCacheHeight: 300, //
                                                                imageUrl: auction.imageUrl1!,
                                                                width: double.infinity,
                                                                height: 400.h,
                                                                fit: BoxFit.cover,
                                                                placeholder: (context, url) =>  SizedBox(
                                                                  width: 40,
                                                                  height: 40,
                                                                  child: Transform.scale(
                                                                    scale: 0.1,
                                                                    child: const CircularProgressIndicator(
                                                                    ),
                                                                  ),
                                                                ),
                                                               errorWidget: (context, url, error) {
                                                               print("Image load error: $error for URL: $url");
                                                               return const Text("Failed to load image");
                                                                },
                                                                errorListener: (exception) {
                                                               print("CachedNetworkImage exception: $exception");
                                                                },
                                                              ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  )
                                                  )
                                                  : Container(
                                                      height: 400.h,
                                                      color: Colors.grey,
                                                      child: const Center(
                                                        child: Icon(Icons.image_not_supported),
                                                      ),
                                                    ),
                                              const SizedBox(height: 8),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                                child: Text(
                                                  auction.heading ?? "No Heading",
                                                  style: const TextStyle(
                                                      fontWeight: FontWeight.bold, fontSize: 25),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                                child: Text(
                                                  auction.text ?? "",
                                                  style: const TextStyle(fontSize: 15),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              // Some extra vertical space
                                              SizedBox(height: 40.h),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.only(left: 10.0, right: 10.0),
                                                child: CustomAppButton(
                                                  text: auction.buttonText!,
                                                  color: black131313,
                                                  textColor: backgroundColor,
                                                  buttonTapped: () {
                                                    // Get.toNamed(Pages.routeServices);
                                                        _handleButtonTap(auction.auctionRegistrationUrl!);
                                                  },
                                                ),
                                              ),
                                            ],
                                          );

                                        },
                                        options: CarouselOptions(
                                          height: 600.h,
                                          autoPlay: true,
                                          autoPlayInterval: const Duration(seconds: 3),
                                          viewportFraction: 1.0,
                                          onPageChanged: (index, reason) {
                                            setState(() {
                                              _currentIndex = index;
                                            });
                                          },
                                        ),
                                      ),
                                      verSpace(20.h),
                                      Padding(
                                        padding: EdgeInsets.only(left: 16.w, right: 16.w),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                _carouselController.previousPage(
                                                  duration: const Duration(milliseconds: 300),
                                                  curve: Curves.easeInOut,
                                                );
                                              },
                                              child: Icon(
                                                Icons.arrow_back,
                                                color: black131313,
                                              ),
                                            ),
                                              Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 12, vertical: 4),
                                              decoration: BoxDecoration(
                                                // color: Colors.black45,
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                "${_currentIndex + 1} / ${mobileAuctions.length}",
                                                style: const TextStyle(
                                                    color: Colors.black, fontSize: 16),
                                              ),
                                            ),
                                              GestureDetector(
                                              onTap: () {
                                                _carouselController.nextPage(
                                                  duration: const Duration(milliseconds: 300),
                                                  curve: Curves.easeInOut,
                                                );
                                              },
                                              child: Icon(
                                                Icons.arrow_forward_outlined,
                                                color: black131313,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      verSpace(50.h),
                                      getCustomText(
                                        "Auction",
                                        48.sp,
                                       black131313,
                                       weight: FontWeight.w600,
                                      ),
                                      verSpace(50.h),
                                    ],
                               ),
                                 );
                              }),
                              Obx(
                                () {
                                  return auctionController.isActive.value
                                      ? Center(
                                          child: SizedBox(
                                            width: double.infinity,
                                            height: 500.h,
                                            child: const Center(child: CircularProgressIndicator()),
                                          ),
                                        )
                                      : Container(
                                          width: double.infinity,
                                          color: backgroundColor,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              verSpace(20.h),
                                              // !auctionController.isCatalogueAuctionList.value
                                              !auctionController.showCatalogueAuctionWidget.value
                                                  ? Container(
                                                      height: 45.h,
                                                      width: double.infinity.w,
                                                      decoration: BoxDecoration(color: backgroundColor, border: Border.all(color: colorBlack26)),
                                                      child: Padding(
                                                        padding: EdgeInsets.symmetric(horizontal: 10.0.w),
                                                        child: Obx(
                                                          () {
                                                            final auctionModel = auctionController.auctionModel.value;
                                                            final auctionDataList = auctionModel.data;

                                                            if (auctionDataList != null) {
                                                              final uniqueLotNumbers = <String>{};
                                                              auctionDataList.removeWhere((auctionData) => !uniqueLotNumbers.add(auctionData.lotNumber!));

                                                              if (auctionDataList.every((auctionData) => auctionData.lotNumber != auctionController.selectedLotNumValue)) {
                                                                auctionController.selectedLotNumValue = null;
                                                              }
                                                              return !auctionController.showCatalogueAuctionWidget.value
                                                                  ? Row(
                                                                      children: [
                                                                        const Spacer(),
                                                                        Obx(
                                                                          () {
                                                                            return auctionController.isSearching.value
                                                                                ? Padding(
                                                                                    padding: EdgeInsets.symmetric(vertical: 4.0.h),
                                                                                    child: TextField(
                                                                                      controller: auctionController.isSearchingController,
                                                                                      autofocus: false,
                                                                                      textInputAction: TextInputAction.done,
                                                                                      onSubmitted: (_) {
                                                                                        auctionController.isSearching.value = false;
                                                                                        auctionController.getAuctionCatalogueDataById(
                                                                                          id: catalogueAuctionListId.value, 
                                                                                          categoryId: auctionController.selectedCategoryId.value, 
                                                                                          searchBrand: auctionController.isSearchingController.text, 
                                                                                          fromTap: true);
                                                                                        auctionController.getAuctionCatalogueData(
                                                                                          fromTap: true,
                                                                                        );
                                                                                        auctionController.getAuctionAllCountsCall(auctionController.isSearchingController.text);
                                                                                        auctionController.isActive.value = false;
                                                                                      },
                                                                                      onChanged: (value) {
                                                                                        if (value.isEmpty) {
                                                                                          // Clear search when empty
                                                                                          auctionController.getAuctionCatalogueDataById(
                                                                                            id: catalogueAuctionListId.value,
                                                                                            categoryId: auctionController.selectedCategoryId.value,
                                                                                            searchBrand: '',
                                                                                            fromTap: true,
                                                                                          );
                                                                                        }
                                                                                        auctionController.getAuctionAllCountsCall(auctionController.isSearchingController.text);
                                                                                        auctionController.isActive.value = false;
                                                                                      },
                                                                                      decoration: InputDecoration(
                                                                                        contentPadding: EdgeInsets.only(top: 11.h, bottom: 0.h, left: 5),
                                                                                        constraints: BoxConstraints(maxWidth: 150.w),
                                                                                        hintText: 'Search',
                                                                                        hintStyle: TextStyle(fontSize: 15.sp),
                                                                                        focusedBorder: OutlineInputBorder(
                                                                                          borderRadius: BorderRadius.circular(5.0),
                                                                                          borderSide: BorderSide(color: black131313),
                                                                                        ),
                                                                                        enabledBorder: OutlineInputBorder(
                                                                                          borderRadius: BorderRadius.circular(5.0),
                                                                                          borderSide: BorderSide(color: black131313),
                                                                                        ),
                                                                                        border: OutlineInputBorder(
                                                                                          borderRadius: BorderRadius.circular(5.0),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  )
                                                                                : const SizedBox();
                                                                          },
                                                                        ),
                                                                        Obx(
                                                                          () {
                                                                            return !auctionController.isSearching.value
                                                                                ? GestureDetector(
                                                                                    onTap: () {
                                                                                      auctionController.isSearching.value = true;
                                                                                      auctionController.jumpToLot.value = false;
                                                                                    },
                                                                                    child: getAssetImage(AppImages.search, 19.w, 19.h, color: darkGray),
                                                                                  )
                                                                                : const SizedBox();
                                                                          },
                                                                        ),
                                                                        horSpace(20.w),
                                                                        InkWell(
                                                                          onTap: () {
                                                                            Get.to(const AuctionFilterScreen());
                                                                          },
                                                                          child: getAssetImage(
                                                                            AppImages.icon,
                                                                            27.w,
                                                                            20.h,
                                                                            color: darkGray,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    )
                                                                  : const SizedBox();
                                                            } else {
                                                              return const Center(child: Text('No auction data available.'));
                                                            }
                                                          },
                                                        ),
                                                      ),
                                                    )
                                                  : const SizedBox(),

                                              // 214 For Auction Cautloge start
                                              verSpace(5.h),
                                              Obx(
                                                () {
                                                  // return auctionController.isCatalogueAuctionList.value
                                                  return auctionController.showCatalogueAuctionWidget.value
                                                      ? Container(
                                                        padding:EdgeInsets.all(16.0.w),
                                                        color: Colors.white,
                                                        child: Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            Row(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                              children: List.generate(
                                                                auctionController.auctionList.length,
                                                                (index) {
                                                                  return GestureDetector(
                                                                    onTap: () {
                                                                      auctionController.selectedAuction.value = index;
                                                                      auctionController.selectedTab.value = index == 0 ? 'calendar' : 'result';
                                                                      //  Fix: Reset both dropdown toggles
                                                                        auctionController.isCalendarDropdownOpen.value = false;
                                                                        auctionController.isResultDropdownOpen.value = false;
                                                                        openDropdown = null;
                                                                      setState(() {
                                                                        if (index == 0) {
                                                                          selectedValueOfMonthCalendar = 'All';
                                                                          selectedValueOfYearCalendar = 'All';
                                                                        } else {
                                                                          selectedValueOfMonthResult = 'All';
                                                                          selectedValueOfYearResult = 'All';
                                                                        }
                                                                        filterAuctions();
                                                                      });
                                                                    },
                                                                    child: Row(
                                                                      children: [
                                                                        Column(
                                                                          children: [
                                                                            Row(
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                // Tab text
                                                                                getCustomText(
                                                                                  auctionController.auctionList[index],
                                                                                  18.sp,
                                                                                  auctionController.selectedAuction.value == index ? black131313 : taupeGray,
                                                                                ),
                                                                              ],
                                                                            ),
                                                                            // Underline for active tab
                                                                            Container(
                                                                              color: auctionController.selectedAuction.value == index ? Colors.black : Colors.transparent,
                                                                              width: 70.h,
                                                                              height: 2.h,
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        index == 0 ? GestureDetector(
                                                                          onTap: (){
                                                                              auctionController.selectedAuction.value = 0;
                                                                              auctionController.isCalendarDropdownOpen.value = !auctionController.isCalendarDropdownOpen.value;
                                                                              auctionController.isResultDropdownOpen.value = false; // close other
                                                                              auctionController.selectedTab.value = 'calendar';
                                                                            setState(() {
                                                                              auctionController.selectedTab.value = 'calendar';
                                                                              selectedValueOfMonthResult = 'All';
                                                                              selectedValueOfYearResult = 'All';
                                                                              openDropdown = null;
                                                                            });
                                                                               filterAuctions();
                                                                          },
                                                                          // child: Icon(
                                                                          //   auctionController.isCalendarDropdownOpen.value
                                                                          //       ? Icons.keyboard_arrow_down
                                                                          //       : Icons.keyboard_arrow_up,
                                                                          // ),
                                                                           child: Obx(() => Icon(
                                                                              auctionController.isCalendarDropdownOpen.value
                                                                                  ? Icons.keyboard_arrow_down
                                                                                  : Icons.keyboard_arrow_up,
                                                                            )),
                                                                        )
                                                                        : GestureDetector(
                                                                          onTap: (){
                                                                              auctionController.selectedAuction.value = 1;
                                                                              auctionController.isResultDropdownOpen.value = !auctionController.isResultDropdownOpen.value;
                                                                              auctionController.isCalendarDropdownOpen.value = false;
                                                                              auctionController.selectedTab.value = 'result';
                                                                             setState(() {
                                                                              auctionController.selectedTab.value != 'calendar';
                                                                              selectedValueOfMonthCalendar = 'All';
                                                                              selectedValueOfYearCalendar = 'All';
                                                                              openDropdown = null;
                                                                            });
                                                                               filterAuctions();
                                                                           },
                                                                          // child: Icon(
                                                                          //   auctionController.isResultDropdownOpen.value
                                                                          //       ? Icons.keyboard_arrow_down
                                                                          //       : Icons.keyboard_arrow_up,
                                                                          // ),
                                                                          child: Obx(() => Icon(
                                                                            auctionController.isResultDropdownOpen.value
                                                                                ? Icons.keyboard_arrow_down
                                                                                : Icons.keyboard_arrow_up,
                                                                          )),
                                                                        ),
                                                                        horSpace(10.w),
                                                                      ],
                                                                    ),
                                                                  );
                                                                },
                                                              ),
                                                            ),
                                                            CustomAppButton(
                                                              text: StringFile.clearAll,
                                                              color: backgroundColor,
                                                              textColor: black131313,
                                                              border: Border.all(color: black131313),
                                                              height: 30.0,
                                                              width: 100.0,
                                                              checkVertical: true,
                                                              buttonTapped: () {
                                                                setState(() {
                                                                  if (auctionController.selectedTab.value != 'calendar') {
                                                                    selectedValueOfMonthResult = 'All';
                                                                    selectedValueOfYearResult = 'All';
                                                                  } else {
                                                                    // selectedValueOfMonthCalendar = dropdownItemsOfMonth[currentMonth - 1];
                                                                    // selectedValueOfYearCalendar = currentYear.toString();
                                                                    selectedValueOfMonthCalendar = 'All';
                                                                    selectedValueOfYearCalendar = 'All';
                                                                  }
                                                                  filterAuctions();
                                                                });
                                                              },
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                      : const SizedBox();
                                                },
                                              ),

                                              Obx(() {
                                                // if (!auctionController.isCatalogueAuctionList.value) return const SizedBox();
                                                if (!auctionController.showCatalogueAuctionWidget.value) return const SizedBox();
                                                bool isCalendarTab = auctionController.selectedTab.value == 'calendar';

                                                List<String> getFilteredMonths(bool isCalendarTab, String? selectedYear) {
                                                  if (isCalendarTab) {
                                                    // Calendar tab: Show current and upcoming months, disable past months for the current year
                                                    if (selectedYear == currentYear.toString()) {
                                                      return dropdownItemsOfMonth.sublist(currentMonth - 1);
                                                    } else {
                                                      // For upcoming years, enable all months
                                                      return dropdownItemsOfMonth;
                                                    }
                                                  } else {
                                                    // Result tab: Show current and past months, disable upcoming months for the current year
                                                    if (selectedYear == currentYear.toString()) {
                                                      return dropdownItemsOfMonth.sublist(0, currentMonth);
                                                    } else {
                                                      // For past years, enable all months
                                                      return dropdownItemsOfMonth;
                                                    }
                                                  }
                                                }

                                                List<String> getFilteredYears(bool isCalendarTab) {
                                                  if (isCalendarTab) {
                                                    // Calendar tab: Show current and upcoming years, disable past years
                                                    return dropdownItemsOfYearCalendar.where((year) => int.parse(year) >= currentYear).toList();
                                                  } else {
                                                    // Result tab: Show current and past years, disable upcoming years
                                                    return generateYearDropdownItems().where((year) => year != "All" && int.parse(year) <= DateTime.now().year).toList();
                                                  }
                                                }

                                                List<String> monthItems = ['All', ...getFilteredMonths(isCalendarTab, isCalendarTab ? selectedValueOfYearCalendar : selectedValueOfYearResult)];
                                                List<String> yearItems = ['All', ...getFilteredYears(isCalendarTab)];

                                                // Disable past or upcoming months/years based on the tab
                                                bool isMonthDisabled(String month, bool isCalendarTab, String? selectedYear) {
                                                  if (month == 'All') return false; // Always enable "All"
                                                  int monthIndex = dropdownItemsOfMonth.indexOf(month);
                                                  if (isCalendarTab) {
                                                    // For the current year, disable past months
                                                    if (selectedYear == currentYear.toString()) {
                                                      return monthIndex < currentMonth - 1;
                                                    } else {
                                                      // For upcoming years, enable all months
                                                      return false;
                                                    }
                                                  } else {
                                                    // For the current year, disable upcoming months
                                                    if (selectedYear == currentYear.toString()) {
                                                      return monthIndex >= currentMonth;
                                                    } else {
                                                      // For past years, enable all months
                                                      return false;
                                                    }
                                                  }
                                                }

                                                bool isYearDisabled(String year, bool isCalendarTab) {
                                                  if (year == 'All') return false; // Always enable "All"
                                                  int yearValue = int.parse(year);
                                                  if (isCalendarTab) {
                                                    // Disable past years in Calendar tab
                                                    return yearValue < currentYear;
                                                  } else {
                                                    // Disable upcoming years in Result tab
                                                    return yearValue > currentYear;
                                                  }
                                                }

                                              return auctionController.isCalendarDropdownOpen.value || auctionController.isResultDropdownOpen.value ?  Container(
                                                color: Colors.white,
                                                child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Container(color: colorBlack26, width: double.infinity.w, height: 1.h),
                                                      verSpace(15.h),
                                                      CustomDropdown(
                                                        label: 'MONTH',
                                                        selectedValue: isCalendarTab ? selectedValueOfMonthCalendar : selectedValueOfMonthResult,
                                                        items: monthItems,
                                                        openDropdown: openDropdown ?? '',
                                                        onToggle: _handleToggle,
                                                        // onToggle: (label) {
                                                        //   setState(() {
                                                        //     openDropdown = openDropdown == label ? null : label;
                                                        //   });
                                                        // },
                                                        onChanged: (String? newValue) {
                                                          setState(() {
                                                            if (isCalendarTab) {
                                                              selectedValueOfMonthCalendar = newValue!;
                                                              if (newValue == 'All') {
                                                                selectedValueOfYearCalendar = 'All';
                                                              }
                                                            } else {
                                                              selectedValueOfMonthResult = newValue!;
                                                              if (newValue == 'All') {
                                                                selectedValueOfYearResult = 'All';
                                                              }
                                                            }
                                                            openDropdown = null;
                                                          });
                                                          filterAuctions();
                                                        },
                                                        isItemDisabled: (String item) => isMonthDisabled(item, isCalendarTab, isCalendarTab ? selectedValueOfYearCalendar : selectedValueOfYearResult), // Disable items
                                                      ),
                                                      verSpace(15.h),
                                                      CustomDropdown(
                                                        label: 'YEAR',
                                                        selectedValue: isCalendarTab ? selectedValueOfYearCalendar : selectedValueOfYearResult,
                                                        items: yearItems,
                                                        openDropdown: openDropdown ?? '',
                                                        onToggle: _handleToggle,
                                                        // onToggle: (label) {
                                                        //   setState(() {
                                                        //     openDropdown = openDropdown == label ? null : label;
                                                        //   });
                                                        // },
                                                        onChanged: (String? newValue) {
                                                          setState(() {
                                                            if (isCalendarTab) {
                                                              selectedValueOfYearCalendar = newValue!;
                                                              if (newValue == 'All') {
                                                                selectedValueOfMonthCalendar = 'All';
                                                              }
                                                            } else {
                                                              selectedValueOfYearResult = newValue!;
                                                              if (newValue == 'All') {
                                                                selectedValueOfMonthResult = 'All';
                                                              }
                                                            }
                                                            openDropdown = null; // Close the dropdown
                                                          });
                                                          filterAuctions();
                                                        },
                                                        isItemDisabled: (String item) => isYearDisabled(item, isCalendarTab), // Disable items
                                                      ),
                                                      verSpace(25.h),
                                                    ],
                                                  ),
                                              ): const SizedBox() ;


                                              }),
                                              // !auctionController.isCatalogueAuctionList.value
                                              !auctionController.showCatalogueAuctionWidget.value
                                                  ? Padding(
                                                      padding: EdgeInsets.only(left: 16.0.w, right: 0.w),
                                                      child: Obx(
                                                        () => SingleChildScrollView(
                                                          scrollDirection: Axis.horizontal,
                                                          child: Row(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            children: List.generate(
                                                                auctionController.auctionList1.length,
                                                                (index) => InkWell(
                                                                      onTap: () {
                                                                        auctionController.selectedValue.value = index;

                                                                        auctionController.isActive.value = true;
                                                                        auctionController.selectedCategoryId.value = auctionController.idList?[index];
                                                                        auctionController.selectedCategoryIdContoller.value = auctionController.idList?[index];
                                                                        auctionController.isShowAll.value = false;
                                                                        // auctionController.getAuctionData(
                                                                        //   fromTap: true,
                                                                        //   auctionController.selectedText.value,
                                                                        //   auctionController.selectedCategoryId.value,
                                                                        //   auctionController.isSearchingController.text,
                                                                        // );
                                                                        auctionController.getAuctionCatalogueDataById(id: catalogueAuctionListId.value, categoryId: auctionController.selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text, fromTap: true);
                                                                        auctionController.getAuctionAllCountsCall(auctionController.isSearchingController.text);
                                                                        printMyLog("selectedCategoryId=====${auctionController.selectedCategoryId.value}");
                                                                      },
                                                                      child: Padding(
                                                                        padding: EdgeInsets.only(right: (index == auctionController.auctionList1.length - 1) ? 16.0.w : 40.0.w),
                                                                        child: Column(
                                                                          crossAxisAlignment: CrossAxisAlignment.start, // Ensures left alignment
                                                                          mainAxisSize: MainAxisSize.min, // Adjusts column size to its content
                                                                          children: [
                                                                            verSpace(10.h),
                                                                            getCustomText(
                                                                              auctionController.auctionList1[index],
                                                                              18.sp,
                                                                              auctionController.selectedValue.value == index ? black131313 : taupeGray,
                                                                            ),
                                                                            Container(
                                                                              color: auctionController.selectedValue.value == index ? Colors.black : Colors.transparent,
                                                                              width: index == 0
                                                                                  ? 25.w
                                                                                  : index == 1
                                                                                      ? 180.w
                                                                                      : 130.w,
                                                                              height: 2.h,
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    )),
                                                          ),

                                                        ),
                                                      ),
                                                    )
                                                  : const SizedBox(),

                                              // @214 End Auction Cautlog

                                              // Added 214 List of Aucton catloge List

                                              Obx(() {
                                                if (auctionController.isLoading.value) {
                                                    return  SizedBox(
                                                      width: double.infinity.w,
                                                      height: 200.h,
                                                      child: Center(
                                                        child: SizedBox(
                                                          height: 20.h,
                                                          width: 20.w,
                                                          child: const CircularProgressIndicator(),
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                // return auctionController.isCatalogueAuctionList.value
                                                return auctionController.showCatalogueAuctionWidget.value
                                                    ?  (auctionController.selectedTab.value == 'calendar' ? mergedAuctions1.isEmpty : passedAuctions1.isEmpty)
                                                        ? SizedBox(
                                                          height: 200.h,
                                                          width: double.infinity.w,
                                                          child: Center(
                                                              child: Text(
                                                                'No data',
                                                                style: TextStyle(fontSize: 16.sp, color: Colors.black),
                                                              ),
                                                            ),
                                                        )
                                                        : ListView.builder(
                                                            shrinkWrap: true,
                                                            physics: const NeverScrollableScrollPhysics(), // Makes ListView take only the space it needs
                                                            itemCount: auctionController.selectedTab.value == 'calendar' ? mergedAuctions1.length : passedAuctions1.length,
                                                            itemBuilder: (context, index) {
                                                              auctionController.idList = [
                                                                '',
                                                                "${auctionController.categoryListModel.value.data?.categoryList?[3].id},${auctionController.categoryListModel.value.data?.categoryList?[2].id}",
                                                                "${auctionController.categoryListModel.value.data?.categoryList?[1].id}",
                                                                "${auctionController.categoryListModel.value.data?.categoryList?[0].id}",
                                                              ];

                                                              final ListElement auction;
                                                              auctionController.selectedTab.value == 'calendar' ? auction = mergedAuctions1[index] : auction = passedAuctions1[index];
                                                              var id = auction.id ?? 0;
                                                              var title = auction.title ?? '';
                                                              var auctionId = auction.auctionId ?? '';
                                                              var location = auction.location ?? '';
                                                              var thumbnailUrl = auction.imageUrl ?? '';
                                                              var description = auction.description ?? '';
                                                              var clickable = auction.clickable ?? true;
                                                              var startDate = DateTime.parse(auction.auctionStartDate.toString());
                                                              var endDate = DateTime.parse(auction.auctionEndDate.toString());
                                                              var imageUrl = getImagePath(thumbnailUrl);
                                                              var auctionStartDate = DateFormat('dd MMM yyyy').format(startDate);
                                                              var auctionEndDate = DateFormat('dd MMM yyyy').format(endDate);
                                                              String status;
                                                              if (auctionController.selectedTab.value == 'calendar') {
                                                                status = sources[index];
                                                              } else {
                                                                status = 'Past';
                                                              }

                                                              return Padding(
                                                                key: ValueKey(auction.id),
                                                                padding: EdgeInsets.only(bottom: 20.h),
                                                                child: Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: [
                                                                    Padding(
                                                                      padding: const EdgeInsets.only(right: 16.0),
                                                                      child: InkWell(
                                                                        onTap: clickable ? () async {
                                                                          auctionController.isCatalogueAuctionList.value = false;
                                                                          auctionController.toggleWidget();
                                                                          auctionController.isShowAll.value = false;
                                                                          catalogueAuctionListId.value = id;
                                                                          auctionController.selectedCalendar.value = status;
                                                                          await auctionController.getAuctionCatalogueDataById(id: id, categoryId: auctionController.selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text, fromTap: true);
                                                                          goToTopOfGridView();
                                                                        } : null,
                                                                        child: Opacity(
                                                                          opacity: clickable ? 1.0 : 0.5,
                                                                          child: Container(
                                                                            width: double.infinity.w,
                                                                            decoration: BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(2),
                                                                              color: backgroundColor,
                                                                            ),
                                                                            child: Padding(
                                                                              padding: EdgeInsets.symmetric(horizontal: 15.0.w, vertical: 10.h),
                                                                              // child: Column(
                                                                              //   crossAxisAlignment: CrossAxisAlignment.start,
                                                                              //   children: [
                                                                              //     Row(
                                                                              //       children: [
                                                                              //         Expanded(
                                                                              //           // flex: 19,
                                                                              //           child: getCustomText(
                                                                              //             '$auctionStartDate - $auctionEndDate',
                                                                              //             15.sp,
                                                                              //             black131313,
                                                                              //             weight: FontWeight.w400,
                                                                              //             overflow: TextOverflow.ellipsis,
                                                                              //             maxLines: 3,
                                                                              //           ),
                                                                              //         ),
                                                                              //       ],
                                                                              //     ),
                                                                              //     verSpace(10.h),
                                                                              //     Row(
                                                                              //       crossAxisAlignment: CrossAxisAlignment.start,
                                                                              //       children: [
                                                                              //         SizedBox(
                                                                              //           width: 200.h,
                                                                              //           height: 180.h,
                                                                              //           child: Expanded(
                                                                              //             flex: 6,
                                                                              //             child: Image.network(
                                                                              //               imageUrl,
                                                                              //               fit: BoxFit.cover,
                                                                              //               loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                                                              //                 if (loadingProgress == null) {
                                                                              //                   // When the image is loaded, return the actual image
                                                                              //                   return child;
                                                                              //                 } else {
                                                                              //                   // Display a circular progress indicator while the image is loading
                                                                              //                   return Center(
                                                                              //                     child: CircularProgressIndicator(
                                                                              //                       value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / (loadingProgress.expectedTotalBytes ?? 1) : null,
                                                                              //                     ),
                                                                              //                   );
                                                                              //                 }
                                                                              //               },
                                                                              //               errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                                                                              //                 // Show a fallback widget in case of an error (broken image)
                                                                              //                 return SizedBox(
                                                                              //                   height: 297.h,
                                                                              //                   width: 297.w,
                                                                              //                   child: Column(
                                                                              //                     mainAxisAlignment: MainAxisAlignment.center,
                                                                              //                     children: [
                                                                              //                       Row(
                                                                              //                         mainAxisAlignment: MainAxisAlignment.center,
                                                                              //                         children: [
                                                                              //                           Image.asset(
                                                                              //                             AppImages.brokenImage,
                                                                              //                             height: 40.h,
                                                                              //                             width: 40.w,
                                                                              //                           ),
                                                                              //                           horSpace(6.w),
                                                                              //                           const Text(
                                                                              //                             'Watch',
                                                                              //                             style: TextStyle(fontSize: 20),
                                                                              //                           ),
                                                                              //                         ],
                                                                              //                       ),
                                                                              //                     ],
                                                                              //                   ),
                                                                              //                 );
                                                                              //               },
                                                                              //             ),
                                                                              //           ),
                                                                              //         ),
                                                                              //         horSpace(10.h),
                                                                              //         Expanded(
                                                                              //           flex: 4,
                                                                              //           child: Column(
                                                                              //             children: [
                                                                              //               Column(
                                                                              //                 crossAxisAlignment: CrossAxisAlignment.start,
                                                                              //                 children: [
                                                                              //                   getCustomText(
                                                                              //                     '$auctionId | $status',
                                                                              //                     13.sp,
                                                                              //                     taupeGray,
                                                                              //                     weight: FontWeight.w400,
                                                                              //                     overflow: TextOverflow.ellipsis,
                                                                              //                     maxLines: 3,
                                                                              //                   ),
                                                                              //                   verSpace(8.h),
                                                                              //                   getCustomText(
                                                                              //                     title,
                                                                              //                     13.sp,
                                                                              //                     taupeGray,
                                                                              //                     weight: FontWeight.w400,
                                                                              //                     overflow: TextOverflow.ellipsis,
                                                                              //                     maxLines: 3,
                                                                              //                   ),
                                                                              //                   verSpace(8.h),
                                                                              //                   getCustomText(
                                                                              //                     description,
                                                                              //                     13.sp,
                                                                              //                     taupeGray,
                                                                              //                     weight: FontWeight.w400,
                                                                              //                     overflow: TextOverflow.ellipsis,
                                                                              //                     maxLines: 3,
                                                                              //                   ),
                                                                              //                 ],
                                                                              //               ),
                                                                              //               verSpace(15.h),
                                                                              //               // Spacer to push the button down
                                                                              //               // SizedBox(height: 20.h),
                                                                              //               // const Spacer(),
                                                                              //
                                                                              //               CustomAppButton(
                                                                              //                 // text: StringFile.clearAll,
                                                                              //                 text: "VIEW RESULTS",
                                                                              //                 color: Colors.white,
                                                                              //                 textColor: black131313,
                                                                              //                 border: Border.all(
                                                                              //                   color: const Color(0xFFF6F6F4),
                                                                              //                 ),
                                                                              //                 height: 30.h,
                                                                              //                 width: 150.h,
                                                                              //                 fontFamily: 'YourFontFamily',
                                                                              //                 checkVertical: true,
                                                                              //                 buttonTapped: () async {
                                                                              //                   isCatalogueAuctionList.value = false;
                                                                              //                   auctionController.isShowAll.value = false;
                                                                              //                   catalogueAuctionListId.value = id;
                                                                              //                   await auctionController.getAuctionCatalogueDataById(id: id, categoryId: auctionController.selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text, fromTap: true);
                                                                              //                 },
                                                                              //               ),
                                                                              //             ],
                                                                              //           ),
                                                                              //         )
                                                                              //       ],
                                                                              //     ),
                                                                              //   ],
                                                                              // ),
                                                                              child: Column(
                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                children: [
                                                                                  Row(
                                                                                    children: [
                                                                                      Expanded(
                                                                                        // flex: 19,
                                                                                        child: getCustomText(
                                                                                          '$auctionStartDate - $auctionEndDate',
                                                                                          15.sp,
                                                                                          black131313,
                                                                                          weight: FontWeight.w400,
                                                                                          overflow: TextOverflow.ellipsis,
                                                                                          maxLines: 3,
                                                                                        ),
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                  verSpace(15.h),
                                                                                  Center(
                                                                                    child: SizedBox(
                                                                                      height: 280.h,
                                                                                      width: 330.w,
                                                                                      // child: CachedNetworkImage(
                                                                                      //   imageUrl: imageUrl,
                                                                                      //   fit: BoxFit.cover,
                                                                                      //   // placeholder: (context, url) => CircularProgressIndicator(),
                                                                                      //   errorWidget: (context, url, error) => const Icon(Icons.error),
                                                                                      // ),
                                                                                      child: CachedNetworkImage(
                                                                                        ///pancode
                                                                                        memCacheHeight: 300, //
                                                                                        imageUrl: imageUrl,
                                                                                        width: 361.h,
                                                                                        height: 361.w,
                                                                                        fit: BoxFit.cover,
                                                                                        placeholder: (context, url) =>  SizedBox(
                                                                                          width: 40,
                                                                                          height: 40,
                                                                                          child: Transform.scale(
                                                                                            scale: 0.1,
                                                                                            child: const CircularProgressIndicator(
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                        errorWidget: (context, url, error) {
                                                                                          print("Image load error: $error for URL: $url");
                                                                                          return const Text("Failed to load image");
                                                                                        },
                                                                                        errorListener: (exception) {
                                                                                          print("CachedNetworkImage exception: $exception");
                                                                                        },
                                                                                      ),

                                                                                      // child: Image.network(
                                                                                      //   imageUrl,
                                                                                      //   // width: double.infinity,
                                                                                      //   fit: BoxFit.cover,
                                                                                      //   loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                                                                      //     if (loadingProgress == null) {
                                                                                      //       // When the image is loaded, return the actual image
                                                                                      //       return child;
                                                                                      //     } else {
                                                                                      //       // Display a circular progress indicator while the image is loading
                                                                                      //       return SizedBox(
                                                                                      //         width: 330.w,
                                                                                      //         height: 330.h,
                                                                                      //         child: Center(
                                                                                      //           child: CircularProgressIndicator(
                                                                                      //             value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / (loadingProgress.expectedTotalBytes ?? 1) : null,
                                                                                      //           ),
                                                                                      //         ),
                                                                                      //       );
                                                                                      //     }
                                                                                      //   },
                                                                                      //   errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                                                                                      //     return SizedBox(
                                                                                      //       height: 297.h,
                                                                                      //       width: 297.w,
                                                                                      //       child: Row(
                                                                                      //         mainAxisAlignment: MainAxisAlignment.center,
                                                                                      //         children: [
                                                                                      //           Image.asset(
                                                                                      //             AppImages.brokenImage,
                                                                                      //             height: 40.h,
                                                                                      //             width: 40.w,
                                                                                      //           ),
                                                                                      //           horSpace(6.w),
                                                                                      //           const Text(
                                                                                      //             'Watch',
                                                                                      //             style: TextStyle(fontSize: 20),
                                                                                      //           ),
                                                                                      //         ],
                                                                                      //       ),
                                                                                      //     );
                                                                                      //   },
                                                                                      // ),
                                                                                    ),
                                                                                  ),
                                                                                  verSpace(15.h),
                                                                                  Column(
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                      Column(
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        children: [
                                                                                          getCustomText(
                                                                                            '$auctionId | $status',
                                                                                            13.sp,
                                                                                            taupeGray,
                                                                                            weight: FontWeight.w400,
                                                                                            overflow: TextOverflow.ellipsis,
                                                                                            maxLines: 3,
                                                                                          ),
                                                                                          verSpace(8.h),
                                                                                          getCustomText(
                                                                                            title,
                                                                                            13.sp,
                                                                                            taupeGray,
                                                                                            weight: FontWeight.w400,
                                                                                            overflow: TextOverflow.ellipsis,
                                                                                            maxLines: 3,
                                                                                          ),
                                                                                          verSpace(8.h),
                                                                                          getCustomText(
                                                                                            description,
                                                                                            13.sp,
                                                                                            taupeGray,
                                                                                            weight: FontWeight.w400,
                                                                                            overflow: TextOverflow.ellipsis,
                                                                                            maxLines: 3,
                                                                                          ),
                                                                                          // verSpace(10.h),
                                                                                        ],
                                                                                      ),
                                                                                      verSpace(10.h),
                                                                                      Row(
                                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                        children: [
                                                                                          Expanded(
                                                                                            child: Row(
                                                                                              // crossAxisAlignment: CrossAxisAlignment.center,
                                                                                              // mainAxisSize: MainAxisSize.min,
                                                                                              children: [
                                                                                                SvgPicture.asset(
                                                                                                  'assets/icons/location-pin.svg',
                                                                                                  width: 20.h,
                                                                                                  height: 20.h,
                                                                                                  color: taupeGray,
                                                                                                ),
                                                                                                horSpace(10.h),
                                                                                                Expanded(
                                                                                                  child: getCustomText(
                                                                                                    location,
                                                                                                    13.sp,
                                                                                                    taupeGray,
                                                                                                    weight: FontWeight.w400,
                                                                                                    overflow: TextOverflow.ellipsis,
                                                                                                    maxLines: 3,
                                                                                                  ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                          ),
                                                                                          horSpace(5.w),
                                                                                          Expanded(
                                                                                            child: CustomAppButton(
                                                                                              text: status == 'Past' ? StringFile.viewResult : StringFile.viewCatalogue,
                                                                                              color: Colors.white,
                                                                                              textColor: black131313,
                                                                                              border: Border.all(
                                                                                                color: const Color(0xFFF6F6F4),
                                                                                              ),
                                                                                              // height: 30.h,
                                                                                              // width: status == 'Past' ?  200.w : 60.w,
                                                                                              // width: 400,
                                                                                              fontFamily: 'YourFontFamily',
                                                                                              checkVertical: true,
                                                                                              buttonTapped:  clickable ?  () async {
                                                                                                // auctionController.isCatalogueAuctionList.value = false;

                                                                                                auctionController.showCatalogueAuctionWidget.value = false;
                                                                                                auctionController.isShowAll.value = false;
                                                                                                catalogueAuctionListId.value = id;
                                                                                                await auctionController.getAuctionCatalogueDataById(id: id, categoryId: auctionController.selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text, fromTap: true,);
                                                                                                goToTopOfGridView();
                                                                                              } : () {},
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ), // horSpace(20.w),
                                                                                      verSpace(10.h),
                                                                                    ],
                                                                                  )
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              );
                                                            },
                                                          )

                                                    : const SizedBox();
                                              }),

                                              // @214 End of Code to be executed on tap of acution cautloge image

                                             Obx(
                                                () {
                                                  if (auctionController.isActive.value) {
                                                    return Center(
                                                      child: SizedBox(
                                                        width: double.infinity,
                                                        height: 300.h,
                                                        child: const Center(child: CircularProgressIndicator()),
                                                      ),
                                                    );
                                                  }
                                                  // if (!auctionController.isCatalogueAuctionList.value) {
                                                  if (!auctionController.showCatalogueAuctionWidget.value) {
                                                    return SingleChildScrollView(
                                                      // controller: ScrollController(),
                                                      controller: _gridScrollController,
                                                      child: Column(
                                                        children: [
                                                          verSpace(15.h),
                                                          Container(
                                                            color: colorBlack26,
                                                            width: double.infinity,
                                                            height: 1.h,
                                                          ),
                                                          verSpace(30.h),
                                                          Padding(
                                                            padding: EdgeInsets.only(left: 16.w, right: 16.w),
                                                            child: Obx(() {
                                                              if (auctionController.isActive.value) {
                                                                return Center(
                                                                  child: SizedBox(
                                                                    width: double.infinity,
                                                                    height: 300.h,
                                                                    child: const Center(child: CircularProgressIndicator()),
                                                                  ),
                                                                );
                                                              }
                                                              if (auctionController.auctionsCatalogueListById.isEmpty) {
                                                                return SizedBox(
                                                                  key: _gridKey,
                                                                  height: 500.h,
                                                                  child: Center(
                                                                    child: getCustomText(
                                                                      StringFile.noDataAvailable,
                                                                      18.sp,
                                                                      black131313,
                                                                    ),
                                                                  ),
                                                                );
                                                              }
                                                              return GridView.builder(
                                                                ///pancode
                                                                cacheExtent: 300, // Load only a few items ahead
                                                                addAutomaticKeepAlives: false,

                                                                key: _gridKey,
                                                                shrinkWrap: true,
                                                                physics: const NeverScrollableScrollPhysics(),
                                                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                                  crossAxisCount: 2,
                                                                  crossAxisSpacing: 10.w,
                                                                  mainAxisSpacing: 10.h,
                                                                  childAspectRatio: 0.45,
                                                                ),
                                                                itemCount: auctionController.auctionsCatalogueListById.length,
                                                                itemBuilder: (context, index) {
                                                                  return _buildAuctionItem(index, auctionController);
                                                                },
                                                              );
                                                            }),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  }
                                                  return const SizedBox();
                                                },
                                              ),
                                              verSpace(40.h),
                                              Padding(
                                                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                                child: Obx(
                                                  () {
                                                    final auctionData = auctionController.auctionsCatalogueListById;
                                                    final totalItems = auctionController.totalValue.value;
                                                    final currentAuctionCount = auctionData.length;
                                                    final hasMoreItems = currentAuctionCount < totalItems;
                                                    printMyLog("totalItems: $totalItems");
                                                    printMyLog("currentAuctionCount: $currentAuctionCount");
                                                    printMyLog("hasMoreItems: $hasMoreItems");
                                                    printMyLog("isShowAll: ${auctionController.isShowAll.value}");
                                                    return auctionController.auctionsCatalogueListById.isEmpty
                                                        ? const SizedBox()
                                                        : StreamBuilder(
                                                            stream: auctionController.isShowAll.stream,
                                                            builder: (context, snapshot) {

                                                               print("SiyaRam....hasMoreItems: $hasMoreItems");
                                                              print("SiyaRam....isShowAll: ${auctionController.isShowAll.value}");
                                                              print("SiyaRam....showCatalogueAuctionWidget: ${auctionController.showCatalogueAuctionWidget.value}");
                                                              return Column(
                                                                children: [
                                                                  // if (!auctionController.isShowAll.value && hasMoreItems && !auctionController.isCatalogueAuctionList.value)
                                                                  if (!auctionController.isShowAll.value && hasMoreItems && !auctionController.showCatalogueAuctionWidget.value)
                                                                    CustomAppButton(
                                                                      text: StringFile.showAll,
                                                                      color: backgroundColor,
                                                                      textColor: black131313,
                                                                      border: Border.all(color: black131313),
                                                                      buttonTapped: () async {
                                                                        auctionController.isShowAll.value = true;
                                                                        // await auctionController.getAuctionData(
                                                                        //   fromTap: true,
                                                                        //   auctionController.selectedText.value,
                                                                        //   auctionController.selectedCategoryId.value,
                                                                        //   auctionController.isSearchingController.text,
                                                                        // );
                                                                        await auctionController.getAuctionCatalogueDataById(
                                                                          id: catalogueAuctionListId.value,
                                                                          categoryId: auctionController.selectedCategoryId.value,
                                                                          searchBrand: auctionController.isSearchingController.text,
                                                                          // fromTap: true,
                                                                           showAll: true,
                                                                        );
                                                                      },
                                                                    ),
                                                                  verSpace(10.h),
                                                                  // if (!auctionController.isShowAll.value && hasMoreItems && !auctionController.isCatalogueAuctionList.value)
                                                                  if (!auctionController.isShowAll.value && hasMoreItems && !auctionController.showCatalogueAuctionWidget.value)
                                                                    CustomAppButton(
                                                                      text: StringFile.loadMore,
                                                                      color: black131313,
                                                                      textColor: backgroundColor,
                                                                      buttonTapped: () async {
                                                                        auctionController.currentPage.value += 1;
                                                                        // auctionController.getAuctionData(
                                                                        //   fromTap: true,
                                                                        //   auctionController.selectedText.value,
                                                                        //   auctionController.selectedCategoryId.value,
                                                                        //   auctionController.isSearchingController.text,
                                                                        // );
                                                                        await auctionController.getAuctionCatalogueDataById(
                                                                          id: catalogueAuctionListId.value,
                                                                          categoryId: auctionController.selectedCategoryId.value,
                                                                          searchBrand: auctionController.isSearchingController.text,
                                                                          // fromTap: true,
                                                                          loadMore: true
                                                                        );

                                                                        // auctionController.isActive.value = true;
                                                                      },
                                                                    ),
                                                                ],
                                                              );
                                                            },
                                                          );
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                },
                              ),
                              verSpace(50.h),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: isFullScreen ? 390.h : 200.h,
                          width: double.infinity,
                          child: YouTubeVideoScreen(
                            videoId: 'LISyrMiSG60',
                            onFullScreen: (p0) {
                              setState(() {
                                
                                isFullScreen = p0;
                              });
                            },
                            onController: (p0) {

                              _controller = p0;
                            },
                          ),
                        ),


                        Visibility(
                          visible: !isFullScreen,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              verSpace(50.h),
                              Container(
                                color: backgroundColor,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      getIvyPrestoCustomText(
                                        StringFile.exploreThe,
                                        28.sp,
                                        black131313,
                                      ),
                                      verSpace(20.h),
                                      getCustomText(
                                        StringFile.throughOur,
                                        14.sp,
                                        black131313,
                                      ),
                                      verSpace(17.h),
                                      getCustomText(
                                        StringFile.allAuction,
                                        14.sp,
                                        black131313,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                             
                             verSpace(60.h),
                              Container(
                                width: double.infinity,
                                color: backgroundColor,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      height: 245.h,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: AssetImage(AppImages.auctionPageImage),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          verSpace(60.h),
                                          getCustomText(
                                            StringFile.aSaBUYER,
                                            14.sp,
                                            taupeGray,
                                          ),
                                          verSpace(20.h),
                                          getIvyPrestoCustomText(StringFile.participate, 25.sp, black131313),
                                          verSpace(20.h),
                                          getCustomText(
                                            StringFile.fromTheComforts,
                                            15.sp,
                                            black131313,
                                          ),
                                          verSpace(20.h),
                                        ],
                                      ),
                                    ),
                                    Divider(color: taupeGray),
                                    verSpace(20.h),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: List.generate(
                                          homePageController.asABuyerList.length,
                                          (index) {
                                            return Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    getIvyPrestoCustomText("${homePageController.asABuyerList[index]["num"]}", 45.sp, black131313),
                                                    horSpace(10.w),
                                                    Expanded(
                                                      child: getCustomText("${homePageController.asABuyerList[index]["text"]}", 20.sp, black131313, weight: FontWeight.w500),
                                                    ),
                                                  ],
                                                ),
                                                verSpace(20.h),
                                                Text.rich(
                                                  TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text: "${homePageController.asABuyerList[index]["text1"]} ",
                                                        style: TextStyle(
                                                          fontFamily: 'YourFontFamily',
                                                          fontSize: 13.sp,
                                                          color: black131313,
                                                        ),
                                                      ),
                                                      index == 0
                                                          ? LinkTextSpan(
                                                              url: StringFile.registrationPdf,
                                                              text: "${homePageController.asABuyerList[index]["text3"]}",
                                                              style: TextStyle(
                                                                fontSize: 13.sp,
                                                                color: darkGray,
                                                                fontWeight: FontWeight.w400,
                                                                decoration: TextDecoration.underline,
                                                                decorationColor: Colors.black,
                                                                decorationThickness: 1.5,
                                                              ),
                                                            )
                                                          : TextSpan(
                                                              text: "${homePageController.asABuyerList[index]["text3"]}",
                                                              style: TextStyle(
                                                                fontFamily: 'YourFontFamily',
                                                                fontSize: 13.sp,
                                                                color: black131313,
                                                                decoration: TextDecoration.underline,
                                                                decorationThickness: 1.2,
                                                                decorationColor: black131313,
                                                              ),
                                                              recognizer: TapGestureRecognizer()
                                                                ..onTap = () {
                                                                  Get.to(const AuctionMobileScreen(), arguments: {'scrollTo': 'liveAuction'});
                                                                },
                                                            ),
                                                    ],
                                                  ),
                                                  textAlign: TextAlign.left,
                                                ),
                                                verSpace(25.h),
                                                InkWell(
                                                  onTap: () {
                                                    if (index == 0) {
                                                      Get.toNamed(Pages.routeBuyPage);
                                                    } else if (index == 1) {
                                                      Get.toNamed(Pages.routeMuseumMobilePage);
                                                    } else if (index == 2) {
                                                      Get.toNamed(Pages.routeFaqPage, arguments: 3);
                                                    }
                                                  },
                                                  child: getCustomText("${homePageController.asABuyerList[index]["text2"]}", 13.sp, black131313, decorationThickness: 1.2, decorationColor: black131313, textDecoration: TextDecoration.underline),
                                                ),
                                                verSpace(40.h),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    Divider(color: taupeGray),
                                    verSpace(30.h),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                      child: getCustomText(
                                        StringFile.weOffer,
                                        15.sp,
                                        black131313,
                                      ),
                                    ),
                                    verSpace(40.h),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                      child: CustomAppButton(
                                        text: StringFile.findOutMore1,
                                        color: black131313,
                                        textColor: backgroundColor,
                                        buttonTapped: () {},
                                      ),
                                    ),
                                    verSpace(40.h),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                      child: Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text: StringFile.inTheEvent,
                                              style: TextStyle(
                                                fontFamily: 'YourFontFamily',
                                                fontSize: 15.sp,
                                                color: black131313,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            TextSpan(
                                              text: StringFile.inTheEvent1,
                                              style: TextStyle(
                                                fontFamily: 'YourFontFamily',
                                                fontSize: 15.sp,
                                                color: black131313,
                                                fontWeight: FontWeight.w400,
                                                decoration: TextDecoration.underline,
                                                decorationColor: black131313,
                                                decorationThickness: 1.5,
                                              ),
                                              recognizer: TapGestureRecognizer()
                                                ..onTap = () async {
                                                  final Uri emailUri = Uri(
                                                    scheme: 'mailto',
                                                    path: StringFile.inTheEvent1,
                                                  );
                                                  if (await canLaunchUrl(emailUri)) {
                                                    await launchUrl(emailUri);
                                                  } else {
                                                    getX.Get.snackbar(
                                                      "Error",
                                                      'Could not open email app',
                                                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                                                      colorText: black131313,
                                                    );
                                                  }
                                                },
                                            ),
                                            TextSpan(
                                              text: StringFile.inTheEvent2,
                                              style: TextStyle(
                                                fontFamily: 'YourFontFamily',
                                                fontSize: 15.sp,
                                                color: black131313,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                        textAlign: TextAlign.left,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              verSpace(60.h),
                              Container(
                                height: 424.h,
                                width: double.infinity,
                                color: black131313,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      verSpace(70.h),
                                      getIvyPrestoCustomText(StringFile.didYouKnow, 30.sp, backgroundColor),
                                      verSpace(40.h),
                                      getCustomText(
                                        StringFile.ifYouBought,
                                        15.sp,
                                        backgroundColor,
                                        weight: FontWeight.w400,
                                      ),
                                      verSpace(40.h),
                                      getCustomText(
                                        StringFile.throughThis,
                                        15.sp,
                                        backgroundColor,
                                        weight: FontWeight.w500,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                width: double.infinity,
                                color: backgroundColor,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      verSpace(60.h),
                                      getCustomText(
                                        StringFile.ourServiceSupport,
                                        15.sp,
                                        taupeGray,
                                      ),
                                      verSpace(20.h),
                                      getIvyPrestoCustomText(StringFile.smoothAndSeamless, 28.sp, black131313, weight: FontWeight.w500),
                                      verSpace(20.h),
                                      getCustomText(
                                        StringFile.asCollectors,
                                        15.sp,
                                        black131313,
                                      ),
                                      verSpace(30.h),
                                      Column(
                                        children: List.generate(
                                            homePageController.ourServiceSupportList.length,
                                            (index) => Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Container(
                                                      height: 350.h,
                                                      width: double.infinity.w,
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(2),
                                                        color: black131313,
                                                      ),
                                                      child: Center(
                                                        child: Image.asset(
                                                          "${homePageController.ourServiceSupportList[index]["image"]}",
                                                          height: 240.h,
                                                          width: 240.w,
                                                        ),
                                                      ),
                                                    ),
                                                    verSpace(30.h),
                                                    getCustomText(homePageController.ourServiceSupportList[index]["text"], 20.sp, black131313, weight: FontWeight.w600),
                                                    verSpace(5.h),
                                                    getCustomText(
                                                      homePageController.ourServiceSupportList[index]["text1"],
                                                      14.sp,
                                                      black131313,
                                                    ),
                                                    verSpace(10.h),
                                                    getCustomText(
                                                      homePageController.ourServiceSupportList[index]["text2"],
                                                      14.sp,
                                                      black131313,
                                                    ),
                                                    verSpace(20.h),
                                                    verSpace(40.h),
                                                  ],
                                                )),
                                      ),
                                      Center(
                                        child: getCustomText(StringFile.findOut, 15.sp, black131313, weight: FontWeight.w500, decorationThickness: 1.2, decorationColor: black131313, textDecoration: TextDecoration.underline),
                                      ),
                                      verSpace(110.h),
                                      getCustomText(
                                        StringFile.fAQs,
                                        30.sp,
                                        black131313,
                                      ),
                                      verSpace(50.h),
                                      Column(
                                        children: List.generate(
                                          auctionController.fAQsAuctionBiddingList.length,
                                          (index) => AuctionOpenClass(index: index),
                                        ),
                                      ),
                                      verSpace(30.h),
                                      CustomAppButton(
                                        text: StringFile.goToFaqs,
                                        color: black131313,
                                        textColor: backgroundColor,
                                        buttonTapped: () {
                                          Get.toNamed(Pages.routeFaqPage);
                                        },
                                      ),
                                      verSpace(100.h),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 560.h,
                                child: Stack(
                                  children: [
                                    PageView.builder(
                                      controller: auctionController.clientPageController,
                                      itemCount: auctionController.clientTestimonials.length,
                                      onPageChanged: (index) {
                                        setState(() {
                                          auctionController.clientCurrentPage = index;
                                        });
                                      },
                                      itemBuilder: (context, index) {
                                        return Column(
                                          children: [
                                            Container(
                                              height: 560.h,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                image: DecorationImage(
                                                  image: AssetImage(auctionController.clientTestimonials[index]['image']),
                                                  fit: BoxFit.fill,
                                                ),
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                            
                                                    getCustomText(
                                                      auctionController.clientTestimonials[index]['text'],
                                                      16.sp,
                                                      backgroundColor,
                                                      weight: FontWeight.w400,
                                                      font: 'NeueHaasDisplay',
                                                      styles: FontStyle.italic,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(top: 30.0.h, left: 16.w, right: 16.w),
                                      child: getIvyPrestoCustomText(
                                        StringFile.clientTestimonials,
                                        30.sp,
                                        backgroundColor,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(
                                        top: 480.h,
                                      ),
                                      child: Container(
                                        height: 150.h,
                                        color: Colors.black38,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            IconButton(
                                              icon: Icon(Icons.arrow_back, color: backgroundColor),
                                              onPressed: () {
                                                if (auctionController.clientCurrentPage > 0) {
                                                  auctionController.clientPageController.previousPage(
                                                    duration: const Duration(milliseconds: 300),
                                                    curve: Curves.easeInOut,
                                                  );
                                                }
                                              },
                                            ),
                                            Text.rich(
                                              TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: "0${auctionController.clientCurrentPage + 1} /",
                                                    style: TextStyle(
                                                      fontFamily: 'YourFontFamily',
                                                      fontSize: 18.sp,
                                                      color: backgroundColor,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: " 0${auctionController.clientTestimonials.length}",
                                                    style: TextStyle(
                                                      fontFamily: 'YourFontFamily',
                                                      fontSize: 18.sp,
                                                      color: greyShade500,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              icon: Icon(Icons.arrow_forward_outlined, color: backgroundColor),
                                              onPressed: () {
                                                if (auctionController.clientCurrentPage < auctionController.clientTestimonials.length - 1) {
                                                  auctionController.clientPageController.nextPage(
                                                    duration: const Duration(milliseconds: 300),
                                                    curve: Curves.easeInOut,
                                                  );
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              verSpace(58.h),
                              Container(
                                height: 608.h,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage(AppImages.clientTestimonial),
                                    fit: BoxFit.fitHeight,
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      getIvyPrestoCustomText(StringFile.sourcing, 30.sp, backgroundColor),
                                      verSpace(30.h),
                                      getCustomText(
                                        StringFile.atFutureGrail,
                                        15.sp,
                                        backgroundColor,
                                        weight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const FooterBarMobile(),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // floatingActionButton: FloatingActionButton(
        //   backgroundColor: Colors.white,
        // onPressed: isAtTop ? scrollToBottomFloatingActionButton : scrollToTopFloatingActionButton,
        // child: Icon(isAtTop ? Icons.arrow_downward : Icons.arrow_upward),
        floatingActionButton:  AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
        child: Visibility(
          visible: !isFullScreen,
          child: FloatingActionButton(

            key: ValueKey<bool>(isAtTop),
            onPressed: isAtTop ? scrollToBottomFloatingActionButton : scrollToTopFloatingActionButton,
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30), // Gives it a rounded pill shape
            ),
            elevation: 8,
            splashColor: Colors.white,
            child: Icon(
              isAtTop ? Icons.arrow_downward : Icons.arrow_upward,
              color: Colors.white,
              size: 28, // Slightly larger icon
            ),
          ),
        ),
              ),
      ),
    );
  }
 
Widget _buildAuctionItem(int index, AuctionController auctionController) {
  var auction = auctionController.auctionsCatalogueListById[index];
  var lotNumber = auction.lotNumber ?? '';
  var name = (auction.assetEdition?.assetsData?.name ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
  var year = auction.assetEdition?.assetsData?.year;
  var refNo = auction.assetEdition?.assetsData?.refNo;
  var refName = auction.assetEdition?.assetsData?.refName;
  var minPrice = auction.minPrice;
  var maxPrice = auction.maxPrice;
  var assetId = auction.assetEdition?.assetsData?.id;
  var endTime = auction.endTime;
  var auctionId = auction.auctionId;
  var status = auction.status;
  
  var auctionEndDate;

    indexAuctionFavorite = index;
    idAuctionFavorite = auction.assetEdition?.assetsData?.id;
  if (endTime.toString() != "null" && endTime.toString().isNotEmpty) {
    auctionEndDate =  DateFormat('dd/MM/yyyy').format(DateTime.parse(endTime.toString()));
  } else {
    auctionEndDate = "null";
  }
  double calculateAverage(String? bidAmount, String? upperLimit) {
    double bid = double.tryParse(bidAmount ?? '0.0') ?? 0.0;
    return bid + ((bid * 6) / 100);
  }
  String bidAmount = auction.currentBidData?.bidAmount ?? '0';
  String upperLimit = "${auction.currentBidData?.upperLimit ?? '0'}";
  double average = calculateAverage(bidAmount, upperLimit);
  var thumbnailUrl = auction.assetEdition?.assetsData?.thumbnailUrl ?? '';
  var imageUrl = getImagePath(thumbnailUrl);
  String getReserveStatus() {
      String? reservePrice = auction?.reservePrice;
      String? bidAmount =    auction?.currentBidData?.bidAmount;
      printMyLog('reservePrice (before parse): $reservePrice');
      printMyLog('bidAmount (before parse): $bidAmount');
      if (reservePrice == null) {
        return '';
      }
      if (bidAmount == null) {   
        return 'Reserve Not Met';
      }
      if (auction?.currentBidData == null) {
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

  return InkWell(
    onTap: () async {
      // Store current scroll position before navigating
      final scrollPosition = _scrollController.position.pixels;
      auctionController.auctionsCatalogueListByIdBackup = auctionController.auctionsCatalogueListById;
      var result = await Get.to(
        () => ProductPageMobileRegister(
          key: UniqueKey(),
          id: auction.id,
          assetId: assetId,
          endTime: endTime.toString(),
          auctionId: auctionId,
          currentLotNumber: lotNumber,
          status: status,
          cardIndex: index
        ),
        // popGesture: false,
      );


      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.jumpTo(scrollPosition);
      });
      // Optionally, restore data if needed
      if (result != null && result['cardIndex'] != null) {
        final int cardIndex = result['cardIndex'];
        _scrollToCard(cardIndex);
      }
      // var result =  await Navigator.push(
      //   context, // Make sure you have access to BuildContext
      //   MaterialPageRoute(
      //     builder: (context) => ProductPageMobileRegister(
      //       id: auction.id,
      //       assetId: assetId,
      //       endTime: endTime.toString(),
      //       auctionId: auctionId,
      //       currentLotNumber: lotNumber,
      //       status: status,
      //     ),
      //   ),
      // );
      if (result != null) {
        currentUserId.value = result['userId'];
         if (auctionController.auctionsCatalogueListById.isEmpty) {
        await auctionController.getAuctionCatalogueDataById(
          id: catalogueAuctionListId.value,
          categoryId: auctionController.selectedCategoryId.value,
          searchBrand: auctionController.isSearchingController.text,
          // fetchSameCount: true,
          // fromTap: true,
        );
         }
         // Check if arguments are passed when returning from ProductPageMobileRegister
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (result['cardIndex'] != null && result != null) {
        final int cardIndex = result['cardIndex'];
        _scrollToCard(cardIndex);
      }
    });
          // auctionController.auctionsCatalogueListByIdBackup = auctionController.auctionsCatalogueListById;
      }
    },
    child: Container(
        decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: whiteColor,
      ),
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 19,
                child: getCustomText(
                  '${StringFile.lotNo} $lotNumber',
                  13.sp,
                  taupeGray,
                  weight: FontWeight.w300,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 3,
                ),
              ),
              const Spacer(),
              AuctionFavorite(
                index: index,
                assetId: '${auction.assetEdition?.assetsData?.id}',
              ),
            ],
          ),
          verSpace(10.h),
          Center(
        child: CachedNetworkImage(
          ///pancode
          memCacheHeight: 300, //
              imageUrl: imageUrl,
              width: double.infinity, 
              height:150.h,
              fit: BoxFit.cover,
              placeholder: (context, url) =>  SizedBox(
              width: 40, 
              height: 40, 
              child: Transform.scale(
                scale: 0.1, 
                child: const CircularProgressIndicator(
                ),
              ),
            ),
              errorWidget: (context, url, error) {
                print("Image load error: $error for URL: $url");
                return const Text("Failed to load image");
              },
              errorListener: (exception) {
                print("CachedNetworkImage exception: $exception");
              },
            ),
          ),
          verSpace(15.h),
          Expanded( // Wrap text content in Expanded to fit within grid cell
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                getCustomText(
                  name,
                  // 24.sp,
                  20.sp,
                  black131313,
                  weight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                getCustomText(
                  "(c). $year",
                  14.sp,
                  black131313,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                verSpace(2.h),
                getCustomText(
                  "$refNo $refName",
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  textAlign: TextAlign.start,
                  14.sp,
                  black131313,
                ),
                verSpace(2.h),
                auction.currentBidData != null ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    getCustomText(
                      (status == "expired" || status == "ended") ? "Realised : " : StringFile.currentBid ,
                       13.sp,
                      black131313,
                    ),
                    getCustomText(
                      (status == "expired" || status == "ended" ) 
                        ? ((getReserveStatus() == 'Reserve Not Met')
                            ? "Pass" 
                            : formatBidAmount('$average'))
                        : formatBidAmount(auctionController.auctionsCatalogueListById[index].currentBidData?.bidAmount ?? ''),
                      13.sp,
                      black131313,
                      weight: FontWeight.w600,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ) : (status == "expired" || status == "ended" ) && getReserveStatus() == 'Reserve Not Met' ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    getCustomText(
                      "Realised : ",
                       13.sp,
                      black131313,
                    ),
                    getCustomText(
                      "Pass",
                      13.sp,
                      black131313,
                      weight: FontWeight.w600,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ) : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  getCustomText(
                    StringFile.estimatePrice,
                     13.sp,
                    black131313,
                  ),
                  Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    getCustomText(
                      formatBidAmount(minPrice ?? '0'),
                      13.sp,
                      black131313,
                      weight: FontWeight.w600,
                    ),
                    getCustomText(
                      " - ",
                      13.sp,
                      black131313,
                      weight: FontWeight.w500,
                    ),
                    getCustomText(
                      formatBidAmount(maxPrice ?? '0'),
                      13.sp,
                      black131313,
                      weight: FontWeight.w600,
                    ),
                  ],
                ),
                  ],
                ),
                verSpace(2.h),
                getCustomText(
                  (status == "expired" || status == "ended") ? 'Closed: $auctionEndDate' : 'Ending: $auctionEndDate',
                  14.sp,
                  black131313,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
   void _scrollToCard(int index) {
    // Calculate the offset for the card
    final double cardHeight = 150.0; // Replace with the actual height of your card
    final double offset = index * cardHeight;

    // Scroll to the calculated offset
    _gridScrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  }
  
 
class AuctionOpenClass extends StatefulWidget {
  final index;

  const AuctionOpenClass({super.key, this.index});

  @override
  State<AuctionOpenClass> createState() => _AuctionOpenClassState();
}

class _AuctionOpenClassState extends State<AuctionOpenClass> {
  final AuctionController auctionController = Get.put(AuctionController());
  bool auctionOpen = false;

  @override
  void initState() {
    super.initState();
    auctionController.selectFaq = List.generate(
      auctionController.fAQsAuctionBiddingList.length,
      (index) => false.obs,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              bool isSelected = auctionController.selectFaq![widget.index].value;
              for (var i = 0; i < auctionController.fAQsAuctionBiddingList.length; i++) {
                auctionController.selectFaq![i].value = false;
              }
              auctionController.selectFaq![widget.index].value = !isSelected;
            });
          },
          child: Column(
            children: [
              Row(
                children: [
                  getCustomText("${auctionController.fAQsAuctionBiddingList[widget.index]["title"]}", 20.sp, darkGray, weight: FontWeight.w400),
                  const Spacer(),
                  Icon(
                    auctionController.selectFaq![widget.index].value ? Icons.remove : Icons.add,
                    color: darkGray,
                  ),
                ],
              ),
              commonContainer(),
              auctionController.selectFaq![widget.index].value
                  ? Padding(
                      padding: const EdgeInsets.only(top: 15.0),
                      child: getCustomText(
                        widget.index == 0
                            ? StringFile.beForeTheAuction
                            : widget.index == 1
                                ? StringFile.duringTheAuction1
                                : StringFile.afterTheAuction1,
                        14.sp,
                        black131313,
                        weight: FontWeight.w400,
                      ),
                    )
                  : const SizedBox(),
              verSpace(20.h),
            ],
          ),
        ),
      ],
    );
  }
}

class AuctionFavorite extends StatefulWidget {
  final String assetId;
  final int index;

  const AuctionFavorite({super.key, required this.assetId, required this.index });

  @override
  State<AuctionFavorite> createState() => _AuctionFavoriteState();
}

class _AuctionFavoriteState extends State<AuctionFavorite> {
  RxBool favoriteData = false.obs;
  RxBool isApiCallInProgress = false.obs; // Add this to track API call state
  final AuctionController auctionController = Get.put(AuctionController());
  @override
  void initState() {
    super.initState();
    _loadFavoriteState();
  }

  Future<void> _loadFavoriteState() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool isFavorite = preferences.getBool('favorite_${widget.assetId}') ?? false;
    favoriteData.value = isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      _loadFavoriteState2();
      return InkWell(
        onTap: () async {
          if (isApiCallInProgress.value) return; // Prevent multiple taps
          isApiCallInProgress.value = true; // Set API call in progress

          SharedPreferences preferences = await SharedPreferences.getInstance();
          String? token = preferences.getString("token");
          String userID = preferences.getString("UserID") ?? '';
          if (token == null || userID.isEmpty) {
            isApiCallInProgress.value = false; // Reset state
            Get.toNamed(Pages.routeLoginPage);
          } else {
            await favoriteApi(widget.assetId);
            isApiCallInProgress.value = false; // Reset state after API call
          }
        },
        // child: (auctionController.auctionsList[widget.index].assetEdition?.assetsData?.isFavorite == true)
        // child: (auctionController.auctionsCatalogueListById[widget.index]
        //             .assetEdition?.assetsData?.isFavorite ==
        //         true)
        child: favoriteData.value//(auctionController.auctionsCatalogueListById[widget.index].assetEdition?.assetsData?.isFavorite ?? false)
            ? const Icon(Icons.bookmark)
            : Icon(
          Icons.bookmark_border,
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
    showDialog(
        context: context,
        barrierDismissible: false, // Prevent dialog from being dismissed by tapping outside
        builder: (context) {
          return const Center(
              child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ));
        });
    SharedPreferences preferences = await SharedPreferences.getInstance();
    var response = await http.post(Uri.parse("$baseUri/favorite"), headers: {
      "Accept": "application/json",
      'Authorization': 'Bearer ${preferences.getString("token")}',
    }, body: {
      "assetId": assetId
    });

    printMyLog("isFavoriteStatusCode=====${response.statusCode}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      printMyLog("response=====${response.body}");
      printMyLog('value====>${data['data']['isFavorite']}');
      //214@
      bool newFavoriteStatus = data['data']['isFavorite'] == true;

      // Update observable list and refresh
      auctionController.auctionsCatalogueListById[widget.index].assetEdition?.assetsData?.isFavorite = newFavoriteStatus;
      auctionController.auctionsCatalogueListById.refresh();

      // Update local state and preferences
      favoriteData.value = newFavoriteStatus;
      preferences.setBool('favorite_${widget.assetId}', newFavoriteStatus);
      //End 214@
       debugPrint("favoriteApi Auction screen code marker 1");
      Navigator.of(context).pop();
      debugPrint("favoriteApi Auction screen code marker 2"); 
      favoriteData.value = data['data']['isFavorite'] == true;
      // auctionController.getAuctionData(
      //   auctionController.selectedText.value,
      //   auctionController.selectedCategoryId.value,
      //   auctionController.isSearchingController.text,
      // );
      //  if (auctionController.auctionsCatalogueListById.isEmpty) {
      //   auctionController.getAuctionCatalogueDataById(id: catalogueAuctionListId.value, categoryId: auctionController.selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text, fromTap: true);
      //   debugPrint("favoriteApi Auction screen code marker 3"); 
      //  }
      showCustomToast(
        title: 'Success',
        description: '${data["message"]}',
        type: ToastificationType.success,
        borderColor: greenColor,
        progressColor: greenColor,
        icon: Icons.check_circle,
      );
      // auctionController.getAuctionCatalogueDataById(id: catalogueAuctionListId.value, categoryId: auctionController.selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text,  fromTap: true);
      debugPrint('auctionController.currentPage.value: ${auctionController.currentPage.value}');
      //  auctionController.getAuctionCatalogueDataById(id: catalogueAuctionListId.value, categoryId: auctionController.selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text, showAll: auctionController.isShowAll.value, loadMore: auctionController.currentPage.value > 1, fromTap: true);
      debugPrint("favoriteApi Auction screen code marker 4"); 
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
