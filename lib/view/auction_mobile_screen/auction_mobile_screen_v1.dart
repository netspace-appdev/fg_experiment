import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shaerylproject/utils/widgets/common_footer_side.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/theme_data/string_file.dart';
import '../../utils/widgets/custom_dropdown.dart';
import '../../utils/widgets/button.dart';
import '../../utils/widgets/common_app_bar.dart';
import '../../utils/widgets/custom_widgets.dart';
import '../../utils/app_images/app_images.dart';
import '../../controller/auction_controller/auction_controller_v1.dart';
import '../../controller/auction_controller/auction_video_controller_v1.dart';
import '../../routes/navigation_routes.dart';
import '../../controller/home_controller/home_controller.dart';
import '../login_screen/login_screen.dart';
import 'package:flutter/services.dart';
import 'you_tube_video/pages/youTube_video_screen_v1.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'widgets/auction_open_class_v1.dart';
import 'widgets/brand_search_dropdown_v1.dart';
import '../../controller/auction_controller/brand_search_dropdown_controller_v1.dart';
import '../product_page_mobile_register_screen/product_page_mobile_register_screen_v1.dart';
import '../../utils/constants/constants.dart';
import 'widgets/auction_favorite_v1.dart';
import '../../controller/auction_controller/auction_mobile_controller.dart';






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


class AuctionMobileScreenV1 extends StatelessWidget {
  const AuctionMobileScreenV1({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final HomePageController homePageController = Get.put(HomePageController());
    final ScrollController scrollController = ScrollController();

    // Ensure AuctionControllerV1 is available
    if (!Get.isRegistered<AuctionControllerV1>()) {
      Get.put(AuctionControllerV1());
    }

    return GetBuilder<AuctionControllerV1>(
      builder: (controller) {
        return Obx(() {
          return PopScope(
            canPop: controller.showCatalogueAuctionWidget.value,
            onPopInvokedWithResult: (bool didPop, dynamic result) {
              if (!didPop && !controller.showCatalogueAuctionWidget.value) {
                // User is viewing assets, go back to catalogue view
                controller.showCatalogueAuctionWidget.value = true;
                controller.auctionsCatalogueListById.clear();
                controller.assetsData.clear();
                controller.isShowingAssets.value = false;
                controller.clearAssetFilters();
              }
            },
            child: Scaffold(
              key: scaffoldKey,
              drawer: _buildDrawer(homePageController),
              appBar: _buildAppBar(scaffoldKey, scrollController),
              body: _buildBody(controller, scrollController, context),
            ),
          );
        });
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
      GlobalKey<ScaffoldState> scaffoldKey, ScrollController scrollController) {
    return CommonAppBar1(
      scaffoldKey: scaffoldKey,
      scrollController: scrollController,
    );
  }

  Widget _buildDrawer(HomePageController homePageController) {
    return Drawer(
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
                    SharedPreferences preferences =
                        await SharedPreferences.getInstance();
                    String userID = preferences.getString("UserID") ?? '';
                    String token = preferences.getString("token") ?? '';
                    if (token.isEmpty ||
                        userID.isEmpty ||
                        await homePageController.isTokenExpired()) {
                      Get.offAll(() => const LoginScreen());
                    } else {
                      Get.toNamed(Pages.routeMyProfile);
                    }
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
                SharedPreferences preferences =
                    await SharedPreferences.getInstance();
                preferences.setString(
                    "routeName",
                    homePageController.routeMap[item] ??
                        Pages.routeDefaultPage);
                // String routeName = preferences.getString("routeName") ?? '';
                Get.back();
                print("item: 204 $item");
                print("homePageController.routeMap[item]: 205 ${homePageController.routeMap[item]}");
                if(item == StringFile.auction){
                controller.showCatalogueAuctionWidget.value = true;
                }
                Get.toNamed(homePageController.routeMap[item] ??
                    Pages.routeDefaultPage);
              },
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildBody(
      AuctionControllerV1 controller, ScrollController scrollController, BuildContext context) {
    return SafeArea(
      child: Container(
        color: backgroundColor,
        child: Obx(() {
          if (controller.showCatalogueAuctionWidget.value) {
            // Auction List View
            return ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _buildCarouselSection(controller, scrollController),
                _buildFilterSection(controller),
                _buildAuctionListSection(controller, scrollController),
                SizedBox(height: 30.h),
                _buildYouTubePlayerSection(controller, context),
                // Always show content below - it should be scrollable
                _buildSectionData(controller),
                const FooterBarMobile(),
              ],
            );
          } else {
            // Assets View
            return ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _buildCarouselSection(controller, scrollController),
                _buildSearchBar(controller),
                _buildCategoryStrip(controller),
                Container(
                  width: double.infinity,
                  height: 1.h,
                  color: colorBlack26,
                ),
                SizedBox(height: 15.h),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Assets',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: black131313,
                        ),
                      ),
                      Obx(() => Text(
                            '${controller.assetsData.length} items',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                            ),
                          )),
                    ],
                  ),
                ),
                SizedBox(height: 15.h),
                Obx(() {
                  if (controller.isLoading.value) {
                    return Container(
                      height: 200.h,
                      width: double.infinity,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: const CircularProgressIndicator(),
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              'Loading assets...',
                              style: TextStyle(
                                  fontSize: 14.sp, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return _buildAssetsGridView(controller);
                  }
                }),
                SizedBox(height: 30.h),
                _buildYouTubePlayerSection(controller, context),
                // Always show content below - it should be scrollable
                _buildSectionData(controller),
                const FooterBarMobile(),
              ],
            );
          }
        }),
      ),
    );
  }

  Widget _buildCarouselSection(
      AuctionControllerV1 controller, ScrollController? scrollController) {
    // Create a CarouselController for programmatic control

    return Container(
      color: backgroundColor,
      child: Column(
        children: [
          // Loading indicator for carousel
          Obx(() {
            try {
              if (controller.isCarouselLoading.value) {
                return Container(
                  height: 500.h,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(black131313),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Loading carousel...',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Carousel Slider
              return Column(
                children: [
                  Obx(() => SizedBox(
                        height:
                            500.h, // Adjusted height to match carousel options
                        child: CarouselSlider.builder(
                          key: ValueKey(
                              'carousel_${controller.currentCarouselIndex.value}'), // Force rebuild when index changes
                          itemCount: controller.carouselItems.isNotEmpty
                              ? controller.carouselItems.length
                              : 1,
                          itemBuilder: (context, index, realIndex) {
                            // Handle empty carousel items
                            if (controller.carouselItems.isEmpty) {
                              return Container(
                                height: 300.h,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.image_not_supported,
                                          size: 48, color: Colors.grey[400]),
                                      SizedBox(height: 16.h),
                                      Text(
                                        'No carousel items available',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            final item = controller.getCarouselItem(index);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Image Section
                                Container(
                                  color: Colors.white,
                                  margin: EdgeInsets.symmetric(horizontal: 8.w),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: 350
                                              .h, // Reduced to leave space for text and button
                                          child: Row(
                                            children: [
                                              Flexible(
                                                flex: 1,
                                                child: Container(
                                                  margin: EdgeInsets.only(
                                                      right: 4.w),
                                                  child: CachedNetworkImage(
                                                    memCacheHeight: 300,
                                                    imageUrl: item[
                                                            'imageUrl'] ??
                                                        'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&h=300&fit=crop',
                                                    width: double.infinity,
                                                    height: 300
                                                        .h, // Adjusted image height
                                                    fit: BoxFit.cover,
                                                    placeholder:
                                                        (context, url) =>
                                                            Container(
                                                      width: double.infinity,
                                                      height: 300.h,
                                                      color: Colors.grey[200],
                                                      child: Center(
                                                        child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                              valueColor:
                                                                  AlwaysStoppedAnimation<
                                                                          Color>(
                                                                      black131313),
                                                            ),
                                                            SizedBox(
                                                                height: 8.h),
                                                            Text(
                                                              'Loading...',
                                                              style: TextStyle(
                                                                fontSize: 12.sp,
                                                                color: Colors
                                                                    .grey[600],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    errorWidget:
                                                        (context, url, error) {
                                                      debugPrint(
                                                          "Image load error: $error for URL: $url");
                                                      return Container(
                                                        width: double.infinity,
                                                        height: 300.h,
                                                        color: Colors.grey[200],
                                                        child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .error_outline,
                                                              size: 40.sp,
                                                              color: Colors
                                                                  .grey[400],
                                                            ),
                                                            SizedBox(
                                                                height: 8.h),
                                                            Text(
                                                              'Image failed to load',
                                                              style: TextStyle(
                                                                fontSize: 12.sp,
                                                                color: Colors
                                                                    .grey[500],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                              Flexible(
                                                flex: 1,
                                                child: Container(
                                                  margin: EdgeInsets.only(
                                                      left: 4.w),
                                                  child: CachedNetworkImage(
                                                    memCacheHeight: 300,
                                                    imageUrl: item[
                                                            'imageUrl1'] ??
                                                        'https://images.unsplash.com/photo-1547996160-81dfa63595aa?w=400&h=300&fit=crop',
                                                    width: double.infinity,
                                                    height: 300
                                                        .h, // Adjusted image height
                                                    fit: BoxFit.cover,
                                                    placeholder:
                                                        (context, url) =>
                                                            Container(
                                                      width: double.infinity,
                                                      height: 300.h,
                                                      color: Colors.grey[200],
                                                      child: Center(
                                                        child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                              valueColor:
                                                                  AlwaysStoppedAnimation<
                                                                          Color>(
                                                                      black131313),
                                                            ),
                                                            SizedBox(
                                                                height: 8.h),
                                                            Text(
                                                              'Loading...',
                                                              style: TextStyle(
                                                                fontSize: 12.sp,
                                                                color: Colors
                                                                    .grey[600],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    errorWidget:
                                                        (context, url, error) {
                                                      debugPrint(
                                                          "Image load error: $error for URL: $url");
                                                      return Container(
                                                        width: double.infinity,
                                                        height: 300.h,
                                                        color: Colors.grey[200],
                                                        child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .error_outline,
                                                              size: 40.sp,
                                                              color: Colors
                                                                  .grey[400],
                                                            ),
                                                            SizedBox(
                                                                height: 8.h),
                                                            Text(
                                                              'Image failed to load',
                                                              style: TextStyle(
                                                                fontSize: 12.sp,
                                                                color: Colors
                                                                    .grey[500],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // Text Content
                                SizedBox(
                                    height: 15.h), // Further reduced spacing
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Text(
                                    item['heading'] ?? "No Heading",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16, // Further reduced font size
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(
                                    height: 15.h), // Further reduced spacing
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Text(
                                    item['text'] ?? "",
                                    style: const TextStyle(
                                        fontSize:
                                            12), // Further reduced font size
                                  ),
                                ),
                                // Button
                                SizedBox(
                                    height: 8.h), // Further reduced spacing
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 8.0, right: 8.0),
                                  child: CustomAppButton(
                                    text: item['buttonText'] ?? "Learn More",
                                    color: black131313,
                                    textColor: backgroundColor,
                                    buttonTapped: () {
                                      _handleButtonTap(
                                          item['auctionRegistrationUrl'] ?? '');
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                          options: CarouselOptions(
                            height: 500
                                .h, // Adjusted height to show text and button
                            autoPlay: true,
                            autoPlayInterval: const Duration(seconds: 3),
                            viewportFraction: 1.0,
                            initialPage: controller.currentCarouselIndex.value,
                            onPageChanged: (index, reason) {
                              controller.updateCurrentCarouselIndex(index);
                            },
                          ),
                        ),
                      )),
                  // Navigation Controls
                  verSpace(5.h), // Significantly reduced spacing
                  Padding(
                    padding: EdgeInsets.only(left: 16.w, right: 16.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (controller.carouselItems.isNotEmpty) {
                              int newIndex =
                                  controller.currentCarouselIndex.value - 1;
                              if (newIndex < 0) {
                                newIndex = controller.carouselItems.length - 1;
                              }
                              controller.currentCarouselIndex.value = newIndex;
                              controller.update();
                            }
                          },
                          child: Icon(
                            Icons.arrow_back,
                            color: black131313,
                            size: 20,
                          ),
                        ),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "${controller.currentCarouselIndex.value + 1} / ${controller.carouselItems.length}",
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 12, // Reduced font size
                              ),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (controller.carouselItems.isNotEmpty) {
                              int newIndex =
                                  controller.currentCarouselIndex.value + 1;
                              if (newIndex >= controller.carouselItems.length) {
                                newIndex = 0;
                              }
                              controller.currentCarouselIndex.value = newIndex;
                              controller.update();
                            }
                          },
                          child: Icon(
                            Icons.arrow_forward_outlined,
                            color: black131313,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Auction Title
                  verSpace(25.h), // Significantly reduced spacing
                  getCustomText(
                    "Auction",
                    35.sp, // Further reduced font size
                    black131313,
                    weight: FontWeight.w600,
                  ),
                  verSpace(25.h), // Significantly reduced spacing
                ],
              );
            } catch (e) {
              // Return fallback UI if carousel fails
              return Container(
                height: 300.h,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 48, color: Colors.grey[400]),
                      SizedBox(height: 16.h),
                      Text(
                        'Unable to load carousel',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          }),
        ],
      ),
    );
  }

  Widget _buildSearchBar(AuctionControllerV1 controller) {
    return Column(
      children: [
        Container(
          height: 45.h,
          width: double.infinity.w,
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(color: colorBlack26),
          ),
          child: Padding(
            padding: EdgeInsets.only(left: 10.0.w, right: 20.0.w),
            child: Row(
              children: [
                const Spacer(),
                Obx(() => controller.isSearching.value
                    ? Expanded(
                        child: Container(
                          height: 35.h,
                          child: TextField(
                            controller: controller.searchController,
                            autofocus: true,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) {
                              controller.isSearching.value = false;
                              controller.performSearchWithDebounce(
                                  controller.searchController.text);
                            },
                            onChanged: (value) {
                              if (value.isEmpty) {
                                controller.clearSearchEnhanced();
                              } else {
                                controller.performSearchWithDebounce(value);
                              }
                            },
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8.w, vertical: 4.h),
                              isDense: true,
                              hintText: 'Search auctions...',
                              hintStyle: TextStyle(fontSize: 13.sp),
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (controller
                                      .searchController.text.isNotEmpty)
                                    IconButton(
                                      icon: Icon(Icons.clear, size: 16.sp),
                                      onPressed: () {
                                        controller.clearSearchEnhanced();
                                        controller.isSearching.value = false;
                                      },
                                    ),
                                  IconButton(
                                    icon: Icon(Icons.search, size: 16.sp),
                                    onPressed: () {
                                      controller.performSearchWithDebounce(
                                          controller.searchController.text);
                                    },
                                  ),
                                ],
                              ),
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
                        ),
                      )
                    : const SizedBox()),
                Obx(() => !controller.isSearching.value
                    ? GestureDetector(
                        onTap: () {
                          controller.isSearching.value = true;
                        },
                        child: getAssetImage(AppImages.search, 19.w, 19.h,
                            color: darkGray),
                      )
                    : const SizedBox()),
                horSpace(20.w),
                Builder(builder: (ctx) {
                  return InkWell(
                    onTap: () {
                      _showAssetFilterSheet(ctx, controller);
                    },
                    child: getAssetImage(
                      AppImages.icon,
                      27.w,
                      20.h,
                      color: darkGray,
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        // Obx(() {
        //   if (controller.isSearchActive.value &&
        //       controller.searchResultCount.value > 0) {
        //     return Row(
        //       children: [
        //         SizedBox(width: 2.5.w),
        //         Expanded(
        //           child: Container(
        //             padding:
        //                 EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        //             color: Colors.blue.withOpacity(0.1),
        //             child: Row(
        //               children: [
        //                 Icon(Icons.search, size: 16.sp, color: Colors.blue),
        //                 SizedBox(width: 8.w),
        //                 Text(
        //                   'Found ${controller.searchResultCount.value} results for "${controller.lastSearchQuery.value}"',
        //                   style: TextStyle(
        //                     fontSize: 12.sp,
        //                     color: Colors.blue,
        //                     fontWeight: FontWeight.w500,
        //                   ),
        //                 ),
        //                 Spacer(),
        //                 TextButton(
        //                   onPressed: () {
        //                     controller.clearSearchEnhanced();
        //                   },
        //                   child: Text(
        //                     'Clear',
        //                     style: TextStyle(
        //                       fontSize: 12.sp,
        //                       color: Colors.blue,
        //                     ),
        //                   ),
        //                 ),
        //               ],
        //             ),
        //           ),
        //         ),
        //         SizedBox(width: 2.5.w),
        //       ],
        //     );
        //   }
        //   return const SizedBox();
        // }),
      ],
    );
  }

  Widget _buildFilterSection(AuctionControllerV1 controller) {
    return Container(
      padding: EdgeInsets.all(16.0.w),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(
                  controller.auctionList.length,
                  (index) {
                    return GestureDetector(
                      onTap: () {
                        controller.selectedAuction.value = index;
                        String newTab = index == 0 ? 'calendar' : 'result';
                        controller.switchTab(newTab);
                      },
                      child: Row(
                        children: [
                          Column(
                            children: [
                              getCustomText(
                                controller.auctionList[index],
                                18.sp,
                                controller.selectedAuction.value == index
                                    ? black131313
                                    : taupeGray,
                              ),
                              Container(
                                color: controller.selectedAuction.value == index
                                    ? Colors.black
                                    : Colors.transparent,
                                width: 70.h,
                                height: 2.h,
                              ),
                            ],
                          ),
                          index == 0
                              ? GestureDetector(
                                  onTap: () {
                                    controller.selectedAuction.value = 0;
                                    controller.isCalendarDropdownOpen.value =
                                        !controller
                                            .isCalendarDropdownOpen.value;
                                    controller.isResultDropdownOpen.value =
                                        false;
                                    controller.switchTab('calendar');
                                  },
                                  child: Obx(() => Icon(
                                        controller.isCalendarDropdownOpen.value
                                            ? Icons.keyboard_arrow_down
                                            : Icons.keyboard_arrow_up,
                                      )),
                                )
                              : GestureDetector(
                                  onTap: () {
                                    controller.selectedAuction.value = 1;
                                    controller.isResultDropdownOpen.value =
                                        !controller.isResultDropdownOpen.value;
                                    controller.isCalendarDropdownOpen.value =
                                        false;
                                    controller.switchTab('result');
                                  },
                                  child: Obx(() => Icon(
                                        controller.isResultDropdownOpen.value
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
              GestureDetector(
                onTap: () {
                  controller.clearAllFilters();
                },
                child: Container(
                  height: 30.0,
                  padding: EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(2.r),
                    border: Border.all(color: black131313),
                  ),
                  child: Center(
                    child: Text(
                      StringFile.clearAll,
                      style: TextStyle(
                        color: black131313,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'NeueHaasDisplayRoman',
                        letterSpacing: 0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Obx(() {
            if (!controller.isCalendarDropdownOpen.value &&
                !controller.isResultDropdownOpen.value) {
              return const SizedBox();
            }

            bool isCalendarTab = controller.selectedTab.value == 'calendar';

            List<String> monthItems = [
              'All',
              ...controller.getFilteredMonths(
                  isCalendarTab,
                  isCalendarTab
                      ? controller.selectedValueOfYearCalendar.value
                      : controller.selectedValueOfYearResult.value)
            ];
            List<String> yearItems = [
              'All',
              ...controller.getFilteredYears(isCalendarTab)
            ];

            return Container(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      color: colorBlack26,
                      width: double.infinity.w,
                      height: 1.h),
                  verSpace(15.h),
                  CustomDropdown(
                    label: 'MONTH',
                    selectedValue: isCalendarTab
                        ? controller.selectedValueOfMonthCalendar.value
                        : controller.selectedValueOfMonthResult.value,
                    items: monthItems,
                    openDropdown: controller.openDropdown.value,
                    onToggle: controller.handleToggle,
                    onChanged: (String? newValue) {
                      controller.updateMonthSelection(newValue, isCalendarTab);
                    },
                    isItemDisabled: (String item) => controller.isMonthDisabled(
                        item,
                        isCalendarTab,
                        isCalendarTab
                            ? controller.selectedValueOfYearCalendar.value
                            : controller.selectedValueOfYearResult.value),
                  ),
                  verSpace(15.h),
                  CustomDropdown(
                    label: 'YEAR',
                    selectedValue: isCalendarTab
                        ? controller.selectedValueOfYearCalendar.value
                        : controller.selectedValueOfYearResult.value,
                    items: yearItems,
                    openDropdown: controller.openDropdown.value,
                    onToggle: controller.handleToggle,
                    onChanged: (String? newValue) {
                      controller.updateYearSelection(newValue, isCalendarTab);
                    },
                    isItemDisabled: (String item) =>
                        controller.isYearDisabled(item, isCalendarTab),
                  ),
                  verSpace(15.h),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAuctionListSection(
      AuctionControllerV1 controller, ScrollController? scrollController) {
    if (controller.isLoading.value) {
      return SizedBox(
        width: double.infinity.w,
        height: 250.h,
        child: Center(
          child: SizedBox(
            height: 20.h,
            width: 20.w,
            child: const CircularProgressIndicator(),
          ),
        ),
      );
    }
    // Use any available data for display
    final List<Map<String, dynamic>> displayData =
        controller.filteredAuctionsForDisplay.isNotEmpty
            ? controller.filteredAuctionsForDisplay
            : controller.auctionsCatalogueList.isNotEmpty
                ? controller.auctionsCatalogueList
                : controller.auctions.isNotEmpty
                    ? controller.auctions
                    : <Map<String, dynamic>>[];

    if (displayData.isEmpty) {
      return SizedBox(
        height: 200.h,
        width: double.infinity.w,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'No auctions found',
                style: TextStyle(fontSize: 16.sp, color: Colors.black),
              ),
              SizedBox(height: 10.h),
              Text(
                'Please try adjusting your filters',
                style: TextStyle(fontSize: 12.sp, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo.metrics.pixels >=
            scrollInfo.metrics.maxScrollExtent - 100) {
          if (controller.hasMoreData.value &&
              !controller.isLoading.value &&
              !controller.isAuctionListLoading.value) {
            controller.loadMoreAuctions();
          }
        }
        return false;
      },
      child: Column(
        children: [
          ...displayData.map((auction) {
            return _buildAuctionItem(auction, controller, scrollController);
          }).toList(),
          if (controller.hasMoreData.value &&
              (controller.isLoading.value ||
                  controller.isAuctionListLoading.value))
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Center(
                child: Column(
                  children: [
                    SizedBox(
                      height: 20.h,
                      width: 20.w,
                      child: const CircularProgressIndicator(),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Loading more auctions...',
                      style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  String _calculateAuctionStatus(Map<String, dynamic> auction) {
    try {
      DateTime now = DateTime.now();
      DateTime? startDate = auction['auctionStartDate'] != null
          ? DateTime.parse(auction['auctionStartDate'])
          : null;
      DateTime? endDate = auction['auctionEndDate'] != null
          ? DateTime.parse(auction['auctionEndDate'])
          : null;

      if (startDate != null && endDate != null) {
        if (startDate.isBefore(now) && endDate.isAfter(now)) {
          return 'Live';
        } else if (startDate.isAfter(now)) {
          return 'Upcoming';
        } else if (endDate.isBefore(now)) {
          return 'Past';
        }
      }

      return auction['status'] ?? 'Upcoming';
    } catch (e) {
      return auction['status'] ?? 'Upcoming';
    }
  }

  Widget _buildAuctionItem(Map<String, dynamic> auction,
      AuctionControllerV1 controller, ScrollController? scrollController) {
    var id = auction['id'] ?? 0;
    var title = auction['title'] ?? 'No Title';
    var description = auction['description'] ?? 'No Description';
    var auctionId = auction['auctionId'] ?? 'No ID';
    var location = auction['location'] ?? 'No Location';
    var imageUrl = auction['imageUrl'] ?? '';
    var clickable = auction['clickable'] ?? true;

    String auctionStartDate = 'N/A', auctionEndDate = 'N/A';
    try {
      if (auction['auctionStartDate'] != null) {
        DateTime startDateTime =
            DateTime.parse(auction['auctionStartDate'].toString());
        auctionStartDate = DateFormat('dd MMM').format(startDateTime);
      }
      if (auction['auctionEndDate'] != null) {
        DateTime endDateTime =
            DateTime.parse(auction['auctionEndDate'].toString());
        auctionEndDate = DateFormat('dd MMM yyyy').format(endDateTime);
      }
    } catch (e) {
      // Date parsing failed, using default values
    }

    var processedImageUrl = getImagePath(imageUrl);
    String finalImageUrl = processedImageUrl.isNotEmpty
        ? processedImageUrl
        : 'https://via.placeholder.com/300x200';

    var status = _calculateAuctionStatus(auction);

    return AnimatedContainer(
      key: ValueKey(id),
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: clickable
              ? () {
                  _handleAuctionTap(auction, controller, scrollController);
                }
              : null,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Section with Status and Auction ID
                Stack(
                  children: [
                    Container(
                      height: 400.h,
                      width: double.infinity,
                      padding: EdgeInsets.only(top: 50.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16.r),
                          topRight: Radius.circular(16.r),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16.r),
                          topRight: Radius.circular(16.r),
                        ),
                        child: Hero(
                          tag: 'auction_image_$id',
                          child: CachedNetworkImage(
                            imageUrl: finalImageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[200],
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.grey[400]!),
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[200],
                              child: Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 40.sp,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    AnimatedPositioned(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      top: 12.h,
                      left: 12.w,
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: _getStatusBackgroundColor(status),
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(status),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    AnimatedPositioned(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      top: 12.h,
                      right: 12.w,
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          auctionId,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                AnimatedContainer(
                  duration: Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      AnimatedContainer(
                        duration: Duration(milliseconds: 350),
                        child: Text(
                          description,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      AnimatedContainer(
                        duration: Duration(milliseconds: 400),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 16.sp,
                              color: Colors.grey[600],
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              '$auctionStartDate - $auctionEndDate',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8.h),
                      AnimatedContainer(
                        duration: Duration(milliseconds: 450),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 16.sp,
                              color: Colors.grey[600],
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                location,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      AnimatedContainer(
                        duration: Duration(milliseconds: 500),
                        curve: Curves.elasticOut,
                        width: double.infinity,
                        height: 44.h,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8.r),
                            onTap: clickable
                                ? () {
                                    _handleViewCatalogue(
                                        auction, controller, scrollController);
                                  }
                                : null,
                            child: Center(
                              child: Text(
                                status == 'Past'
                                    ? 'View Results'
                                    : 'View Catalogue',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssetsGridView(AuctionControllerV1 controller) {
    return Obx(() {
      if (controller.isAssetsLoading.value) {
        return Container(
          height: 400.h,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(black131313),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Loading assets...',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
      }

      final bool useFiltered = controller.isAssetFilterActive.value;
      final RxList<Map<String, dynamic>> rxSource =
          useFiltered ? controller.filteredAssetsData : controller.assetsData;
      final int itemCount = rxSource.length;

      return Container(
        color: backgroundColor,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: itemCount == 0
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 50.sp,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'No assets found',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Assets will appear here once loaded',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[500],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () {
                        controller.getAuctionCatalogueDataById(
                          id: controller.catalogueAuctionListId.value,
                          categoryId: controller.selectedCategoryId.value,
                          searchBrand: controller.getSearchText(),
                          fromTap: true,
                        );
                      },
                      child: const Text('Retry Loading'),
                    ),
                  ],
                ),
              )
            : Obx(() {
                return Column(
                  children: [
                    GridView.builder(
                      cacheExtent: 300,
                      addAutomaticKeepAlives: false,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10.h,
                        crossAxisSpacing: 10.w,
                        // childAspectRatio: 0.40,
                        childAspectRatio: 0.38,
                      ),
                      itemCount: controller.getDisplayAssets().length,
                      itemBuilder: (context, index) {
                        final displayAssets = controller.getDisplayAssets();
                        final asset = displayAssets[index];
                        return _buildAssetCard(asset, controller,index);
                      },
                    ),
                    if (itemCount > 10) ...[
                      SizedBox(height: 20.h),
                      if (!controller.showAllAssets.value) ...[
                        SizedBox(
                          width: double.infinity,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                side: const BorderSide(
                                    color: Colors.black, width: 1),
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              onPressed: () {
                                controller.displayAllAssets();
                              },
                              child: Text(
                                'Show All',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                      ],
                      if (controller.hasMoreAssetsToLoad &&
                          !controller.showAllAssets.value) ...[
                        SizedBox(
                          width: double.infinity,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              onPressed: () {
                                controller.loadMoreAssets();
                              },
                              child: Text(
                                'Load More',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ],
                  ],
                );
              }),
      );
    });
  }

  void _showAssetFilterSheet(
      BuildContext context, AuctionControllerV1 controller) {
    controller.computeAssetFilterMetadata();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r))),
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          expand: false,
          builder: (ctx, scroll) {
            return Obx(() {
              final List<String> brands =
                  (controller.brands.cast<String>()).isNotEmpty
                      ? controller.brands.cast<String>()
                      : controller.assetBrandOptions;
              final selected = controller.selectedAssetBrands;

              return Container(
                color: backgroundColor,
                padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
                child: ListView(
                  controller: scroll,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Filter Assets',
                            style: TextStyle(
                                fontSize: 18.sp, fontWeight: FontWeight.w700)),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Text('Brands',
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.w700)),
                    SizedBox(height: 12.h),
                    BrandSearchDropdownV1(
                      brands: brands,
                      initial: selected.isEmpty ? null : selected.first,
                      id: 'assets-brand-filter',
                      onSelected: (val) {
                        controller.selectedAssetBrands.clear();
                        if (val != null && val.isNotEmpty) {
                          controller.selectedAssetBrands.add(val);
                        }
                      },
                    ),
                    SizedBox(height: 24.h),
                    SizedBox(height: 16.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: black131313,
                            side: BorderSide(color: black131313),
                          ),
                          onPressed: () {
                            controller.clearAssetFilters();
                            Navigator.pop(ctx);
                          },
                          child: const Text('Reset'),
                        ),
                        SizedBox(width: 12.w),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            final dropdownCtrl =
                                BrandSearchDropdownControllerV1.ensure();
                            final text = dropdownCtrl
                                .textControllerOf('assets-brand-filter')
                                .text
                                .trim();

                            controller.selectedAssetBrands.clear();
                            if (text.isNotEmpty) {
                              controller.selectedAssetBrands.add(text);
                            }

                            controller.applyAssetFilters();

                            Navigator.pop(ctx);
                          },
                          child: const Text('Apply Filter'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            });
          },
        );
      },
    );
  }

  Widget _buildCategoryStrip(AuctionControllerV1 controller) {
    return Container(
      color: backgroundColor,
      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 5.h, top: 10.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: List.generate(
            controller.auctionList1.length,
            (index) => InkWell(
              onTap: () async {

                if (controller.isAssetsLoading.value) {
                  return;
                }
                
                controller.selectedValue.value = index;
                controller.isActive.value = true;
                
                if (controller.idList != null &&
                    controller.idList!.length > index) {
                  controller.selectedCategoryId.value =
                      controller.idList![index];
                  controller.selectedCategoryIdContoller.value =
                      controller.idList![index];
                } else {
                  controller.selectedCategoryId.value = '';
                  controller.selectedCategoryIdContoller.value = '';
                }

                if (controller.catalogueAuctionListId.value > 0) {
                  if (controller.categoryList.isEmpty && index > 0) {
                    try {
                      await controller.getCategoryListDataOptimized();
                      controller.populateIdList();

                      if (controller.idList != null &&
                          controller.idList!.length > index) {
                        controller.selectedCategoryId.value =
                            controller.idList![index];
                        controller.selectedCategoryIdContoller.value =
                            controller.idList![index];
                      }
                    } catch (e) {
                      // Continue with default values if category loading fails
                    }
                  }

                  controller.isAssetsLoading.value = true;
                  controller.isShowAll.value = false;
                  controller.currentPage.value = 1;
                  controller.resetAssetPagination();
                  try {
                    await controller.getAuctionCatalogueDataById(
                      id: controller.catalogueAuctionListId.value,
                      categoryId: controller.selectedCategoryId.value,
                      // searchBrand: controller.getSearchText(),
                      searchBrand: controller.searchController.text,
                      fromTap: true,
                    );
                  } catch (e) {
                    controller.isAssetsLoading.value = false;
                  }
                } else {
                  Get.snackbar(
                    'Error',
                    'No auction selected. Please select an auction first.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                  );
                }
                controller.getAuctionAllCountsCall(controller.getSearchText());
              },
              child: Padding(
                padding: EdgeInsets.only(
                    right: (index == controller.auctionList1.length - 1)
                        ? 16.0.w
                        : 40.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 10.h),
                    getCustomText(
                      controller.auctionList1[index],
                      18.sp,
                      controller.selectedValue.value == index
                          ? black131313
                          : taupeGray,
                    ),
                    Container(
                      color: controller.selectedValue.value == index
                          ? Colors.black
                          : Colors.transparent,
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
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssetCard(
      Map<String, dynamic> asset, AuctionControllerV1 controller, int index) {
    var lotNumber = asset['lotNumber'] ?? '';
    var assetEdition = asset['assetEdition'] as Map<String, dynamic>?;
    var assetsData = assetEdition?['assetsData'] as Map<String, dynamic>?;
    var name = (assetsData?['name'] ?? asset['title'] ?? asset['name'] ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    var year = assetsData?['year'] ?? asset['year'];
    var refNo = assetsData?['refNo'] ?? asset['refNo'];
    var refName = assetsData?['refName'] ??
        asset['location'] ??
        asset['refName'] ??
        'No Location';
    var minPrice = asset['minPrice'];
    var maxPrice = asset['maxPrice'];
    var endTime = asset['endTime'] ?? asset['auctionEndDate'];
    var status = asset['status'] ?? 'Unknown';
    var currentBidData = asset['currentBidData'] as Map<String, dynamic>?;
    var bidAmountOrignal = asset['bidAmount'];
    String auctionEndDate;
    if (endTime != null &&
        endTime.toString() != "null" &&
        endTime.toString().isNotEmpty) {
      auctionEndDate =
          DateFormat('dd/MM/yyyy').format(DateTime.parse(endTime.toString()));
    } else {
      auctionEndDate = "null";
    }
    //  formatBidAmount( asset[index].currentBidData?.bidAmount ?? '')
    double calculateAverage(String? bidAmount, String? upperLimit) {
      double bid = double.tryParse(bidAmount ?? '0.0') ?? 0.0;
      return bid + ((bid * 6) / 100);
    }

    String bidAmount = currentBidData?['bidAmount'] ??
        asset['totalSale'] ??
        asset['bidAmount'] ??
        '0';
    String upperLimit =
        "${currentBidData?['upperLimit'] ?? asset['upperLimit'] ?? '0'}";
    double average = calculateAverage(bidAmount, upperLimit);

    var thumbnailUrl = assetsData?['thumbnailUrl'] ??
        assetsData?['mainAssetUrl'] ??
        asset['imageUrl'] ??
        asset['thumbnailUrl'] ??
        asset['mainAssetUrl'] ??
        '';
    var imageUrl = getImagePath(thumbnailUrl);
    String finalImageUrl =
        imageUrl.isNotEmpty ? imageUrl : 'https://via.placeholder.com/300x200';

    String getReserveStatus() {
      String? reservePrice = asset['reservePrice'];
      String? bidAmount = currentBidData?['bidAmount'] ??
          asset['totalSale'] ??
          asset['bidAmount'];

      if (reservePrice == null) {
        return '';
      }
      if (bidAmount == null) {
        return 'Reserve Not Met';
      }
      if (currentBidData == null) {
        return '';
      }

      if (reservePrice != null) {
        reservePrice = reservePrice.trim().replaceAll(RegExp(r'[^\d]'), '');
        bidAmount = bidAmount.trim().replaceAll(RegExp(r'[^\d]'), '');
        int reservePriceValue = int.tryParse(reservePrice) ?? 0;
        int bidAmountValue = int.tryParse(bidAmount) ?? 0;
        if (bidAmountValue >= reservePriceValue) {
          return 'Reserve Met';
        } else {
          return 'Reserve Not Met';
        }
      }
      return '';
    }

    return InkWell(
      onTap: () {
        // Navigate to the new product page v1 when asset card is tapped
        var id = asset['id'] ?? '';
        var assetId = asset['assetEdition']?['assetsData']?['id'] ?? '';
        var endTime = asset['endTime'] ?? '';
        var auctionId = asset['auctionId'] ?? '';
        var lotNumber = asset['lotNumber'] ?? '';
        var status = asset['status'] ?? '';


        Get.to(
          () => ProductPageMobileRegisterScreenV1(
            key: UniqueKey(),
           /* id: id.toString(),
            assetId: assetId.toString(),
            endTime: endTime.toString(),
            auctionId: auctionId.toString(),
            currentLotNumber: lotNumber.toString(),
            status: status.toString(),*/
          ),
            arguments: {
              "refNo": refNo,
              "endTime": endTime,
              "id": id,
              "assetId": assetId,
              "auctionId": auctionId,
              "currentLotNumber":  lotNumber.toString(),
              "status": status,
              "cardIndex":index,
            }
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            child: Row(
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
                // Expanded(
                //   flex: 2, // Adjust flex as needed
                //   child: AuctionFavoriteV1(
                //     assetId:  asset['assetEdition']?['assetsData']?['id'] ?? '',
                //     index: index,
                //   ),
                // ),
                 const Spacer(),
                AuctionFavorite(
                  index: index,
                  assetId: asset['assetEdition']?['assetsData']?['id'],
                ),
              ],
            ),
          ),
          verSpace(5.h),
          Container(
            height: 180.h, 
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: CachedNetworkImage(
                imageUrl: finalImageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.grey[400]!),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 30.sp,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              ),
            ),
          ),
          verSpace(2.h),
          Padding(
            padding: EdgeInsets.all(8.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                getCustomText(
                  name,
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
              //  asset[index].currentBidData != null ? Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       getCustomText(
              //         (status == "expired" || status == "ended") ? "Realised : " : StringFile.currentBid,
              //          13.sp,
              //         black131313,
              //       ),
              //       getCustomText(
              //         (status == "expired" || status == "ended" ) 
              //           ? ((getReserveStatus() == 'Reserve Not Met')
              //               ? "Pass" 
              //               : formatBidAmount('$average'))
              //           : formatBidAmount( asset[index].currentBidData ?? ''),
              //         13.sp,
              //         black131313,
              //         weight: FontWeight.w600,
              //         overflow: TextOverflow.ellipsis,
              //         maxLines: 1,
              //       ),
              //     ],
              //   ) : (status == "expired" || status == "ended" ) && getReserveStatus() == 'Reserve Not Met' ? Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       getCustomText(
              //         "Realised : ",
              //          13.sp,
              //         black131313,
              //       ),
              //       getCustomText(
              //         "Pass",
              //         13.sp,
              //         black131313,
              //         weight: FontWeight.w600,
              //         overflow: TextOverflow.ellipsis,
              //         maxLines: 1,
              //       ),
              //     ],
              //   ) : 
                
                Column(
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
                currentBidData != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          getCustomText(
                            (status == "expired" || status == "ended")
                                ? "Realised : "
                                : StringFile.currentBid,
                            13.sp,
                            black131313,
                          ),
                          getCustomText(
                            (status == "expired" || status == "ended")
                                ? ((getReserveStatus() == 'Reserve Not Met')
                                    ? "Pass"
                                    : formatBidAmount('$average'))
                                : formatBidAmount(
                                    currentBidData?['bidAmount'] ?? ''),
                            13.sp,
                            black131313,
                            weight: FontWeight.w600,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ],
                      )
                    : (status == "expired" || status == "ended") &&
                            getReserveStatus() == 'Reserve Not Met'
                        ? Column(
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
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              getCustomText(
                                StringFile.startingBid,
                                13.sp,
                                black131313,
                              ),
                              getCustomText(
                                formatBidAmount(bidAmountOrignal),
                                13.sp,
                                black131313,
                                weight: FontWeight.w600,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                verSpace(2.h),
                getCustomText(
                  (status == "expired" || status == "ended")
                      ? 'Closed: $auctionEndDate'
                      : 'Ending: $auctionEndDate',
                  14.sp,
                  black131313,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ),
        ),
      );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'live':
        return Colors.green; // Green text for Live status
      case 'upcoming':
        return Colors.orange;
      case 'past':
        return Colors.black; // Black text for Past status
      case 'confirmed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'active':
        return Colors.red;
      case 'inactive':
        return Colors.grey;
      default:
        return taupeGray;
    }
  }

  Color _getStatusBackgroundColor(String status) {
    switch (status.toLowerCase()) {
      case 'live':
        return Colors.green
            .withValues(alpha: 0.1); // Very light green background
      case 'upcoming':
        return Colors.orange.withValues(alpha: 0.1);
      case 'past':
        return Colors.grey.withValues(alpha: 0.1); // Very light grey background
      case 'confirmed':
        return Colors.blue.withValues(alpha: 0.1);
      case 'completed':
        return Colors.green.withValues(alpha: 0.1);
      case 'active':
        return Colors.red.withValues(alpha: 0.1);
      case 'inactive':
        return Colors.grey.withValues(alpha: 0.1);
      default:
        return Colors.grey.withValues(alpha: 0.1);
    }
  }

  void _handleAuctionTap(Map<String, dynamic> auction,
      AuctionControllerV1 controller, ScrollController? scrollController) {
    var id = auction['id'] ?? 0;

    controller.catalogueAuctionListId.value = id;
    controller.showCatalogueAuctionWidget.value = false;
    controller.isLoading.value = true;

    if (scrollController != null && scrollController.hasClients) {
      scrollController.jumpTo(0);
    }

    controller
        .getAuctionCatalogueDataById(
      id: controller.catalogueAuctionListId.value,
      categoryId: controller.selectedCategoryId.value,
      searchBrand: controller.getSearchText(),
      fromTap: true,
      showAll: true,
    )
        .then((_) {
      controller.isLoading.value = false;
    }).catchError((error) {
      controller.isLoading.value = false;
      Get.snackbar('Error', 'Failed to load auction details',
          snackPosition: SnackPosition.BOTTOM);
    });
  }

  Future<void> _handleButtonTap(String auctionRegistrationUrl) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    String? token = preferences.getString("token");

    Uri uri = Uri.parse(auctionRegistrationUrl);
    String queryParameters = uri.query;
    String auctionId = uri.queryParameters['auctionId'] ?? "";
    List<String> parts = queryParameters.split('=');
    String keyParameter = parts[0];
    Get.toNamed(Pages.routeLoginPage);
    // if (token == null || token.isEmpty || userID.isEmpty) {
    //   Get.toNamed(Pages.routeLoginPage);
    // } else if (auctionRegistrationUrl.isEmpty) {
    //   Get.toNamed(Pages.routeAuction);
    // } else if (keyParameter != "auctionId") {
    //   Get.toNamed(Pages.routeAuction);
    // } else {
    //   Get.toNamed(
    //     Pages.routeProductPageRegisterFormV1,
    //     arguments: {
    //       'auctionId': auctionId,
    //       'determineButtonTextCallback': _determineButtonText,
    //     },
    //   );
    // }
  }

  Future<void> _determineButtonText() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userID = preferences.getString("UserID") ?? '';
    String? token = preferences.getString("token");
    
    // This callback will be executed after successful registration
    // The V1 product screen will handle updating the button text based on registration status
    printMyLog('Button text callback executed after registration');
  }

  void _handleViewCatalogue(Map<String, dynamic> auction,
      AuctionControllerV1 controller, ScrollController? scrollController) {
    var id = auction['id'] ?? 0;

    controller.catalogueAuctionListId.value = id;
    controller.showCatalogueAuctionWidget.value = false;
    controller.isLoading.value = true;

    if (scrollController != null && scrollController.hasClients) {
      scrollController.jumpTo(0);
    }

    controller
        .getAuctionCatalogueDataById(
      id: controller.catalogueAuctionListId.value,
      categoryId: controller.selectedCategoryId.value,
      searchBrand: controller.getSearchText(),
      fromTap: true,
    )
        .then((_) {
      controller.isLoading.value = false;
    }).catchError((error) {
      controller.isLoading.value = false;
      Get.snackbar('Error', 'Failed to load auction details',
          snackPosition: SnackPosition.BOTTOM);
    });
  }

  void _handleBackToAuctions(AuctionControllerV1 controller) {
    controller.showCatalogueAuctionWidget.value = true;
    controller.auctionsCatalogueListById.clear();
    controller.assetsData.clear();
    controller.isShowingAssets.value = false;
  }

  Widget _buildYouTubePlayerSection(AuctionControllerV1 controller, BuildContext context) {
    return Container(
      color: backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // YouTube Player
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 200.h, // Same size for both thumbnail and playing video
              child: YouTubeVideoScreenV1(
                // videoId: '9bZkp7q19f0', // Gangnam Style - PSY (testing thumbnail)
                // videoId: 'dQw4w9WgXcQ', // Rick Astley - Never Gonna Give You Up
                // videoId: 'jNQXAC9IVRw', // Me at the zoo
                videoId: 'LISyrMiSG60', // Your original video
                // videoId: 'kJQP7kiw5Fk', // Despacito
                onFullScreen: (isFullScreen) {
                  controller.isYouTubeFullScreen.value = isFullScreen;
                },
                onController: (c) {
                  try {
                    // Check if controller exists before using it
                    if (Get.isRegistered<AuctionVideoControllerV1>()) {
                      Get.find<AuctionVideoControllerV1>().youtubeController =
                          c;
                    }
                  } catch (_) {
                    // Silently handle any errors
                  }
                },
              ),
            ),
          ),

          // Video Description (empty for now)
          SizedBox(height: 15.h),
        ],
      ), // Close Column
    ); // Close Container
  }

  Widget _buildSectionData(AuctionControllerV1 controller) {
    return Container(
      color: backgroundColor,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                getIvyPrestoCustomText(
                  StringFile.exploreThe,
                  28.sp,
                  black131313,
                ),
                // ),
                SizedBox(height: 10.h),
                Text(
                  StringFile.throughOur,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: black131313,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  StringFile.allAuction,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: black131313,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 30.h),
              ],
            ),
          ),
          SizedBox(height: 30.h),
          // dataverSpace(60.h),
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
                      getIvyPrestoCustomText(
                          StringFile.participate, 25.sp, black131313),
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
                      controller.asABuyerList.length,
                      (index) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                getIvyPrestoCustomText(
                                    "${homePageControllerV1.asABuyerList[index]["num"]}",
                                    45.sp,
                                    black131313),
                                horSpace(10.w),
                                Expanded(
                                  child: getCustomText(
                                      "${homePageControllerV1.asABuyerList[index]["text"]}",
                                      20.sp,
                                      black131313,
                                      weight: FontWeight.w500),
                                ),
                              ],
                            ),
                            verSpace(20.h),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        "${homePageControllerV1.asABuyerList[index]["text1"]} ",
                                    style: TextStyle(
                                      fontFamily: 'YourFontFamily',
                                      fontSize: 13.sp,
                                      color: black131313,
                                    ),
                                  ),
                                  index == 0
                                      ? LinkTextSpan(
                                          url: StringFile.registrationPdf,
                                          text:
                                              "${controller.asABuyerList[index]["text3"]}",
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            color: darkGray,
                                            fontWeight: FontWeight.w400,
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor: Colors.black,
                                            decorationThickness: 1.5,
                                          ),
                                        )
                                      : TextSpan(
                                          text:
                                              "${controller.asABuyerList[index]["text3"]}",
                                          style: TextStyle(
                                            fontFamily: 'YourFontFamily',
                                            fontSize: 13.sp,
                                            color: black131313,
                                            decoration:
                                                TextDecoration.underline,
                                            decorationThickness: 1.2,
                                            decorationColor: black131313,
                                          ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              Get.toNamed(Pages.routeAuction,
                                                  arguments: {
                                                    'scrollTo': 'liveAuction'
                                                  });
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
                              child: getCustomText(
                                  "${controller.asABuyerList[index]["text2"]}",
                                  13.sp,
                                  black131313,
                                  decorationThickness: 1.2,
                                  decorationColor: black131313,
                                  textDecoration: TextDecoration.underline),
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
                                Get.snackbar(
                                  "Error",
                                  'Could not open email app',
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 15),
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
                  getIvyPrestoCustomText(
                      StringFile.didYouKnow, 30.sp, backgroundColor),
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
                  getIvyPrestoCustomText(
                      StringFile.smoothAndSeamless, 28.sp, black131313,
                      weight: FontWeight.w500),
                  verSpace(20.h),
                  getCustomText(
                    StringFile.asCollectors,
                    15.sp,
                    black131313,
                  ),
                  verSpace(30.h),
                  Column(
                    children: List.generate(
                        controller.ourServiceSupportList.length,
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
                                      "${homePageControllerV1.ourServiceSupportList[index]["image"]}",
                                      height: 240.h,
                                      width: 240.w,
                                    ),
                                  ),
                                ),
                                verSpace(30.h),
                                getCustomText(
                                    homePageControllerV1
                                        .ourServiceSupportList[index]["text"],
                                    20.sp,
                                    black131313,
                                    weight: FontWeight.w600),
                                verSpace(5.h),
                                getCustomText(
                                  homePageControllerV1
                                      .ourServiceSupportList[index]["text1"],
                                  14.sp,
                                  black131313,
                                ),
                                verSpace(10.h),
                                getCustomText(
                                  homePageControllerV1
                                      .ourServiceSupportList[index]["text2"],
                                  14.sp,
                                  black131313,
                                ),
                                verSpace(20.h),
                                verSpace(40.h),
                              ],
                            )),
                  ),
                  Center(
                    child: getCustomText(StringFile.findOut, 15.sp, black131313,
                        weight: FontWeight.w500,
                        decorationThickness: 1.2,
                        decorationColor: black131313,
                        textDecoration: TextDecoration.underline),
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
                      3, // Fixed length for FAQ items
                      (index) => AuctionOpenClassV1(index: index),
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
                  controller: controller.clientPageController,
                  itemCount: controller.clientTestimonials.length,
                  onPageChanged: (index) {
                    controller.update();
                    controller.clientCurrentPage = index;
                  },
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        Container(
                          height: 560.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(controller
                                  .clientTestimonials[index]['image']),
                              fit: BoxFit.fill,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // const Text('Ram'),
                                getCustomText(
                                  controller.clientTestimonials[index]['text'],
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
                  padding:
                      EdgeInsets.only(top: 30.0.h, left: 16.w, right: 16.w),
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
                            if (controller.clientCurrentPage > 0) {
                              controller.clientPageController.previousPage(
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
                                text: "0${controller.clientCurrentPage + 1} /",
                                style: TextStyle(
                                  fontFamily: 'YourFontFamily',
                                  fontSize: 18.sp,
                                  color: backgroundColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text:
                                    " 0${controller.clientTestimonials.length}",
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
                          icon: Icon(Icons.arrow_forward_outlined,
                              color: backgroundColor),
                          onPressed: () {
                            if (controller.clientCurrentPage <
                                controller.clientTestimonials.length - 1) {
                              controller.clientPageController.nextPage(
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
                  getIvyPrestoCustomText(
                      StringFile.sourcing, 30.sp, backgroundColor),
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
        ],
      ),
    );
  }
}

class LinkTextSpan extends TextSpan {
  LinkTextSpan(
      {required TextStyle style, required String url, required String text})
      : super(
            style: style,
            text: text,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                launchUrl(Uri.parse(url));
              });
}

// class AuctionFavoriteV1 extends StatefulWidget {
//   final String assetId;
//   final int index;

//   const AuctionFavoriteV1({super.key, required this.assetId, required this.index });

//   @override
//   State<AuctionFavoriteV1> createState() => _AuctionFavoriteV1State();
// }

// class _AuctionFavoriteV1State extends State<AuctionFavoriteV1> {
//   RxBool favoriteData = false.obs;
//   RxBool isApiCallInProgress = false.obs;

//   @override
//   void initState() {
//     super.initState();
//     _loadFavoriteState();
//   }

//   Future<void> _loadFavoriteState() async {
//     SharedPreferences preferences = await SharedPreferences.getInstance();
//     bool isFavorite = preferences.getBool('favorite_${widget.assetId}') ?? false;
//     favoriteData.value = isFavorite;
//   }

//   @override
//   Widget build(BuildContext context) {
//     print('Building AuctionFavoriteV1 for assetId: ${widget.assetId}'); // Debug statement to check widget creation
//     return Obx(() {
//       print('Favorite status for assetId ${widget.assetId}: ${favoriteData.value}'); // Debug status
//       return InkWell(
//         onTap: () async {
//           if (isApiCallInProgress.value) return;
//           isApiCallInProgress.value = true;

//           SharedPreferences preferences = await SharedPreferences.getInstance();
//           String? token = preferences.getString("token");
//           String userID = preferences.getString("UserID") ?? '';
//           if (token == null || userID.isEmpty) {
//             isApiCallInProgress.value = false;
//             Get.toNamed('/login');
//           } else {
//             await _toggleFavoriteApi(widget.assetId);
//             isApiCallInProgress.value = false;
//           }
//         },
//         child: favoriteData.value
//             ? const Icon(Icons.bookmark)
//             : Icon(
//                 Icons.bookmark_border,
//                 color: Colors.black,
//               ),
//       );
//     });
//   }

//   Future<void> _toggleFavoriteApi(String assetId) async {
//     showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (context) {
//           return const Center(
//               child: CircularProgressIndicator(
//             color: Color(0xff4285F4),
//             strokeWidth: 1.5,
//           ));
//         });
//     SharedPreferences preferences = await SharedPreferences.getInstance();
//     var response = await http.post(Uri.parse("https://your.api/endpoint/favorite"),
//         headers: {
//           "Accept": "application/json",
//           'Authorization': 'Bearer ${preferences.getString("token")}',
//         },
//         body: {
//           "assetId": assetId
//         });

//     Navigator.of(context).pop();

//     if (response.statusCode == 200) {
//       // Parse the response body
//       final data = json.decode(response.body);
//       bool newFavoriteStatus = data['data']['isFavorite'] == true;
//       favoriteData.value = newFavoriteStatus;
//       preferences.setBool('favorite_${widget.assetId}', newFavoriteStatus);

//       Get.snackbar('Success', 'Favorite status updated');
//     } else {
//       Get.snackbar('Error', 'Failed to update favorite status');
//     }
//   }
// }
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
