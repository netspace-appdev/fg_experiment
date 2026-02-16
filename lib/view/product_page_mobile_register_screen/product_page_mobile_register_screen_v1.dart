import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controller/login_controller/login_controller_v1.dart';
import '../../controller/product_controller/product_controller_v1.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/theme_data/string_file.dart';
import '../../utils/constants/constants.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/common_footer_side.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../routes/navigation_routes.dart';
import '../../controller/login_controller/login_controller.dart';
import '../../utils/app_images/app_images.dart';
import '../../api_service/api_call.dart';
import '../view_image_list_and_zoom_screen/view_image_list_and_zoom_screen.dart';
import '../../controller/home_controller/home_controller.dart';
import '../../controller/auction_controller/auction_mobile_controller.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import '../../controller/product_controller/product_controller.dart';
import 'package:shaerylproject/utils/widgets/common_app_bar.dart' as commonAppBar;

class ProductPageMobileRegisterScreenV1 extends StatelessWidget {
 /* final String? endTime;
  final String? refNo;
  final String? id;
  final String? assetId;
  final String? auctionId;
  final String? currentLotNumber;
  final String? status;
  final int? cardIndex;*/
  final String? endTime = Get.arguments?['endTime'];
  final String? refNo = Get.arguments?['refNo'];
  final String? id = Get.arguments?['id'];
  final String? assetId = Get.arguments?['assetId'];
  final String? auctionId = Get.arguments?['auctionId'];
  final String? currentLotNumber = Get.arguments?['currentLotNumber'];
  final String? status = Get.arguments?['status'];
  final int? cardIndex = 0;//int.parse(Get.arguments?['cardIndex']??0);

   ProductPageMobileRegisterScreenV1({
    super.key,

  });

  // ==================== BUILD METHOD ====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      body: _buildBody(context),
    );
  }

  // ==================== APP BAR ====================
  PreferredSizeWidget _buildAppBar() {
    return CommonAppBar1(
      scaffoldKey: GlobalKey<ScaffoldState>(),
      scrollController: ScrollController(),
    );
  }

  // ==================== DRAWER ====================
  Widget _buildDrawer() {
    return Drawer(
      width: double.infinity,
      backgroundColor: black131313,
      child: const DrawerOpen(),
    );
  }

  // Track which auction IDs have already had their registration checked
  static Set<String> _checkedAuctionIds = {};

  // ==================== MAIN BODY ====================
  Widget _buildBody(BuildContext context) {
    // Get the singleton controller instance
    final controller = Get.find<ProductControllerV1>();
    
    return GetBuilder<ProductControllerV1>(
      builder: (controller) {
        // Initialize data only once when controller is ready
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          // CRITICAL: Check and refresh authentication status first
          if (Get.isRegistered<ProductControllerV1>()) {
            final productController = Get.find<ProductControllerV1>();
            await productController.checkAuthenticationStatus();
            
            // Wait for registration status to load before showing UI (ONLY ONCE PER AUCTION)
            if (id != null && id!.isNotEmpty && !_checkedAuctionIds.contains(id)) {
              _checkedAuctionIds.add(id!);
              await productController.getAuctionRegistration(id);
            }
            //printMyLog('=== AUTHENTICATION STATUS REFRESHED ===');
           // printMyLog('Is authenticated: ${productController.isGloballyAuthenticated}');
          }
          
          if (auctionId != null && currentLotNumber != null && endTime != null) {
            // Registration status already loaded above
            // Create asset key for this asset
            final assetKey = '${auctionId}_$currentLotNumber';
            // final assetKey = '${id}_$currentLotNumber';
            // Check if this is a different asset and handle asset change
            if (controller.currentAssetKey != assetKey) {
              // This is a different asset, switch to it to load its data
              controller.switchToAsset(assetKey);
              controller.eventId = id;
              
              // Only initialize if this asset doesn't have cached data
              if (!controller.hasAssetData(assetKey)) {
                debugPrint('Initializing new asset $assetKey with data');
                if (!controller.isInitializing && !controller.isLoading) {
                  controller.initializeProductPage(
                    auctionId: auctionId!,
                    lotNumber: currentLotNumber!,
                    endTime: endTime!,
                  );
                }
              } else {
                debugPrint('Asset $assetKey loaded from cache');
              }
            } else if (!controller.isInitializing && controller.lotDetails == null && !controller.hasInitialized) {
              // Same asset but not initialized, initialize it
              controller.eventId = id; // Set the eventId for status polling
              controller.initializeProductPage(
                auctionId: auctionId!,
                lotNumber: currentLotNumber!,
                endTime: endTime!,
              );
            }
        }
        
        // Refresh authentication status when screen is resumed
        // This ensures button text updates correctly after login
        // await controller.refreshAuthenticationStatus();
        //    printMyLog('idididididididididid: $id');
                     // Initialize registration form to fetch registration status
         if (id != null && id!.isNotEmpty) {
           controller.eventId = id;
           controller.initializeRegistrationForm();
           
           // Also manually initialize status to ensure it's loaded
           printMyLog('=== MANUAL STATUS INITIALIZATION ===');
           await controller.initializeStatusFromSharedPreferences();
           
           // CRITICAL: Also call the method that fetches status from server
           printMyLog('=== FETCHING STATUS FROM SERVER ===');
          //  await controller.initializeUserRegistrationStatus(id!);
           printMyLog('=== END FETCHING STATUS FROM SERVER ===');
           
           printMyLog('=== END MANUAL STATUS INITIALIZATION ===');
         }
        
        // Add simple navigation listener to refresh auth when returning from login
        if (controller.hasInitialized) {
          // Refresh authentication status when screen is ready
          // This will be called when the user returns from login
          controller.refreshAuthenticationStatus();
        }
        // await controller.refreshAuthenticationStatus();
      });
      
      // Show loading state while initializing
      if (controller.isInitializing) {
        return const _LoadingView();
      }
      
      // Show error state if no data and not loading
      if (controller.lotDetails == null && !controller.isInitializing) {
        return _ErrorView(
          auctionId: auctionId!,
          currentLotNumber: currentLotNumber,
          endTime: endTime,
        );
      }
      
      // Show main content if data is available
      if (controller.lotDetails != null) {
        return RefreshIndicator(
          onRefresh: () async {
            // Refresh both product data and authentication status
            await controller.refreshProductData();
            await controller.refreshAuthenticationStatus();
          },
          child: _buildMainContent(context,controller),
        );
      }
      
      // Fallback loading state
      return const _LoadingView();
    },
  );
}

Widget _buildMainContent(BuildContext context, ProductControllerV1 controller) {
  return SingleChildScrollView(
    child: Column(
      children: [
        _buildBackButton(),
        // _buildLotNavigation(context, controller),
        _buildMainProductImage(controller),
        _buildImageGallery(controller),
        _buildProductDetails(controller),
        _buildAuctionInfo(controller),
        _buildBiddingSection(controller),
        _buildBidHistory(controller),
        // _buildProductDescription(controller),
        _buildProductDataOpenClass(context, controller),
        // _buildOtherHighlights(context, controller),
        _buildFooter(),
      ],
    ),
  );
}

// ==================== BACK BUTTON ====================
Widget _buildBackButton() {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
    child: Column(
      children: [
        verSpace(50.h),
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            onTap: () => Get.back(),
            child: Container(
              padding: EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
    color: Colors.grey[200]!,
    borderRadius: BorderRadius.circular(8.0),
  ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.arrow_back_ios, color: Colors.black, size: 16),
                  const SizedBox(width: 5),
                  const Text('Back', style: TextStyle(fontSize: 16, color: Colors.black)),
                ],
              ),
            ),
          ),
        ),
        verSpace(5.h),
      ],
    ),
  );
}

// ==================== LOT NAVIGATION ====================
Widget _buildLotNavigation(BuildContext context, ProductControllerV1 controller) {
  // Debug: Print lot navigation info
  print('Ram ... _buildLotNavigation called');
  print('Ram ... controller.lotNumbers: ${controller.lotNumbers}');
  print('Ram ... controller.lotNumbers.isEmpty: ${controller.lotNumbers.isEmpty}');
  print('Ram ... controller.currentLotNumber: ${controller.currentLotNumber}');
  print('Ram ... controller.hasPreviousLot: ${controller.hasPreviousLot}');
  print('Ram ... controller.hasNextLot: ${controller.hasNextLot}');
  
  // Only show navigation if lot numbers are available
  if (controller.lotNumbers.isEmpty) {
    print('Ram ... Lot navigation hidden - no lot numbers available');
    // Temporarily show navigation for debugging
    print('Ram ... Temporarily showing lot navigation for debugging');
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.orange[50]!, // Light orange background for debugging
          border: Border.all(color: Colors.orange[200]!, width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNavigationButton(
              icon: Icons.arrow_back_ios,
              onTap: null, // Disabled for debugging
              isEnabled: false,
            ),
            _buildLotNumberDisplay(controller),
            _buildNavigationButton(
              icon: Icons.arrow_forward_ios,
              onTap: null, // Disabled for debugging
              isEnabled: false,
            ),
          ],
        ),
      ),
    );
  }
  
  print('Ram ... Lot navigation showing - lot numbers available');
  print('Ram ... controller.hasPreviousLot: ${controller.hasPreviousLot}');
  print('Ram ... controller.hasNextLot: ${controller.hasNextLot}');
  print('Ram.... controller.id.value: ${controller.id.value}');
  print('Ram.... controller.assetId: ${controller.assetId}');
  print('Ram.... controller.endTime.value: ${controller.endTime.value}');
  print('Ram.... controller.auctionId: ${controller.auctionId}');
  print('Ram.... controller.previousLotNumber: ${controller.currentLotNumber}');
  print('Ram.... controller.statusValue: ${controller.statusValue2Rx.value}');
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
    child: Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.blue[50]!, // Light blue background for visibility
        border: Border.all(color: Colors.blue[200]!, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
              _buildNavigationButton(
              icon: Icons.arrow_back_ios,
              onTap: controller.hasPreviousLot ? () {
                try {
                  print('=== BACK BUTTON DEBUG ===');
                  print('Back button tapped');
                  print('hasPreviousLot: ${controller.hasPreviousLot}');
                  print('currentLotNumber: ${controller.currentLotNumber}');
                  print('previousLotNumber: ${controller.previousLotNumber}');
                  print('lotNumbers: ${controller.lotNumbers}');
                  
                  // Capture the state at the time of tap
                  final canNavigate = controller.hasPreviousLot;
                  final previousLot = controller.previousLotNumber;
                  
                  if (canNavigate && previousLot.isNotEmpty) {
                    print('Proceeding with navigation to: $previousLot');
                    controller.navigateToPreviousLot();
                  } else {
                    print('Cannot navigate - state changed');
                  }
                } catch (e) {
                  print('Back navigation error: $e');
                  // Show error message instead of crashing
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Back navigation failed: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } : null,
              isEnabled: controller.hasPreviousLot,
            ),
          _buildLotNumberDisplay(controller),
          _buildNavigationButton(
            icon: Icons.arrow_forward_ios,
            onTap: controller.hasNextLot ? () {
              try {
                print('=== FORWARD BUTTON DEBUG ===');
                print('Forward button tapped');
                print('hasNextLot: ${controller.hasNextLot}');
                print('currentLotNumber: ${controller.currentLotNumber}');
                print('nextLotNumber: ${controller.nextLotNumber}');
                print('lotNumbers: ${controller.lotNumbers}');
                
                // Capture the state at the time of tap
                final canNavigate = controller.hasNextLot;
                final nextLot = controller.nextLotNumber;
                
                if (canNavigate && nextLot.isNotEmpty) {
                  print('Proceeding with navigation to: $nextLot');
                  controller.navigateToNextLot();
                } else {
                  print('Cannot navigate - state changed');
                }
              } catch (e) {
                print('Forward navigation error: $e');
                // Show error message instead of crashing
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Forward navigation failed: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            } : null,
            isEnabled: controller.hasNextLot,
          ),
        ],
      ),
    ),
  );
}

Widget _buildNavigationButton({
  required IconData icon,
  required VoidCallback? onTap,
  required bool isEnabled,
}) {
  return InkWell(
    onTap: isEnabled ? onTap : null,
    child: Container(
      height: 50.h,
      width: 50.w,
      decoration: BoxDecoration(
        color: isEnabled ? Colors.white : Colors.grey[300]!,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: 16,
        color: isEnabled ? black131313 : Colors.grey[600]!,
      ),
    ),
  );
}

Widget _buildLotNumberDisplay(ProductControllerV1 controller) {
  return getCustomText(
    "${StringFile.lotNo} ${controller.currentLotNumber}",
    14.sp,
    black131313,
    weight: FontWeight.w500,
  );
}

// ==================== MAIN PRODUCT IMAGE ====================
Widget _buildMainProductImage(ProductControllerV1 controller) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
    child: Stack(
      children: [
        _buildProductImage(controller),
        _buildZoomButton(controller),
      ],
    ),
  );
}

Widget _buildProductImage(ProductControllerV1 controller) {
  final imageUrl = controller.selectedImageUrl.isNotEmpty
      ? controller.selectedImageUrl
      : controller.mainProductImage;

  if (imageUrl.isEmpty) {
    return _buildImagePlaceholder();
  }

  return Container(
    height: 300.h,
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
                     color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 10,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: CachedNetworkImage(
        key: ValueKey(imageUrl),
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => _buildImagePlaceholder(),
        errorWidget: (context, url, error) => _buildImageError(),
      ),
    ),
  );
}

Widget _buildImagePlaceholder() {
  return Container(
    height: 300.h,
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.grey[200]!,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image, size: 48, color: Colors.grey),
                   const SizedBox(height: 8),
           const Text(
             'Loading image...',
             style: TextStyle(color: Colors.grey),
           ),
        ],
      ),
    ),
  );
}

Widget _buildImageError() {
  return Container(
    height: 300.h,
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.red[50]!,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.red[200]!),
    ),
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
                     const Icon(Icons.error_outline, size: 48, color: Colors.red),
          SizedBox(height: 8),
          Text(
            'Failed to load image',
            style: TextStyle(color: Colors.red[600]!),
          ),
        ],
      ),
    ),
  );
}

Widget _buildZoomButton(ProductControllerV1 controller) {
  final imageUrl = controller.selectedImageUrl.isNotEmpty
      ? controller.selectedImageUrl
      : controller.mainProductImage;

  if (imageUrl.isEmpty) {
    return _buildImagePlaceholder();
  }
  return Positioned(
    left: 8.w,
    bottom: 8.h,
    child: InkWell(
      onTap: () {
        List<String> imageList = controller.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.assetMediaFileData?.map((media) => "${media.filePath}").toList() ?? [];
        List<String> imageUrls = imageList.map((filePath) {
          return filePath.startsWith('http') ? filePath : "$imageUri/$filePath";
        }).toList();
        String image = "$imageUri/${controller.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.thumbnailUrl}";
        var thumbnailUrl = getImagePath(image);
        Get.to(() => ViewImageListAndZoomScreen(
              image: thumbnailUrl ?? "",
              imageList: imageUrls,
            ));
      },
      // child: Container(
      //   height: 32.h,
      //   width: 32.w,
      //   decoration: BoxDecoration(
      //     color: black131313,
      //     borderRadius: BorderRadius.circular(16),
      //   ),
      //   child: Icon(
      //     Icons.zoom_in,
      //     color: Colors.white,
      //     size: 18,
      //   ),
      // ),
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
  );
}

// ==================== IMAGE GALLERY ====================
Widget _buildImageGallery(ProductControllerV1 controller) {
  final images = controller.productImages;
  if (images.isEmpty) return SizedBox.shrink();

  return Padding(
    padding: EdgeInsets.symmetric(vertical: 15.h),
    child: Column(
      children: [
        _buildImageGalleryTitle(),
        _buildImageGalleryContent(images, controller),
      ],
    ),
  );
}

Widget _buildImageGalleryTitle() {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        'Product Images',
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: black131313,
        ),
      ),
    ),
  );
}

Widget _buildImageGalleryContent(List<String> images, ProductControllerV1 controller) {
  return Container(
    height: 100.h,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      itemCount: images.length,
      itemBuilder: (context, index) {
        return _buildGalleryImage(images[index], index, controller);
      },
    ),
  );
}

Widget _buildGalleryImage(String imageUrl, int index, ProductControllerV1 controller) {
  final isSelected = controller.selectedImageIndex == index;
  
  return GestureDetector(
    onTap: () => controller.selectImage(imageUrl, index),
    child: Container(
      height: 100.h,
      width: 100.w,
      margin: EdgeInsets.only(right: 10.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? black131313 : Colors.transparent,
          width: isSelected ? 2 : 0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          key: ValueKey('gallery_$index\_$imageUrl'),
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
                    color: Colors.grey[200]!,
        child: Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
                      color: Colors.red[50]!,
        child: Icon(Icons.error, color: Colors.red[400]!),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== PRODUCT DETAILS ====================
  Widget _buildProductDetails(ProductControllerV1 controller) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verSpace(30.h),
          _buildProductName(controller),
          verSpace(15.h),
          _buildProductInfo(controller),
          verSpace(20.h),
          _buildTaxesInfo(controller),
          verSpace(20.h),
          _buildPriceInfo(controller),
        ],
      ),
    );
  }

  Widget _buildProductName(ProductControllerV1 controller) {
    return Text(
      controller.productName,
      style: TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.w600,
        color: black131313,
        height: 1.3,
      ),
    );
  }

  Widget _buildProductInfo(ProductControllerV1 controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (controller.productRefNo.isNotEmpty)
          _buildInfoRow('Reference', controller.productRefNo),
        if (controller.lotNumber.isNotEmpty)
          _buildInfoRow('Lot Number', controller.lotNumber),
        if (controller.productYear.isNotEmpty)
          _buildInfoRow('Year', controller.productYear),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 14.sp,
              color: taupeGray,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                color: black131313,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaxesInfo(ProductControllerV1 controller) {
    return _buildExpandableInfo(
      title: 'Taxes',
      content: 'Tax information will be displayed here',
      isVisible: controller.isTaxesInfoVisible,
      onToggle: controller.toggleTaxesInfo,
    );
  }

  Widget _buildPriceInfo(ProductControllerV1 controller) {
    return _buildExpandableInfo(
      title: 'Price Information',
      content: 'All prices are in USD',
      isVisible: controller.isPriceInfoVisible,
      onToggle: controller.togglePriceInfo,
    );
  }

  Widget _buildExpandableInfo({
    required String title,
    required String content,
    required bool isVisible,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onToggle,
          child: Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: black131313,
                  fontWeight: FontWeight.w500,
                ),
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
        if (isVisible)
          AnimatedContainer(
            duration: Duration(milliseconds: 300),
            margin: EdgeInsets.only(top: 10.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 12.sp,
                color: black131313,
                height: 1.4,
              ),
            ),
          ),
      ],
    );
  }

  // ==================== AUCTION INFO ====================
  Widget _buildAuctionInfo(ProductControllerV1 controller) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // verSpace(30.h),
          // _buildWebSocketStatus(controller),
          verSpace(20.h),
          _buildPriceRange(controller),
          verSpace(20.h),
          _buildCurrentBidInfo(controller),
          verSpace(20.h),
          _buildReserveStatus(controller),
          verSpace(20.h),
          _buildAuctionTimer(controller),
        ],
      ),
    );
  }

  Widget _buildPriceRange(ProductControllerV1 controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              StringFile.estimatePrice,
              style: TextStyle(
                fontSize: 15.sp,
                color: taupeGray,
                fontWeight: FontWeight.w500,
              ),
            ),
            horSpace(10.w),
            InkWell(
              onTap: controller.togglePriceInfo,
              child: Icon(
                Icons.info_outline,
                color: black131313,
                size: 20,
              ),
            ),
          ],
        ),
        verSpace(10.h),
        // Row(
        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //   children: [
        //     Text(
        //       controller.formatBidAmount(controller.lotDetails?.data?.auction?.minPrice),
        //       style: TextStyle(
        //         fontSize: 22.sp,
        //         color: black131313,
        //         fontWeight: FontWeight.w600,
        //       ),
        //     ),
        //     Container(
        //       height: 1.h,
        //       width: 120.w,
        //       color: black131313,
        //     ),
        //     Text(
        //       controller.formatBidAmount(controller.lotDetails?.data?.auction?.maxPrice),
        //       style: TextStyle(
        //         fontSize: 22.sp,
        //         color: black131313,
        //         fontWeight: FontWeight.w600,
        //       ),
        //     ),
        //   ],
        // ),
        Row(
          children: [
            Expanded(
              child: Text(
                controller.formatBidAmount(controller.lotDetails?.data?.auction?.minPrice),
                style: TextStyle(
                  fontSize: 22.sp,
                  color: black131313,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis, // Prevent text overflow
              ),
            ),
            SizedBox(width: 2.w), // small spacing before line
            Container(
                height: 1.h,
                width: 100.w,
                color: black131313,
              ),
            SizedBox(width: 2.w), // small spacing after line
            Expanded(
              child: Text(
                controller.formatBidAmount(controller.lotDetails?.data?.auction?.maxPrice),
                style: TextStyle(
                  fontSize: 22.sp,
                  color: black131313,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildCurrentBidInfo(ProductControllerV1 controller) {
    if (controller.isAuctionEnded) {
      return _buildAuctionEndedInfo(controller);
    }
    return Obx(() {
 // Get user ID from controller's reactive variable
    final userID = controller.userIdRx.value;
    
    // Get current bid data from WebSocket using the controller's getter
    final wsAuctionData = controller.wsAuctionData; // This calls the getter
    final currentBidData = wsAuctionData?['currentBidData'];
    final currentBidDataUserIdFromSocket = currentBidData?['userId']?.toString() ?? "0";

    // auctionDetails?['currentBidData']?['upperLimit']?.toString()

    final currentMaxBid = currentBidData?['upperLimit']?.toString() ?? "0";
        return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Real-time data indicator
        if (controller.hasRealTimeData)
          Container(
            margin: EdgeInsets.only(bottom: 10.h),
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.green[50]!,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: Colors.green[600]!,
                ),
                SizedBox(width: 6.w),
                Text(
                  'Live',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green[700]!,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.lotDetails?.data?.auction?.currentBidData != null
                      ? StringFile.currentBid
                      : StringFile.startingBid,
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: taupeGray,
                  ),
                ),
                verSpace(5.h),
                Text(
                  controller.currentBidAmount,
                  style: TextStyle(
                    fontSize: 22.sp,
                    color: black131313,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            // if (controller.isUserRegistered)
             (controller.userIdRx.value == currentBidDataUserIdFromSocket)
             ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    StringFile.currentMaxBid,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: taupeGray,
                    ),
                  ),
                  verSpace(5.h),
                  Text(
                    controller.formatBidAmount(currentMaxBid),
                    style: TextStyle(
                      fontSize: 22.sp,
                      color: black131313,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
             : const SizedBox.shrink(),
          ],
        ),
      ],
    );
    });
  }

  Widget _buildAuctionEndedInfo(ProductControllerV1 controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Realised: ",
          style: TextStyle(
            fontSize: 15.sp,
            color: taupeGray,
          ),
        ),
        verSpace(5.h),
                 getCustomText(
           formatBidAmount(controller.isReserveMet ? controller.averageFromAPI : 'Pass'),
           22.sp,
           black131313,
           weight: FontWeight.w600,
         ),
      ],
    );
  }

  Widget _buildReserveStatus(ProductControllerV1 controller) {
    String getReserveStatus() {
      String? reservePrice = controller.getLotNumbersDetailModel.value.data?.auction?.reservePrice;
      String? bidAmount = controller.getLotNumbersDetailModel.value.data?.auction?.currentBidData?.bidAmount;
      
      if (reservePrice == null) {
        return '';
      }
      if (bidAmount == null) {
        return 'Reserve Not Met';
      }
      if (controller.getLotNumbersDetailModel.value.data?.auction?.currentBidData == null) {
        return '';
      }

      reservePrice = reservePrice.trim().replaceAll(RegExp(r'[\^\d]'), '');
      bidAmount = bidAmount.trim().replaceAll(RegExp(r'[\^\d]'), '');

      int reservePriceValue = int.tryParse(reservePrice) ?? 0;
      int bidAmountValue = int.tryParse(bidAmount) ?? 0;

      if (bidAmountValue >= reservePriceValue) {
        return 'Reserve Met';
      } else {
        return 'Reserve Not Met';
      }
    }

    return Text(getReserveStatus());
  }

  Widget _buildAuctionTimer(ProductControllerV1 controller) {
    if (controller.isAuctionEnded) {
      return Text(
        "Auction has Ended!!!",
        style: TextStyle(
          fontSize: 20.sp,
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          StringFile.auctionEndsIn,
          style: TextStyle(
            fontSize: 15.sp,
            color: taupeGray,
          ),
        ),
        verSpace(10.h),
        _buildTimerWidget(),
      ],
    );
  }

  Widget _buildTimerWidget() {
    return GetBuilder<ProductControllerV1>(
      builder: (controller) {
        // Use reactive variables from controller (enterprise approach)
        if (!controller.hasEndTime) {
          return Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.grey[100]!,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'End time not set',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.orange,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          );
        }

        // Check if auction has ended using reactive variable
        if (controller.isAuctionEnded) {
          return Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.grey[100]!,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Auction ended',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          );
        }

        // Use reactive time unit variables from controller
        final days = controller.days;
        final hours = controller.hours;
        final minutes = controller.minutes;
        final seconds = controller.seconds;

        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.grey[100]!,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              // Timer display using reactive variables
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTimerUnit(days.toString(), 'Days'),
                  _buildTimerUnit(hours.toString().padLeft(2, '0'), 'Hours'),
                  _buildTimerUnit(minutes.toString().padLeft(2, '0'), 'Minutes'),
                  _buildTimerUnit(seconds.toString().padLeft(2, '0'), 'Seconds'),
                ],
              ),
              // verSpace(10.h),
              // Timer status
              // Text(
              //   'Time remaining',
              //   style: TextStyle(
              //     fontSize: 14.sp,
              //     color: Colors.green,
              //     fontWeight: FontWeight.w500,
              //   ),
              //   textAlign: TextAlign.center,
              // ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimerUnit(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            color: black131313,
            fontWeight: FontWeight.w600,
          ),
        ),
        Container(
          height: 1.h,
          width: 60.w,
          color: black131313,
        ),
        verSpace(5.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 15.sp,
            color: taupeGray,
          ),
        ),
      ],
    );
  }

  // ==================== BIDDING SECTION ====================
  Widget _buildBiddingSection(ProductControllerV1 controller) {
    if (controller.isAuctionEnded) {
      return SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      child: Column(
        children: [
          verSpace(15.h),
          // Main action button - hide when user is accepted (to avoid duplicate Place Bid buttons)
          Obx(() {
            final controller = Get.find<ProductControllerV1>();
            final status = controller.statusValueRx.value;
            print('214: status: $status');
            // Add loading indicator while status is being fetched (prevents flickering)
            if (status.isEmpty && controller.isGloballyAuthenticated) {
              return Container(
                height: 50.h,
                child: Center(
                  child: CircularProgressIndicator(
                    color: black131313,
                    strokeWidth: 2,
                  ),
                ),
              );
            }
            
            // Only show main action button when user is NOT in Accepted status
            if (status != 'Accepted') {
              return _buildMainActionButton(controller);
            } else{
              if(controller.isUserRegistered==false){
                return CustomAppButton(
                    text: StringFile.signIn,
                    color: black131313,
                    textColor: backgroundColor,
                    border: Border.all(color: Colors.black),
                    buttonTapped: () async {
                      printMyLog('=== SIGN IN BUTTON TAPPED ===');
                      ///pancode
                      /*final productController = Get.find<ProductControllerV1>();
                      productController.auId.value=id.toString();
                      productController.auAssetId.value=assetId.toString();
                      productController.auEndTime.value=endTime.toString();
                      productController.auAuctionId.value=auctionId.toString();
                      productController.auCurrentLotNumber.value=currentLotNumber.toString();
                      productController.auStatus.value=status.toString();
*/
                    //  final loginController = Get.find<LoginControllerV1>();
                    //  loginController.setPreviousRoute(Get.currentRoute);


                      Get.toNamed(Pages.routeLoginPageV1);
                      printMyLog('=== END SIGN IN BUTTON ===');
                    },
                  );;
              }
             
            }
            return SizedBox.shrink();
          }),
          verSpace(20.h),
          // Show bid selection only if user is registered and accepted
          Obx(() {
            final controller = Get.find<ProductControllerV1>();
            final status = controller.statusValueRx.value;
            
            // Use the same status variable that the button uses for consistency
            if (controller.isUserRegistered && status == 'Accepted') {
              return _buildBidAmountSelection(controller);
            }
            return SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  /// Enterprise-level main action button with reactive GetX updates
  Widget _buildMainActionButton(ProductControllerV1 controller) {
    return Column(
      children: [
        // Main action button - Using the exact same logic as working code
        FutureBuilder<SharedPreferences>(
          future: SharedPreferences.getInstance(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return CircularProgressIndicator();
            }
            
            final preferences = snapshot.data!;
            // Try different possible key names for token and userID
            final userID = preferences.getString("UserID") ?? 
                          preferences.getString("userId") ?? 
                          preferences.getString("user_id") ?? 
                          preferences.getString("id") ?? '';
            
            final token = preferences.getString("token") ?? 
                         preferences.getString("Token") ?? 
                         preferences.getString("auth_token") ?? '';
            
            // Initialize token expiration check once and store in controller
            _initializeTokenExpirationCheck();
            
           
            
                         return Obx(() {
               final controller = Get.find<ProductControllerV1>();
               final status = controller.statusValue; // Use the simple getter, not reactive
                  printMyLog('Ram.... status: $status');
              // Show loading state while status is being initialized
              if (status.isEmpty && (controller.isInitializing || !controller.hasInitialized)) {
                return CustomAppButton(
                  text: "Loading...",
                  color: Colors.grey,
                  textColor: Colors.white,
                  border: Border.all(color: Colors.grey),
                  buttonTapped: () {}, // No action while loading
                );
              }
              
              // Handle different statuses appropriately
              if (status == "Pending") {
                // Show "Pending Admin Approval" when status is Pending
                return CustomAppButton(
                  text: "Pending Admin Approval",
                  color: Colors.transparent,
                  textColor: Colors.grey,
                  border: Border.all(color: Colors.grey),
                  buttonTapped: () {}, // No action when pending
                  leftChild: Padding(
                    padding: EdgeInsets.only(right: 8.0.w),
                    child: Icon(
                      Icons.lock,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ),
                );
              } else if (status == "Accepted") {
                // Show "Place Bid" when status is Accepted
                return CustomAppButton(
                  text: "Place Bid",
                  color: black131313,
                  textColor: backgroundColor,
                  border: Border.all(color: black131313),
                  buttonTapped: () async {
                    printMyLog('=== PLACE BID BUTTON TAPPED ===');
                    if (id?.isNotEmpty == true) {
                      controller.handleButtonTap(Get.context!, id!);
                    }
                  },
                );
              } else if (status == "Rejected") {
                // Show "Rejected" when status is Rejected
                return CustomAppButton(
                  text: "Rejected",
                  color: Colors.red,
                  textColor: Colors.white,
                  border: Border.all(color: Colors.red),
                  buttonTapped: () {}, // No action when rejected
                );
              } else if (status == "Not Registered" ) {
                // Show "Not Registered" status explicitly
                final isAuthenticated = controller.isGloballyAuthenticated;
                printMyLog('214 isAuthenticated: $isAuthenticated');
                // If authenticated but not registered, show "Register Now"
                if (isAuthenticated) {
                  // printMyLog('Button logic: User authenticated, showing Register Now');
                  return CustomAppButton(
                    text: StringFile.registerNow,
                    color: black131313,
                    textColor: backgroundColor,
                    border: Border.all(color: black131313),
                    buttonTapped: () async {
                      printMyLog('=== REGISTER NOW BUTTON TAPPED ===');
                      if (id?.isNotEmpty == true) {
                        controller.handleButtonTap(Get.context!, id!);
                      }else{
                        controller.handleButtonTap(Get.context!, controller.auctionId);
                      }
                      printMyLog('=== END REGISTER NOW BUTTON ===');
                    },
                  );
                } else {
                  // Not authenticated, show "Sign In"
                  printMyLog('214 User not authenticated: $isAuthenticated');
                  return CustomAppButton(
                    text: StringFile.signIn,
                    color: black131313,
                    textColor: backgroundColor,
                    border: Border.all(color: Colors.black),
                    buttonTapped: () async {
                      printMyLog('=== SIGN IN BUTTON TAPPED ===');
                      ///pancode
                      /*final productController = Get.find<ProductControllerV1>();
                      productController.auId.value=id.toString();
                      productController.auAssetId.value=assetId.toString();
                      productController.auEndTime.value=endTime.toString();
                      productController.auAuctionId.value=auctionId.toString();
                      productController.auCurrentLotNumber.value=currentLotNumber.toString();
                      productController.auStatus.value=status.toString();*/

                    //  final loginController = Get.find<LoginControllerV1>();
                    //  loginController.setPreviousRoute(Get.currentRoute);
                      var refNo=Get.arguments["refNo"];
                      var endTime=Get.arguments["endTime"];
                      var id=Get.arguments["id"];
                      var assetId=Get.arguments["assetId"];
                      var auctionId=Get.arguments["auctionId"];
                      var currentLotNumber=Get.arguments["currentLotNumber"];
                      var status=Get.arguments["status"];
                      var cardIndex=Get.arguments["cardIndex"];
                      debugPrint('on login---button');
                      print("id----->${id.toString()}");
                      print("assetId----->${assetId.toString()}");

                      Get.toNamed(Pages.routeLoginPageV1,
                          arguments: {
                            "refNo": refNo,
                            "endTime": endTime,
                            "id":id,
                            "assetId": assetId,
                            "auctionId": auctionId,
                            "currentLotNumber": currentLotNumber,
                            "status": status,
                            "cardIndex": cardIndex,
                          }
                      );
                      printMyLog('=== END SIGN IN BUTTON ===');
                    },
                  );
                }
              } else if (status.isEmpty && controller.hasInitialized) {
                // Status is empty but controller has finished initializing
                // This might indicate an error or missing data
                printMyLog('Button logic: Status is empty after initialization, showing error state');
                return CustomAppButton(
                  text: "Status Error",
                  color: Colors.red,
                  textColor: Colors.white,
                  border: Border.all(color: Colors.red),
                  buttonTapped: () async {
                    printMyLog('=== STATUS ERROR BUTTON TAPPED ===');
                    // Try to refresh the status
                    if (id?.isNotEmpty == true) {
                      printMyLog('Force refreshing status for auction: $id');
                      await controller.forceRefreshCurrentAuctionStatus();
                      
                      // Check if status was updated
                      final newStatus = controller.statusValue;
                      printMyLog('Status after refresh: "$newStatus"');
                      
                      if (newStatus.isNotEmpty) {
                        Get.snackbar(
                          'Status Updated',
                          'Status refreshed successfully: $newStatus',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                        );
                      } else {
                        Get.snackbar(
                          'Status Error',
                          'Failed to refresh status. Please try again.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                      }
                    }
                    printMyLog('=== END STATUS ERROR BUTTON ===');
                  },
                );
           
              // } else if (status.isEmpty && controller.hasInitialized) {
              // // Status is empty but controller has finished initializing
              // // This might indicate an error or missing data
              // printMyLog('Button logic: Status is empty after initialization, showing Sign In button');
              // // Show Sign In button instead of Status Error
              // return CustomAppButton(
              //   text: StringFile.signIn,
              //   color: black131313,
              //   textColor: backgroundColor,
              //   border: Border.all(color: Colors.black),
              //   buttonTapped: () async {
              //     printMyLog('=== SIGN IN BUTTON TAPPED ===');
              //     Get.toNamed(Pages.routeLoginPageV1);
              //     printMyLog('=== END SIGN IN BUTTON ===');
              //   },
              // );
  
              } else {
                // Default case: Check if user is authenticated for registration
                final isAuthenticated = controller.isGloballyAuthenticated;
                printMyLog('Ram isAuthenticated: $isAuthenticated');
                // If authenticated but no registration status, show "Register Now"
                if (isAuthenticated) {
                  printMyLog('Button logic: User authenticated, showing Register Now');
                  return CustomAppButton(
                    text: StringFile.registerNow,
                    color: black131313,
                    textColor: backgroundColor,
                    border: Border.all(color: black131313),
                    buttonTapped: () async {
                      printMyLog('=== REGISTER NOW BUTTON TAPPED ===');
                      if (id?.isNotEmpty == true) {
                        controller.handleButtonTap(Get.context!, id!);
                      }
                      printMyLog('=== END REGISTER NOW BUTTON ===');
                    },
                  );
                } else {
                  // Not authenticated, show "Sign In"
                  printMyLog('Button logic: User not authenticated, showing Sign In');
                  return CustomAppButton(
                    text: StringFile.signIn,
                    color: black131313,
                    textColor: backgroundColor,
                    border: Border.all(color: Colors.black),
                    buttonTapped: () async {
                      printMyLog('=== SIGN IN BUTTON TAPPED ===');
                      ///pancode
                      /*final productController = Get.find<ProductControllerV1>();
                      productController.auId.value=id.toString();
                      productController.auAssetId.value=assetId.toString();
                      productController.auEndTime.value=endTime.toString();
                      productController.auAuctionId.value=auctionId.toString();
                      productController.auCurrentLotNumber.value=currentLotNumber.toString();
                      productController.auStatus.value=status.toString();
*/
                    //  final loginController = Get.find<LoginControllerV1>();
                    //  loginController.setPreviousRoute(Get.currentRoute);


                      Get.toNamed(Pages.routeLoginPageV1);
                      printMyLog('=== END SIGN IN BUTTON ===');
                    },
                  );
                }
              }
            });
          },
        ),
        
                 // Manual refresh button for debugging
        //  SizedBox(height: 10),
        //  CustomAppButton(
        //    text: "Manual Status Check",
        //    color: Colors.blue,
        //    textColor: Colors.white,
        //    border: Border.all(color: Colors.blue),
        //    buttonTapped: () async {
        //      printMyLog('=== MANUAL STATUS CHECK BUTTON TAPPED ===');
        //      final controller = Get.find<ProductControllerV1>();
        //      if (id?.isNotEmpty == true) {
        //        printMyLog('Calling getAuctionRegistration for id: $id');
        //        await controller.getAuctionRegistration(id!);
        //        printMyLog('After getAuctionRegistration - statusValue: ${controller.statusValue}');
        //      } else {
        //        printMyLog('No ID available for manual status check');
        //      }
        //      printMyLog('=== END MANUAL STATUS CHECK ===');
        //    },
        //  ),
         
        //            // Debug status button
        //   SizedBox(height: 10),
        //   CustomAppButton(
        //     text: "Debug Status",
        //     color: Colors.orange,
        //     textColor: Colors.white,
        //     border: Border.all(color: Colors.orange),
        //     buttonTapped: () async {
        //       printMyLog('=== DEBUG STATUS BUTTON TAPPED ===');
        //       final controller = Get.find<ProductControllerV1>();
        //       printMyLog('Controller eventId: ${controller.eventId}');
        //       printMyLog('Controller statusValue getter: ${controller.statusValue}');
        //       printMyLog('Controller statusValueRx.value: ${controller.statusValueRx.value}');
        //       printMyLog('Controller isInitializing: ${controller.isInitializing}');
        //       printMyLog('Controller hasInitialized: ${controller.hasInitialized}');
        //       printMyLog('UI id parameter: $id');
              
        //       // Check SharedPreferences directly
        //       SharedPreferences preferences = await SharedPreferences.getInstance();
        //       String storedStatus = preferences.getString('status_$id') ?? 'NOT_FOUND';
        //       printMyLog('SharedPreferences status_$id: $storedStatus');
              
        //       // Check all status-related keys in SharedPreferences
        //       Set<String> keys = preferences.getKeys();
        //       for (String key in keys) {
        //         if (key.startsWith('status_')) {
        //           String value = preferences.getString(key) ?? 'NULL';
        //           printMyLog('SharedPreferences key "$key" = "$value"');
        //         }
        //       }
              
        //       // Call the new debug method
        //       controller.debugAllStatusValues();
              
        //       printMyLog('=== END DEBUG STATUS ===');
        //     },
        //   ),
         
        //            // Force initialize status button
        //   SizedBox(height: 10),
        //   CustomAppButton(
        //     text: "Force Initialize Status",
        //     color: Colors.purple,
        //     textColor: Colors.white,
        //     border: Border.all(color: Colors.purple),
        //     buttonTapped: () async {
        //       printMyLog('=== FORCE INITIALIZE STATUS BUTTON TAPPED ===');
        //       final controller = Get.find<ProductControllerV1>();
        //       if (id?.isNotEmpty == true) {
        //         printMyLog('Force initializing status for id: $id');
        //         await controller.initializeStatusFromSharedPreferences();
        //         printMyLog('After force initialization - statusValue: ${controller.statusValue}');
        //       } else {
        //         printMyLog('No ID available for force initialization');
        //       }
        //       printMyLog('=== END FORCE INITIALIZE STATUS ===');
        //     },
        //   ),
          
          // Manual status setting buttons for testing
          // SizedBox(height: 10),
          // Row(
          //   children: [
          //     Expanded(
          //       child: CustomAppButton(
          //         text: "Set Pending",
          //         color: Colors.orange,
          //         textColor: Colors.white,
          //         border: Border.all(color: Colors.orange),
          //         buttonTapped: () async {
          //           printMyLog('=== SET PENDING STATUS BUTTON TAPPED ===');
          //           final controller = Get.find<ProductControllerV1>();
          //           if (id?.isNotEmpty == true) {
          //             await controller.setStatusManually('Pending', id);
          //             printMyLog('Status set to Pending');
          //           }
          //           printMyLog('=== END SET PENDING STATUS ===');
          //         },
          //       ),
          //     ),
          //     SizedBox(width: 10.w),
          //     Expanded(
          //       child: CustomAppButton(
          //         text: "Set Accepted",
          //         color: Colors.green,
          //         textColor: Colors.white,
          //         border: Border.all(color: Colors.green),
          //         buttonTapped: () async {
          //           printMyLog('=== SET ACCEPTED STATUS BUTTON TAPPED ===');
          //           final controller = Get.find<ProductControllerV1>();
          //           if (id?.isNotEmpty == true) {
          //             await controller.setStatusManually('Accepted', id);
          //             printMyLog('Status set to Accepted');
                      
          //             // Show success message
          //             Get.snackbar(
          //               'Status Updated',
          //               'Status manually set to Accepted',
          //               snackPosition: SnackPosition.BOTTOM,
          //               backgroundColor: Colors.green,
          //               colorText: Colors.white,
          //             );
          //           }
          //           printMyLog('=== END SET ACCEPTED STATUS ===');
          //         },
          //       ),
          //     ),
          //   ],
          // ),
      ],
    );
  }

  /// Initialize token expiration check once and store in controller
  void _initializeTokenExpirationCheck() {
    final controller = Get.find<ProductControllerV1>();
    if (!controller.hasInitializedTokenExpiration) {
      Get.find<LoginController>().isTokenExpired().then((value) {
        controller.isTokenExpired.value = value;
        controller.hasInitializedTokenExpiration = true;
        printMyLog('Token expiration initialized: $value');
      });
    }
  }


    Widget _buildBidAmountSelection(ProductControllerV1 controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bid selection dropdown - moved above Place Bid button
        InkWell(
          onTap: controller.toggleBidSelection,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              border: Border.all(color: black131313),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                  controller.selectedTextRx.value.isEmpty
                      ? StringFile.selectBid
                      : controller.selectedTextRx.value,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: black131313,
                  ),
                  textAlign: TextAlign.center,
                ),
                ),
               
                                 Icon(
                   controller.isStep2ActiveRx.value
                       ? Icons.arrow_upward
                       : Icons.arrow_downward,
                   color: black131313,
                   size: 20,
                 ),
              ],
            ),
          ),
        ),
         // Bid increments dropdown - using enterprise-level GetX logic
         if (controller.isStep2ActiveRx.value) ...[
          verSpace(10.h),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: black131313),
            ),
            child: Column(
              children: [
                verSpace(10.h),
                 Obx(() {
                   // Get bid increments from controller's reactive WebSocket data
                   final bidIncrements = controller.bidIncrementsValues;
                   
                   return SizedBox(
                     height: 400.h,
                     child: ListView.builder(
                       itemCount: bidIncrements.length,
                       itemBuilder: (context, index) {
                         return InkWell(
                           onTap: () {
                             // Handle both formats: simple values and objects with value property
                             String incrementValue;
                             if (bidIncrements[index] is Map) {
                               incrementValue = bidIncrements[index]["value"].toString();
                             } else {
                               incrementValue = bidIncrements[index].toString();
                             }
                             
                             controller.selectedTextRx.value = incrementValue;
                             printMyLog('selectedText=====>${controller.selectedTextRx.value}');
                             controller.isStep2ActiveRx.value = false;
                           },
                           child: Column(
                             children: [
                               Padding(
                                 padding: const EdgeInsets.symmetric(vertical: 5.0),
                                 child: getCustomText(
                                   // Handle both formats: simple values and objects with value property
                                   bidIncrements[index] is Map 
                                       ? "${bidIncrements[index]["value"]}"
                                       : "${bidIncrements[index]}",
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
                   );
                 }),
                verSpace(8.h),
              ],
            ),
          ),
        ],
        verSpace(10.h),
        // Place bid button - always visible when user is accepted
        CustomAppButton(
          text: StringFile.placeBid,
          color:controller.selectedTextRx.value == '' ? Colors.grey : const Color(0xFF747373),
          textColor: backgroundColor,
          buttonTapped: () {
            // final effectiveAuctionId = controller.auctionIdFromApi ?? controller.auctionId ?? auctionId ?? '';
            // controller.placeBid(Get.context!, effectiveAuctionId);
            debugPrint("id on tap==========>${id}");
            if (id != null && id!.isNotEmpty) {
              controller.placeBid(Get.context!, id!);
            } else {
              // Show error message if no auction ID
              Get.snackbar(
                'Error',
                'No auction ID available',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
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
       
        Obx(() {
             final userID = controller.userIdRx.value;
            final bid = controller.bidValues;
            final myMaxBid = bid.where((bidItem) => bidItem['userId'] == userID)
                .map<int?>((bidItem) => num.tryParse(bidItem['bidAmount'].toString())?.toInt())
                .fold<int>(0, (int max, int? bidAmount) => bidAmount != null && bidAmount > max ? bidAmount : max);
            
            final otherMaxBid = bid.where((bidItem) => bidItem['userId'] != userID)
                .map<int?>((bidItem) => num.tryParse(bidItem['bidAmount'].toString())?.toInt())
                .fold<int>(0, (int max, int? bidAmount) => bidAmount != null && bidAmount > max ? bidAmount : max);
            return Column(
              children: [
                if (status != 'confirmed' && controller.formatBidAmountRemoveDecimalValue(myMaxBid.toString()) != '\$0')
                  Row(
                    children: [
                      getCustomText(
                        "Your Bid : ",
                        18.sp,
                        myMaxBid > otherMaxBid ? Colors.green : const Color(0xFFA9A9A9),
                        weight: FontWeight.bold,
                      ),
                      getCustomText(
                        controller.formatBidAmountRemoveDecimalValue(myMaxBid.toString()),
                        18.sp,
                        myMaxBid > otherMaxBid ? Colors.green : const Color(0xFFA9A9A9),
                        weight: FontWeight.bold,
                      ),
                    ],
                  ),
                if (status != 'confirmed' && controller.formatBidAmountRemoveDecimalValue(myMaxBid.toString()) != '\$0' && controller.formatBidAmountRemoveDecimalValue(otherMaxBid.toString()) != '\$0')
                  Row(
                    children: [
                      getCustomText(
                        "Against you : ",
                        18.sp,
                        const Color(0xFFA9A9A9),
                        weight: FontWeight.bold,
                      ),
                      getCustomText(
                        controller.formatBidAmountRemoveDecimalValue(otherMaxBid.toString()),
                        18.sp,
                        const Color(0xFFA9A9A9),
                        weight: FontWeight.bold,
                      ),
                    ],
                  ),
              ],
            );
        }),
      ],
    );
  }

  // ==================== PRODUCT DESCRIPTION ====================
  Widget _buildProductDescription(ProductControllerV1 controller) {
    if (controller.productDescription.isEmpty) return SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verSpace(30.h),
          Text(
            'Description',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: black131313,
            ),
          ),
          verSpace(10.h),
          Text(
            controller.productDescription,
            style: TextStyle(
              fontSize: 14.sp,
              color: black131313,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== FOOTER ====================
  Widget _buildFooter() {
    return Padding(
      padding: EdgeInsets.only(top: 50.h),
      child: const FooterBarMobile(),
    );
  }

  // ==================== BID HISTORY ====================
  Widget _buildBidHistory(ProductControllerV1 controller) {
    return Padding(
      // padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      padding: EdgeInsets.symmetric(horizontal: 1.0.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verSpace(60.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            child: Row(
              children: [
                getCustomText(
                  'Bids (${controller.bidHistoryCount ?? 0})',
                  15.sp,
                  darkGray,
                ),
                const Spacer(),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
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
                      TextSpan(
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
                    controller.myBidsValue.value = !controller.myBidsValue.value;
                  },
                  child: Icon(
                    controller.myBidsValue.value == true ? Icons.remove : Icons.add,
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
          Obx(() {
            // Only show bid table when myBidsValue is true
            print('214: Bid history - myBidsValue: ${controller.myBidsValue.value}');
            if (!controller.myBidsValue.value) {
              return const SizedBox.shrink();
            }
            
            final bid = controller.bidValues;
            final userID = controller.userIdRx.value;
            
            if (bid.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: getCustomText(
                  'No bids available yet',
                  17.sp,
                  taupeGray,
                  height: 2.h,
                ),
              );
            }
            
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 15.0.w,
                dividerThickness: 0,
                columns: <DataColumn>[
                  DataColumn(
                    label: _commonColumnData('S No'),
                  ),
                  DataColumn(
                    label: _commonColumnData('Paddle No'),
                  ),
                  DataColumn(
                    label: _commonColumnData('Date'),
                  ),
                  DataColumn(
                    label: _commonColumnData('Time'),
                  ),
                  DataColumn(
                    label: _commonColumnData('Bid'),
                  ),
                ],
                rows: bid.map<DataRow>((bidItem) {
                  int index = bid.indexOf(bidItem);
                  
                  return DataRow(
                    color: WidgetStateProperty.resolveWith<Color?>(
                      (Set<WidgetState> states) {
                        var highestBidder;
                        if (controller.wsAuctionData?['currentBidData'] != null) {
                          highestBidder = controller.wsAuctionData!['currentBidData']['bidAmount'];
                        }
                        final userHasBid = bid.any((bid) => bid['userId'] == userID);
                        
                        if (!userHasBid) {
                          return const Color(0xFFFFFFFF); // White
                        } else if (bidItem['userId'] == userID && index == 0) {
                          return const Color(0xFFC4EAC4); // Green
                        } else if (bidItem['userId'] == userID && index != 0) {
                          return const Color(0xFFFF8686); // Red
                        } else {
                          return const Color(0xFFD3D3D3); // Gray
                        }
                      },
                    ),
                    cells: [
                      DataCell(Text('${index + 1}')),
                      DataCell(Text("${bidItem['paddleNumber'] ?? 'N/A'}")),
                      DataCell(Text(_commonDate(bidItem['createdAt']))),
                      DataCell(Text(_formatDate(bidItem['createdAt']))),
                      DataCell(
                        Row(
                          children: [
                            Text(
                              controller.formatBidAmount(bidItem['bidAmount']),
                              style: TextStyle(
                                decoration: (bidItem['isRejected'] == true) 
                                  ? TextDecoration.lineThrough 
                                  : TextDecoration.none,
                              ),
                            ),
                            if (userID == bidItem['userId'])
                              Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: Text(
                                  'My Bid',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.blue[600]!,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            );
          }),
          // Add spacing below the table when expanded
          Obx(() => controller.myBidsValue.value == true ? verSpace(20.h) : const SizedBox()),
        ],
      ),
    );
  }

  Widget _commonColumnData(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: black131313,
      ),
    );
  }

  String _commonDate(String? dateString) {
      if (dateString == null) return 'N/A';
      try {
        // Parse the date string
        final parsedDate = DateTime.parse(dateString);

        // Convert to the device's local timezone
        final localDate = parsedDate.toLocal();

        return '${localDate.day}/${localDate.month}/${localDate.year}';
      } catch (e) {
        return 'N/A';
      }
    }

  // String _commonDate(String? dateString) {
  // if (dateString == null) return 'N/A';
  // try {
  //   final dateUtc = DateTime.parse(dateString).toUtc();
  //   // Convert to Singapore time (UTC +8)
  //   final singaporeDate = dateUtc.add(const Duration(hours: 8));

  //   return '${singaporeDate.day}/${singaporeDate.month}/${singaporeDate.year}';
  //   } catch (e) {
  //     return 'N/A';
  //   }
  // }

  // String _formatDate(String? dateString) {
  //   if (dateString == null) return 'N/A';
  //   try {
  //     final date = DateTime.parse(dateString);
  //     return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  //   } catch (e) {
  //     return 'N/A';
  //   }
  // }
   String _formatDate(String? dateString) {
      if (dateString == null) return 'N/A';
      try {
        // Parse the input date string
        final parsedDate = DateTime.parse(dateString);

        // Convert to device's local time zone
        final localDate = parsedDate.toLocal();

        // Format to 12-hour time with AM/PM
        final hour = localDate.hour % 12 == 0 ? 12 : localDate.hour % 12;
        final minute = localDate.minute.toString().padLeft(2, '0');
        final period = localDate.hour >= 12 ? 'PM' : 'AM';

        return '$hour:$minute $period';
      } catch (e) {
        return 'N/A';
      }
    }



  /// Create navigation route to previous lot
  void _navigateToPreviousLot(BuildContext context, ProductControllerV1 controller) {
    try {
      print('=== NAVIGATION DEBUG ===');
      print('Attempting to navigate to previous lot');
      print('Current lot: ${controller.currentLotNumber}');
      print('Previous lot: ${controller.previousLotNumber}');
      print('Has previous lot: ${controller.hasPreviousLot}');
      
      // Safety checks
      if (!controller.hasPreviousLot) {
        print('Cannot navigate - no previous lot available');
        return;
      }
      
      if (controller.previousLotNumber.isEmpty) {
        print('Cannot navigate - previous lot number is empty');
        return;
      }
      
      // Check if context is still valid
      if (!context.mounted) {
        print('Context is no longer mounted, cannot navigate');
        return;
      }
      
      print('Creating navigation route...');
      
      // Use Navigator.push instead of pushReplacement for safety
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductPageMobileRegisterScreenV1(
            key: UniqueKey(),
            /*id: controller.id.value,
            assetId: controller.assetId,
            endTime: controller.endTime.value,
            auctionId: controller.auctionId,
            currentLotNumber: controller.previousLotNumber,
            status: controller.statusValue2Rx.value,*/
          ),
        ),
      );
      
      print('Navigation completed successfully');
    } catch (e) {
      print('Navigation error: $e');
      // Show error message instead of crashing
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Navigation failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ==================== ROUTE TO SCREEN ====================
  void routeToScreen(String redirectionScreen) {
    if (redirectionScreen.isNotEmpty) {
      Get.toNamed(redirectionScreen);
    }
  }
}                        

// ==================== WATCH DETAIL MODEL ====================
class WatchDetail {
  final String? title;
  final String? value;

  WatchDetail({this.title, this.value});
}

// ==================== PRODUCT DATA OPEN CLASS ====================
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
                                future: Future.value(parseWatchDetails(widget.description.trim())),
                                builder: (context, snapshot) {
                                  print('Ram ... snapshot.data ${snapshot.data}');
                                  if (snapshot.data == null) {
                                    return const SizedBox();
                                  }
                                  List<WatchDetail>? watchDetails1 = snapshot.data;
                                  print('Ram ... watchDetails1.length ${watchDetails1!.length}');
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
                                                      watchDetails2[index].value ?? '',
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
                                        Get.find<ProductControllerV1>().getLotNumbersDetailModel.value.data?.auction?.lotAssay ?? 'Ram',
                                        14.sp,   
                                        black131313,
                                      ),
                                    ],
                                  )
                                : widget.index == 2
                                    ? Column(children: [
                                        getCustomText(
                                          Get.find<ProductControllerV1>().getLotNumbersDetailModel.value.data?.auction?.conditionalReportUrl ?? 'Ram',
                                          14.sp,
                                          black131313,
                                        ),
                                      ])
                                    : Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          verSpace(5.h),
                                          getCustomText(
                                            Get.find<ProductControllerV1>().getLotNumbersDetailModel.value.data?.auction?.biography ?? 'Ram',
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
  print('Ram ... parseWatchDetailsInBackground input ${input}');
  return compute(parseWatchDetails, input);
}

// List<WatchDetail> parseWatchDetails(String input) {
//   List<WatchDetail> details = [];
//   List<String> genericDescriptions = [];

//   RegExp regex = RegExp(r"^(\w[\w\s/]*?)\s*\t(.*)$", multiLine: true);
//   List<String> lines = input.split('\n');

//   for (String line in lines) {
//     RegExpMatch? match = regex.firstMatch(line);
//     if (match != null && match.groupCount == 2) {
//       String title = match.group(1)?.trim() ?? '';
//       String value = match.group(2)?.trim() ?? '';
//       if (title.isNotEmpty) {
//         details.add(WatchDetail(title: title, value: value));
//       }
//     } else if (line.trim().isNotEmpty) {
//       genericDescriptions.add(line.trim());
//     }
//   }

//   for (String description in genericDescriptions) {
//     details.add(WatchDetail(value: description));
//   }

//   return details;
// }
// List<WatchDetail> parseWatchDetails(String input) {
//   List<WatchDetail> details = [];
//   List<String> genericDescriptions = [];

//   // Match "title <tab or big space> value"
//   RegExp regex = RegExp(r"^(.+?)\s*[\t]{1,}\s*(.*)$", multiLine: true);

//   List<String> lines = input.split('\n');

//   for (String line in lines) {
//     RegExpMatch? match = regex.firstMatch(line);
//     if (match != null && match.groupCount >= 2) {
//       String title = match.group(1)?.trim() ?? '';
//       String value = match.group(2)?.trim() ?? '';
//       if (title.isNotEmpty) {
//         details.add(WatchDetail(title: title, value: value));
//       }
//     } else if (line.trim().isNotEmpty) {
//       genericDescriptions.add(line.trim());
//     }
//   }

//   for (String description in genericDescriptions) {
//     details.add(WatchDetail(value: description));
//   }

//   return details;
// }
List<WatchDetail> parseWatchDetails(String input) {
  List<WatchDetail> details = [];
  List<String> genericDescriptions = [];
  print('Ram ... parseWatchDetails input ${input}');  
  // Match "title <whitespace> value"
  RegExp regex = RegExp(r"^(.+?)\s{1,}(.*)$", multiLine: true);

  List<String> lines = input.split('\n');
  print('Ram ... lines ${lines}');
  for (String line in lines) {
    RegExpMatch? match = regex.firstMatch(line);
    if (match != null && match.groupCount >= 2) {
      String title = match.group(1)?.trim() ?? '';
      String value = match.group(2)?.trim() ?? '';
      print('Ram ... title ${title} value ${value}');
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
  print('Ram ... details ${details}');
  return details;
}

}
// ==================== LOADING VIEW ====================

//   Future<List<WatchDetail>> parseWatchDetailsInBackground(String input) async {
//     return compute(parseWatchDetails, input);
//   }

//   List<WatchDetail> parseWatchDetails(String input) {
//     List<WatchDetail> details = [];
//     List<String> genericDescriptions = [];

//     RegExp regex = RegExp(r"^(\w[\w\s/]*?)\s*\t(.*)$", multiLine: true);
//     List<String> lines = input.split('\n');

//     for (String line in lines) {
//       RegExpMatch? match = regex.firstMatch(line);
//       if (match != null && match.groupCount == 2) {
//         String title = match.group(1)?.trim() ?? '';
//         String value = match.group(2)?.trim() ?? '';
//         if (title.isNotEmpty) {
//           details.add(WatchDetail(title: title, value: value));
//         }
//       } else if (line.trim().isNotEmpty) {
//         genericDescriptions.add(line.trim());
//       }
//     }

//     for (String description in genericDescriptions) {
//       details.add(WatchDetail(value: description));
//     }

//     return details;
//   }

//   Widget detailsData(String title, String titleName) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: 20.0.h),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           getCustomText(
//             title,
//             14.sp,
//             darkGray,
//           ),
//           verSpace(2.h),
//           getCustomText(titleName, 16.sp, black131313, weight: FontWeight.w400),
//         ],
//       ),
//     );
//   }
// }

// ==================== LOADING VIEW ====================
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(black131313),
          ),
                     const SizedBox(height: 16),
           const Text(
             'Loading asset details...',
             style: TextStyle(
               fontSize: 16,
               color: Colors.grey,
             ),
           ),
           const SizedBox(height: 8),
           const Text(
             'Please wait while we fetch the data',
             style: TextStyle(
               fontSize: 12,
               color: Colors.grey,
             ),
           ),
           const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ==================== ERROR VIEW ====================
class _ErrorView extends StatelessWidget {
  final String? auctionId;
  final String? currentLotNumber;
  final String? endTime;

  const _ErrorView({
    this.auctionId,
    this.currentLotNumber,
    this.endTime,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[400]!,
          ),
                     const SizedBox(height: 16),
           const Text(
             'Failed to load product details',
             style: TextStyle(
               fontSize: 18,
               fontWeight: FontWeight.w600,
               color: Colors.red,
             ),
           ),
           const SizedBox(height: 8),
           const Text(
             'Please try again later',
             style: TextStyle(
               fontSize: 14,
               color: Colors.grey,
             ),
           ),
           const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // Retry loading
              final controller = Get.find<ProductControllerV1>();
              final effectiveAuctionId = controller.auctionIdFromApi ?? auctionId ?? '';
              
              if (auctionId != null && auctionId!.isNotEmpty && currentLotNumber != null && endTime != null) {
                 controller.initializeProductPage(
                   auctionId: auctionId!,
                  lotNumber: currentLotNumber!,
                  endTime: endTime!,
                );
              } else {
                Get.snackbar(
                  'Error',
                  'Missing required data for retry. Please go back and try again.',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            child: Text('Retry'),
          ),
        ],
      ),
    );
  }
}

/// WebSocket connection status indicator
// Widget _buildWebSocketStatus(ProductControllerV1 controller) {
//   return Container(
//     padding: EdgeInsets.all(12.w),
//     decoration: BoxDecoration(
//       color: controller.isWebSocketConnected ? Colors.green[50]! : Colors.orange[50]!,
//       borderRadius: BorderRadius.circular(8),
//       border: Border.all(
//         color: controller.isWebSocketConnected ? Colors.green[200]! : Colors.orange[200]!,
//       ),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(
//               controller.isWebSocketConnected ? Icons.wifi : Icons.wifi_off,
//               color: controller.isWebSocketConnected ? Colors.green[600]! : Colors.orange[600]!,
//               size: 20,
//             ),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(
//                 controller.realTimeStatus,
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: controller.isWebSocketConnected ? Colors.green[700]! : Colors.orange[700]!,
//                 ),
//               ),
//             ),
//             if (!controller.isWebSocketConnected)
//               InkWell(
//                 onTap: controller.reconnectWebSocket,
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
//                   decoration: BoxDecoration(
//                     color: Colors.orange[600]!,
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                   child: Text(
//                     'Reconnect',
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.white,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         if (controller.webSocketError.isNotEmpty)
//           Padding(
//             padding: EdgeInsets.only(top: 8.h),
//             child: Text(
//               controller.webSocketError,
//               style: TextStyle(
//                 fontSize: 12,
//                 color: Colors.red[600]!,
//               ),
//             ),
//           ),
//       ],
//     ),
//   );
// }

// ==================== ROUTE TO SCREEN ====================
void routeToScreen(String redirectionScreen) {
  if (redirectionScreen.isNotEmpty) {
    Get.toNamed(redirectionScreen);
  }
}

  // ==================== PRODUCT DATA OPEN CLASS ====================
  Widget _buildProductDataOpenClass(BuildContext context, ProductControllerV1 controller) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      child: Column(
        children: List.generate(
          controller.dataList.length,
          (index) => ProductDataOpenClass(
            index: index,
            description: controller.productDescription,
          ),
        ),
      ),
    );
  }

  // ==================== OTHER HIGHLIGHTS WIDGET ====================
  Widget _buildOtherHighlights(BuildContext context, ProductControllerV1 controller) {
  return Column(
    children: [
      verSpace(30.h),
      Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 16.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(right: 16.0.w),
              child: getIvyPrestoCustomText(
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
                return Get.find<HomePageController>().isActive.value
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
                                      Get.toNamed('/product-page-mobile-register-v1', arguments: {
                                        'id': HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].id,
                                        'assetId': '${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].assetEdition?.assetsData?.id}',
                                        'endTime': HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].endTime.toString(),
                                        'auctionId': HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].auctionId,
                                        'currentLotNumber': HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].lotNumber,
                                        'status': HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].status,
                                      });
                                
                                      printMyLog('Ram .... id===>${HomePageController.to.featuredDataHomePageModel.value.data?.auctions?[index].id}');
                                    },
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: double.infinity.w,
                                          color: backgroundColor,
                                          child: Center(
                                            child: CachedNetworkImage(
                                              imageUrl: "$imageUri/${Get.find<HomePageController>().featuredDataHomePageModel.value.data?.auctions?[index].assetEdition?.assetsData?.thumbnailUrl}",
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
                                                  "(c) ${controller.getLotNumbersDetailModel.value.data?.auction?.assetEdition?.assetsData?.year ?? ''}",
                                                  16.sp,
                                                  black131313,
                                                ),
                                                verSpace(10.h),
                                                Padding(
                                                  padding: EdgeInsets.only(right: 16.0.w),
                                                  child: getCustomText(
                                                    "${Get.find<HomePageController>().featuredDataHomePageModel.value.data?.auctions?[index].assetEdition?.assetsData?.refNo}",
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
                                                          'Starting Bid',
                                                          14.sp,
                                                          black131313,
                                                        ),
                                                        getCustomText(
                                                          controller.formatBidAmount(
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
                text : 'View All',
                color: black131313,
                textColor: backgroundColor,
                buttonTapped: () async {
                  final productController = Get.find<ProductController>();
                  final auctionController = Get.find<AuctionController>();
                  await productController.getHighlightRedirection();
                  auctionController.showCatalogueAuctionWidget.value = true;
                  routeToScreen(productController.redirectionScreen.value);
                },
              ),
            ),
            verSpace(50.h),
          ],
        ),
      ),
      ),
//     ];
//   }
// }
],
  );
}