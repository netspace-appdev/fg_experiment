import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:get/state_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/model/auction_catalogue_Id_model/auction_catalogue_Id_model.dart';
import 'package:shaerylproject/model/auction_catalogue_model.dart' as auction_catalogue_model;
import 'package:shaerylproject/model/auction_catalogue_model.dart';
import 'package:shaerylproject/model/brand_name_model/brand_name_model.dart';
import 'package:shaerylproject/model/caraousals_model/caraousals_model.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import '../../model/auction_all_counts_model/auction_all_counts_model.dart';
import '../../model/auction_by_status_list_data_model/auction_by_status_list_data_model.dart';
import '../../model/auction_model/auction_model.dart';
import '../../model/category_list_model/category_list_model.dart';
import '../../model/get_auction_current_page_lot_number_model/get_auction_current_page_lot_number_model.dart';
import '../../view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';

class AuctionControllerV1 extends GetxController {
  // HTTP Client
  late final Dio _dio;
  
  // Observable variables
  final RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = ''.obs;
  final RxString selectedFilter = ''.obs;
  
  // Enhanced Search Properties
  final RxBool isSearchActive = false.obs;
  final RxList<String> searchHistory = <String>[].obs;
  final RxString lastSearchQuery = ''.obs;
  final RxBool isSearchLoading = false.obs;
  final RxInt searchResultCount = 0.obs;
  
  // Search debouncing
  Timer? _searchDebounceTimer;
  static const Duration _searchDebounceDelay = Duration(milliseconds: 500);
  
  // Advanced search filters
  final RxMap<String, dynamic> searchFilters = <String, dynamic>{}.obs;
  final RxList<String> searchSuggestions = <String>[].obs;
  
  // Search cache for better performance
  final Map<String, List<Map<String, dynamic>>> _searchCache = {};
  final Map<String, DateTime> _searchCacheTimestamps = {};
  final Duration _searchCacheValidity = const Duration(minutes: 3);
  
  // Data lists
  final RxList<Map<String, dynamic>> auctions = <Map<String, dynamic>>[].obs;
  final RxList<String> categories = <String>[].obs;
  final RxList<String> filters = <String>[].obs;
  
  // Assets data for GridView display
  final RxList<Map<String, dynamic>> assetsData = <Map<String, dynamic>>[].obs;
  // Active/visible assets after filters are applied
  final RxList<Map<String, dynamic>> filteredAssetsData = <Map<String, dynamic>>[].obs;
  // Whether any asset filter is currently active
  final RxBool isAssetFilterActive = false.obs;
  // Available brand options derived from current assets (fallback if API brand list is unavailable)
  final RxList<String> assetBrandOptions = <String>[].obs;
  // Current selected filters for assets
  final RxSet<String> selectedAssetBrands = <String>{}.obs;
  // Year/price filters removed per UX request; keep placeholders to avoid breaking code paths
  final RxnInt selectedAssetMinYear = RxnInt();
  final RxnInt selectedAssetMaxYear = RxnInt();
  final RxnInt selectedAssetMinPrice = RxnInt();
  final RxnInt selectedAssetMaxPrice = RxnInt();
  final RxBool isShowingAssets = false.obs;
  final RxBool showCatalogueAuctionWidget = true.obs;
  
  // Carousel properties
  final RxList<Map<String, dynamic>> carouselItems = <Map<String, dynamic>>[].obs;
  final RxInt currentCarouselIndex = 0.obs;
  
  // Safe carousel access method
  Map<String, dynamic> getCarouselItem(int index) {
    if (carouselItems.isEmpty || index < 0 || index >= carouselItems.length) {
      return const {
        'imageUrl': 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&h=300&fit=crop',
        'title': 'No item available',
        'subtitle': 'Please wait for content to load',
      };
    }
    return carouselItems[index];
  }
  
  // Loading states for specific sections
  final RxBool isCarouselLoading = false.obs;
  final RxBool isAssetsLoading = false.obs;
  final RxBool isAuctionListLoading = false.obs;
  
  // Tab and dropdown properties
  final RxList<String> auctionList = const <String>['Calendar', 'Result'].obs;
  final RxInt selectedAuction = 0.obs;
  final RxString selectedTab = 'calendar'.obs;
  final RxBool isCalendarDropdownOpen = false.obs;
  final RxBool isResultDropdownOpen = false.obs;
  
  // API Data Models
  final RxList<Map<String, dynamic>> auctionsCatalogueList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> auctionsCatalogueListById = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> filteredAuctionsForDisplay = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> auctionsCaraousalsList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> categoryList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> brandList = <Map<String, dynamic>>[].obs;

  // Additional properties from original controller
  final RxList<Map<String, dynamic>> auctionsList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> auctionsCatalogueListByIdBackup = <Map<String, dynamic>>[].obs;
  
  // Status flags
  final RxBool isLotNumber = false.obs;
  final RxBool isAuctionAllCounts = false.obs;
  final RxBool isCategoryListData = false.obs;
  final RxBool isCurrentPageLotNumber = false.obs;
  final RxBool isShowAll = false.obs;
  final RxBool isBrandsName = false.obs;
  final RxBool isFavorite = false.obs;
  final RxBool jumpToLot = false.obs;
  final RxBool favoriteData = false.obs;
  final RxBool hasMoreItems = true.obs;
  
  // String properties
  final RxString selectedCategoryIdContoller = "".obs;
  final RxString selectedCategoryId = "".obs;
  final RxString selectedText = 'upcomming'.obs;
  final RxString selectedCalendar = ''.obs;
  final RxString selectLotNumber = ''.obs;
  
  // Integer properties
  final RxInt selectedValue = 0.obs;
  final RxInt auctionOpen = 0.obs;
  final RxInt selectedLotNumberIndex = (-1).obs;
  final RxInt totalValue = 0.obs;
  
  // Lists and data
  List? idList;
  final List<String> select = ["upcomming", "live", "past"];
  final List<String> auctionList1 = ['All', 'Modern Independents', 'Vintage Watches', 'Pocket Watches'];
  final List<String> filterList = ['Brands'];
  
  // Cache for category data to avoid repeated API calls
  final Map<String, List<Map<String, dynamic>>> _categoryCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  final Duration _cacheValidity = const Duration(minutes: 5); // Cache valid for 5 minutes
  
  // Cache for carousel data
  final Map<String, List<Map<String, dynamic>>> _carouselCache = {};
  final Map<String, DateTime> _carouselCacheTimestamps = {};
  final Duration _carouselCacheValidity = const Duration(minutes: 10); // Cache valid for 10 minutes
  
  // Cache for auction list data
  final Map<String, List<Map<String, dynamic>>> _auctionListCache = {};
  final Map<String, DateTime> _auctionListCacheTimestamps = {};
  final Duration _auctionListCacheValidity = const Duration(minutes: 8); // Cache valid for 8 minutes

  // Returns the list of assets that should be displayed in the UI
  List<Map<String, dynamic>> getVisibleAssets() {
    if (isAssetFilterActive.value) {
      return filteredAssetsData;
    }
    return assetsData;
  }

  void computeAssetFilterMetadata() {
    
    final List<Map<String, dynamic>> source = List.from(assetsData);
    final Set<String> brands = <String>{};

    for (int i = 0; i < source.length; i++) {
      final asset = source[i];
      try {
       
        String? title;
        if (asset['name'] != null) {
          title = asset['name'].toString();
        } else if (asset['title'] != null) {
          title = asset['title'].toString();
        } else if (asset['assetEdition'] is Map) {
          final assetEdition = asset['assetEdition'] as Map;
          if (assetEdition['assetsData'] is Map) {
            final assetsData = assetEdition['assetsData'] as Map;
            title = (assetsData['name'] ?? assetsData['title'])?.toString();
          }
        }
        // Try to extract a meaningful brand name
        String? brand;
        
        // First try direct brand field
        if (asset['brandName'] != null && asset['brandName'].toString().isNotEmpty) {
          brand = asset['brandName'].toString();
        } else if (title != null && title.isNotEmpty) {
          // Try to extract brand from title - look for common brand patterns
          final words = title.split(' ');
          if (words.isNotEmpty) {
            // If title starts with a single word that looks like a brand (not too long)
            if (words.length == 1 || (words.length > 1 && words[0].length <= 15)) {
              brand = words[0];
            }
          }
        }
       
        if (brand != null && brand.trim().isNotEmpty) brands.add(brand.trim());
        // Price  omitted for simplified UX
      } catch (e) {
        debugPrint(' DEBUG: Error processing asset $i: $e');
      }
    }
    assetBrandOptions.assignAll(brands.toList()..sort());
  }

  // Apply current selected filters to assetsData → filteredAssetsData
  void applyAssetFilters() {
    try {
      // Treat selected brand(s) as free-text terms: all words in the entered brand must exist in the title
      final List<String> activeSearches = selectedAssetBrands
          .map((b) => b.trim().toLowerCase())
          .where((b) => b.isNotEmpty)
          .toList();
      // Price filters disabled

      final bool anyFilter = activeSearches.isNotEmpty;
      isAssetFilterActive.value = anyFilter;
      
      if (!anyFilter) {
        filteredAssetsData
            .assignAll(assetsData); // reset to full dataset
        update();
        return;
      }

      // Choose a robust source list to filter from
      final List<Map<String, dynamic>> source = assetsData.isNotEmpty
          ? assetsData
          : (filteredAuctionsForDisplay.isNotEmpty
              ? List<Map<String, dynamic>>.from(filteredAuctionsForDisplay)
              : (auctionsCatalogueListById.isNotEmpty
                  ? List<Map<String, dynamic>>.from(auctionsCatalogueListById)
                  : List<Map<String, dynamic>>.from(auctionsCatalogueList)));
      
      // If assetsData is empty, backfill it so the grid has a stable base
      if (assetsData.isEmpty) {
        assetsData.assignAll(source);
      }

      final List<Map<String, dynamic>> result = <Map<String, dynamic>>[];
      
      for (int i = 0; i < source.length; i++) {
        final asset = source[i];
        
        // Try multiple possible paths for the title/name
        String? title;
        if (asset['name'] != null) {
          title = asset['name'].toString();
        } else if (asset['title'] != null) {
          title = asset['title'].toString();
        } else if (asset['assetEdition'] is Map) {
          final assetEdition = asset['assetEdition'] as Map;
          if (assetEdition['assetsData'] is Map) {
            final assetsData = assetEdition['assetsData'] as Map;
            title = (assetsData['name'] ?? assetsData['title'])?.toString();
          }
        }
        
        // If still no title, try to extract from other fields
        if (title == null || title.isEmpty) {
          // Try to find any field that might contain a name
          for (final key in asset.keys) {
            if (key.toString().toLowerCase().contains('name') || 
                key.toString().toLowerCase().contains('title')) {
              final value = asset[key];
              if (value != null && value.toString().isNotEmpty) {
                title = value.toString();
                break;
              }
            }
          }
        }
        
        if (title == null || title.isEmpty) {
          continue;
        }
        
        final String titleLower = title.toLowerCase();
        
        if (activeSearches.isNotEmpty) {
          bool anyMatch = false;
          for (final search in activeSearches) {
            final List<String> tokens = search.split(RegExp(r"\s+"))..removeWhere((t) => t.isEmpty);
            if (tokens.isEmpty) continue;
            
            final bool allTokensPresent = tokens.every((t) => titleLower.contains(t));
            if (allTokensPresent) { 
              anyMatch = true; 
              break; 
            } else {
            }
          }
          if (!anyMatch) {
            debugPrint(' DEBUG: Asset $i did not match any search');
            continue;
          }
        }
        result.add(asset);
      }
      filteredAssetsData.assignAll(result);
      resetAssetPagination();
      update();
    } catch (e) {
      debugPrint('Error applying asset filters: $e');
      filteredAssetsData.assignAll(assetsData);
      isAssetFilterActive.value = false;
      update();
    }
  }

  // Clear asset filters and show all
  void clearAssetFilters() {
    selectedAssetBrands.clear();
    selectedAssetMinYear.value = null;
    selectedAssetMaxYear.value = null;
    selectedAssetMinPrice.value = null;
    selectedAssetMaxPrice.value = null;
    isAssetFilterActive.value = false;
    filteredAssetsData.assignAll(assetsData);
    
    // Reset pagination when filters are cleared
    resetAssetPagination();
    update(); // Ensure UI refreshes
  }
  
  // Method to check if cached data is available and valid
  bool _isCacheValid(String cacheKey) {
    if (!_categoryCache.containsKey(cacheKey) || !_cacheTimestamps.containsKey(cacheKey)) {
      return false;
    }
    
    final timestamp = _cacheTimestamps[cacheKey]!;
    final now = DateTime.now();
    return now.difference(timestamp) < _cacheValidity;
  }
  
  // Method to check if carousel cache is valid
  bool _isCarouselCacheValid(String cacheKey) {
    if (!_carouselCache.containsKey(cacheKey) || !_carouselCacheTimestamps.containsKey(cacheKey)) {
      return false;
    }
    
    final timestamp = _carouselCacheTimestamps[cacheKey]!;
    final now = DateTime.now();
    return now.difference(timestamp) < _carouselCacheValidity;
  }
  
  // Method to check if auction list cache is valid
  bool _isAuctionListCacheValid(String cacheKey) {
    if (!_auctionListCache.containsKey(cacheKey) || !_auctionListCacheTimestamps.containsKey(cacheKey)) {
      return false;
    }
    
    final timestamp = _auctionListCacheTimestamps[cacheKey]!;
    final now = DateTime.now();
    return now.difference(timestamp) < _auctionListCacheValidity;
  }
  
  // Method to get cache key for category data
  String _getCacheKey(int auctionId, String categoryId, String searchBrand) {
    return '${auctionId}_${categoryId}_${searchBrand}';
  }
  
  // Method to get cache key for carousel data
  String _getCarouselCacheKey() {
    return 'carousel_data';
  }
  
  // Method to get cache key for auction list data
  String _getAuctionListCacheKey({bool fromTap = false, String? searchBrand}) {
    return 'auction_list_${fromTap}_${searchBrand ?? ""}';
  }
  
  // Method to clear expired cache entries
  void _clearExpiredCache() {
    final now = DateTime.now();
    final expiredKeys = <String>[];
    
    _cacheTimestamps.forEach((key, timestamp) {
      if (now.difference(timestamp) >= _cacheValidity) {
        expiredKeys.add(key);
      }
    });
    
    for (final key in expiredKeys) {
      _categoryCache.remove(key);
      _cacheTimestamps.remove(key);
    }
    
    // Clear expired carousel cache
    final expiredCarouselKeys = <String>[];
    _carouselCacheTimestamps.forEach((key, timestamp) {
      if (now.difference(timestamp) >= _carouselCacheValidity) {
        expiredCarouselKeys.add(key);
      }
    });
    
    for (final key in expiredCarouselKeys) {
      _carouselCache.remove(key);
      _carouselCacheTimestamps.remove(key);
    }
    
    // Clear expired auction list cache
    final expiredAuctionListKeys = <String>[];
    _auctionListCacheTimestamps.forEach((key, timestamp) {
      if (now.difference(timestamp) >= _auctionListCacheValidity) {
        expiredAuctionListKeys.add(key);
      }
    });
    
    for (final key in expiredAuctionListKeys) {
      _auctionListCache.remove(key);
      _auctionListCacheTimestamps.remove(key);
    }
    
    if (expiredKeys.isNotEmpty || expiredCarouselKeys.isNotEmpty || expiredAuctionListKeys.isNotEmpty) {
      print('🧹 Cleared ${expiredKeys.length} expired category cache entries');
      print('🧹 Cleared ${expiredCarouselKeys.length} expired carousel cache entries');
      print('🧹 Cleared ${expiredAuctionListKeys.length} expired auction list cache entries');
    }
  }
  
  // Method to clear all cache
  void clearAllCache() {
    _categoryCache.clear();
    _cacheTimestamps.clear();
    _carouselCache.clear();
    _carouselCacheTimestamps.clear();
    _auctionListCache.clear();
    _auctionListCacheTimestamps.clear();
    _searchCache.clear();
    _searchCacheTimestamps.clear();
    
    // Reset pagination state
    currentPage.value = 1;
    hasMoreData.value = true;
    
    // Clear all data
    auctionsCatalogueList.clear();
    filteredAuctionsForDisplay.clear();
    auctions.clear();
    assetsData.clear();
    carouselItems.clear();
    
    print(' Cleared all cache and data (category, carousel, auction list, search)');
  }
  
  // Method to get cache statistics
  void printCacheStats() {
    print('   Cache Statistics:');
    print('   Category Cache - Total entries: ${_categoryCache.length}');
    print('   Carousel Cache - Total entries: ${_carouselCache.length}');
    print('   Auction List Cache - Total entries: ${_auctionListCache.length}');
    
    print('   Category Cache keys: ${_categoryCache.keys.toList()}');
    print('   Carousel Cache keys: ${_carouselCache.keys.toList()}');
    print('   Auction List Cache keys: ${_auctionListCache.keys.toList()}');
    
    _cacheTimestamps.forEach((key, timestamp) {
      final age = DateTime.now().difference(timestamp);
      final isValid = age < _cacheValidity;
      print('   Category Key: $key, Age: ${age.inSeconds}s, Valid: $isValid');
    });
    
    _carouselCacheTimestamps.forEach((key, timestamp) {
      final age = DateTime.now().difference(timestamp);
      final isValid = age < _carouselCacheValidity;
      print('   Carousel Key: $key, Age: ${age.inSeconds}s, Valid: $isValid');
    });
    
    _auctionListCacheTimestamps.forEach((key, timestamp) {
      final age = DateTime.now().difference(timestamp);
      final isValid = age < _auctionListCacheValidity;
      print('   Auction List Key: $key, Age: ${age.inSeconds}s, Valid: $isValid');
    });
  }
  
  // Method to refresh data (bypass cache)
  Future<void> refreshAuctionData({
    int? id,
    String? categoryId,
    String? searchBrand,
  }) async {
    print(' Refreshing data (bypassing cache)...');
    
    // Validate auction ID
    if (id != null && id <= 0) {
      print(' Invalid auction ID provided: $id');
      throw Exception('Invalid auction ID: $id');
    }
    
    // Clear cache for this specific key
    if (id != null) {
      final cacheKey = _getCacheKey(id, categoryId ?? '', searchBrand ?? '');
      _categoryCache.remove(cacheKey);
      _cacheTimestamps.remove(cacheKey);
      print(' Cleared category cache for key: $cacheKey');
    }
    
    // Clear carousel cache
    final carouselCacheKey = _getCarouselCacheKey();
    _carouselCache.remove(carouselCacheKey);
    _carouselCacheTimestamps.remove(carouselCacheKey);
    print(' Cleared carousel cache for key: $carouselCacheKey');
    
    // Clear auction list cache
    final auctionListCacheKey = _getAuctionListCacheKey();
    _auctionListCache.remove(auctionListCacheKey);
    _auctionListCacheTimestamps.remove(auctionListCacheKey);
    print(' Cleared auction list cache for key: $auctionListCacheKey');
    
    // Call the original method with fromTap=false to bypass cache
    await getAuctionCatalogueDataById(
      id: id,
      categoryId: categoryId,
      searchBrand: searchBrand,
      fromTap: false,
      loadMore: false,
      showAll: false,
    );
  }
  
  // Method to populate idList based on category data
  void populateIdList() {
    if (categoryList.isNotEmpty) {
      try {
        // Safely access category list with bounds checking
        String modernIndependents = '';
        String vintageWatches = '';
        String pocketWatches = '';
        
        if (categoryList.length > 3) {
          modernIndependents = "${categoryList[3]['id']},${categoryList[2]['id']}";
        } else if (categoryList.length > 2) {
          modernIndependents = "${categoryList[2]['id']}";
        }
        
        if (categoryList.length > 1) {
          vintageWatches = "${categoryList[1]['id']}";
        }
        
        if (categoryList.length > 0) {
          pocketWatches = "${categoryList[0]['id']}";
        }
        
        idList = [
          '', // All categories
          modernIndependents, // Modern Independents
          vintageWatches, // Vintage Watches
          pocketWatches, // Pocket Watches
        ];
        print(' idList populated safely: $idList');
      } catch (e) {
        print(' Error populating idList: $e');
        idList = ['', '', '', ''];
      }
    } else {
      print(' Category list is empty, using default idList');
      idList = ['', '', '', ''];
    }
  }
  
  
  
  // Brands list
  List brands = [
    'A. Lange & Soehne',
    'Audemars Freres',
    'Audemars Piguet',
    'Aventist',
    'Breguet',
    'Cartier',
    'Chopard',
    'Christophe Claret',
    'Daniel Roth',
    'De Bethune',
    'F.P. Journe',
    'Gerald Genta',
    'Girard-Perregaux',
    'Glashutte Original',
    'Grand Seiko',
    'H. Moser & Cie',
    'Hublot',
    'IWC',
    'Jaeger-LeCoultre',
    'Lange & Sohne',
    'MB&F',
    'Omega',
    'Patek Philippe',
    'Richard Mille',
    'Rolex',
    'Tudor',
    'Vacheron Constantin',
    'Zenith',
  ];
  
  // Client testimonials
  List<Map<String, dynamic>> clientTestimonials = [
    {
      'image': AppImages.clientTestimonialImage,
      'text': StringFile.everyoneWho,
    },
    {
      'image': AppImages.clientTestimonialImage,
      'text': StringFile.canNotBelieve,
    },
    {
      'image': AppImages.sliderImage,
      'text': StringFile.noWhereElse,
    },
    {
      'image': AppImages.sliderImage,
      'text': StringFile.excellentAuction,
    },
    {
      'image': AppImages.sliderImage,
      'text': StringFile.anExcellentDestination,
    },
  ];
  
  // Controllers
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();
  final TextEditingController customerTEC = TextEditingController();
  
  // Global keys
  final GlobalKey getNotifiedGlobalKey = GlobalKey();
  final GlobalKey getLiveAuctionKey = GlobalKey();
  
  // Page controllers
  final   PageController clientPageController = PageController();
  int clientCurrentPage = 0;
  

  
  // String variables
  String? selectedLotNumValue;
  
  // Reactive dropdown variables
  final RxString selectedValueOfMonth = 'All'.obs;
  final RxString selectedValueOfYear = 'All'.obs;
  final RxString selectedMonth = 'All'.obs;
  final RxString selectedYear = 'All'.obs;
  final RxString openDropdown = ''.obs;
  
  // Lists
  List<String> dropdownItemsOfMonth = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  List<String> dropdownItemsOfYearCalendar = ['2024', '2025', '2026', '2027', '2028', '2029', '2030'];
  List<String> dropdownItemsOfMonthResult = ['All'];
  List<String> dropdownItemsOfYearResult = ['All'];
  
  // Reactive default values
  final RxString selectedValueOfMonthResult = 'All'.obs;
  final RxString selectedValueOfYearResult = 'All'.obs;
  final RxString selectedValueOfMonthCalendar = 'All'.obs;
  final RxString selectedValueOfYearCalendar = 'All'.obs;
  
  // Current month and year
  int currentMonth = DateTime.now().month;
  int currentYear = DateTime.now().year;
  
  // Pagination
  final RxInt currentPage = 1.obs;
  final RxBool hasMoreData = true.obs;
  final RxInt totalItems = 0.obs;
  
  // Asset Display Pagination
  final RxInt displayedAssetsCount = 10.obs; // Number of assets to show initially
  final RxBool showAllAssets = false.obs; // Whether to show all assets
  final RxInt assetsPerPage = 10.obs; // Assets to load per page
  
  // Search controller
  late final TextEditingController searchController;
  late final TextEditingController isSearchingController;
  
  // API Status
  final RxBool isActive = false.obs;

  // Auction ID for catalogue data
  final RxInt catalogueAuctionListId = 0.obs;
  
  // Safe auction ID getter
  int getSafeAuctionId() {
    if (catalogueAuctionListId.value <= 0) {
      // Try to get the first available auction ID
      if (auctionsCatalogueList.isNotEmpty) {
        final firstAuction = auctionsCatalogueList.first;
        final auctionId = firstAuction['id'] ?? firstAuction['auctionId'];
        if (auctionId != null) {
          catalogueAuctionListId.value = int.tryParse(auctionId.toString()) ?? 0;
          print('🔄 Auto-selected auction ID: ${catalogueAuctionListId.value}');
        }
      }
    }
    return catalogueAuctionListId.value;
  }

  // Additional API Models
  final Rx<Map<String, dynamic>> categoryListModel = Rx<Map<String, dynamic>>({});
  final Rx<Map<String, dynamic>> brandNameModel = Rx<Map<String, dynamic>>({});
  final Rx<Map<String, dynamic>> auctionAllCountsModel = Rx<Map<String, dynamic>>({});
  final Rx<Map<String, dynamic>> currentPageLotNumberModel = Rx<Map<String, dynamic>>({});
  final Rx<Map<String, dynamic>> auctionModel = Rx<Map<String, dynamic>>({});
  
  // YouTube Player State
  // Legacy/original screens may use iframe controller below; v1 moved to pod_player
  // Keeping only the fullscreen flag here
  final RxBool isYouTubeFullScreen = false.obs;
  
  // Refresh control
  final RxBool isRefreshing = false.obs;
  
  // Missing data lists from original controllers
  List<Map<String, dynamic>> asABuyerList = [
    {
      "num": 1,
      "text": StringFile.registerForAheAuction,
      "text1": StringFile.ourRegistration,
      "text2": StringFile.joinOurAuction,
      'text3': 'step by step.',
    },
    {
      "num": 2,
      "text": StringFile.previewTheLots,
      "text1": StringFile.makeAnAppointment,
      "text2": StringFile.visitOurMuseum,
      'text3': 'here.',
    },
    {
      "num": 3,
      "text": StringFile.submitYourBids,
      "text1": StringFile.duringTheAuctionBid,
      "text2": StringFile.readOurAuctionFAQ,
      'text3': '',
    },
  ];

  List<Map<String, dynamic>> ourServiceSupportList = [
    {
      "image": AppImages.serviceImage,
      "text": StringFile.shipping,
      "text1": StringFile.securingShipment,
      "text2": StringFile.from,
    },
    {
      "image": AppImages.serviceImage1,
      "text": StringFile.vault,
      "text1": StringFile.securingYour,
      "text2": StringFile.yourValued,
    },
    {
      "image": AppImages.serviceImage2,
      "text": StringFile.net,
      "text1": StringFile.uniqueDigital,
      "text2": StringFile.nonFungible,
    },
  ];
  
  @override
  void onInit() {
    super.onInit();
    
    // Initialize Dio with better configuration - increased timeouts for slow server
    _dio = Dio(BaseOptions(
      baseUrl: baseUri,
      connectTimeout: Duration(seconds: 60), // Increased from 30 to 60 seconds
      sendTimeout: Duration(seconds: 60), // Increased from 30 to 60 seconds
      receiveTimeout: Duration(seconds: 60), // Increased from 30 to 60 seconds
      validateStatus: (status) => status! < 500,
    ));
    
    // Setup Dio interceptors for debugging
    _setupDioInterceptors();
    
    // Initialize controllers
    searchController = TextEditingController();
    isSearchingController = TextEditingController();
    

    
    // Add listener for tab changes to automatically update filters
    ever(selectedTab, (String tab) {
      print('🔄 Tab changed to: $tab');
      if (auctionsCatalogueList.isNotEmpty) {
        updateFilters();
      }
    });
    
    // Load initial data with corrected endpoint
    _loadAllDataInParallel();
    
    // Load categories and filters
    _loadCategories();
    _loadFilters();
  }
  
  @override
  void onClose() {
    try {
      _searchDebounceTimer?.cancel();
      _searchTimer?.cancel();
      searchController.dispose();
      isSearchingController.dispose();
    } catch (e) {
      print('Error disposing search controller: $e');
    }
    super.onClose();
  }
  
  /// Clear all cached data and refresh (call this when user logs out)
  void clearCacheAndRefresh() {
    printMyLog('=== CLEARING AUCTION CACHE AND REFRESHING ===');
    
    // Set loading state first to prevent rendering issues
    isLoading.value = true;
    
    // Clear all cached data
    _searchCache.clear();
    _searchCacheTimestamps.clear();
    _categoryCache.clear();
    _carouselCache.clear();
    _carouselCacheTimestamps.clear();
    _auctionListCache.clear();
    _auctionListCacheTimestamps.clear();
    
    // Clear displayed data completely to prevent duplicate keys
    auctions.clear();
    assetsData.clear();
    filteredAssetsData.clear();
    carouselItems.clear();
    
    // Force update to clear UI before fetching new data
    update();
    
    // Reset other loading states
    isSearching.value = false;
    isSearchLoading.value = false;
    isCarouselLoading.value = false;
    isAssetsLoading.value = false;
    isAuctionListLoading.value = false;
    
    // Clear search
    searchQuery.value = '';
    searchController.clear();
    isSearchingController.clear();
    
    // Wait a moment to ensure UI is cleared before refreshing
    Future.delayed(Duration(milliseconds: 100), () {
      // Refresh data
      printMyLog('Refreshing auction data after cache clear');
      getAuctionCatalogueDataOptimized(fromTap: true);
      getAuctionCaraousalsDataOptimized();
    });
    
    printMyLog('Auction cache cleared and refresh initiated');
  }
  
  // Setup Dio interceptors for logging and error handling
  void _setupDioInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        print('🚀 REQUEST[${options.method}] => PATH: ${options.path}');
        print('Headers: ${options.headers}');
        print('Data: ${options.data}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('✅ RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
        print('Data: ${response.data}');
        return handler.next(response);
      },
      onError: (error, handler) {
        print('❌ ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}');
        print('Error: ${error.message}');
        return handler.next(error);
      },
    ));
  }
  
  // Get authorization header
  Future<Map<String, String>> _getAuthHeaders() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }
  
  // Initialize data with optimized parallel loading
  Future<void> _initializeData() async {
    try {
      print('🚀 Starting optimized _initializeData...');
      
      // Set initial flags
      isActive.value = true;
      isLotNumber.value = true;
      isAuctionAllCounts.value = true;
      isCategoryListData.value = true;
      isCurrentPageLotNumber.value = true;
      jumpToLot.value = false;
      selectedValue.value = 0;
      
      // Clear any existing data to prevent memory buildup
      _clearAllData();
      
      // Load static data immediately (no API calls needed)
      _loadStaticData();
      
      // Load all API data in parallel for faster loading
      await _loadAllDataInParallel();
      
      // Apply filters after data is loaded
      await filterAuctions();
      
      print('✅ Optimized _initializeData completed');
    } catch (e) {
      print('❌ Error in _initializeData: $e');
      print('🔍 Stack trace: ${StackTrace.current}');
    } finally {
      isActive.value = false;
    }
  }
  
  // Clear all data to prevent memory buildup
  void _clearAllData() {
    try {
      print('🧹 Clearing all data to prevent memory buildup...');
      
      // Clear reactive lists
      auctionsCatalogueList.clear();
      auctionsCatalogueListById.clear();
      assetsData.clear();
      filteredAuctionsForDisplay.clear();
      carouselItems.clear();
      auctionsCaraousalsList.clear();
      categoryList.clear();
      
      // Clear search data
      searchHistory.clear();
      searchSuggestions.clear();
      
      // Clear cache
      _categoryCache.clear();
      _carouselCache.clear();
      _auctionListCache.clear();
      _searchCache.clear();
      _cacheTimestamps.clear();
      _carouselCacheTimestamps.clear();
      _auctionListCacheTimestamps.clear();
      _searchCacheTimestamps.clear();
      
      print('✅ All data cleared successfully');
    } catch (e) {
      print('❌ Error clearing data: $e');
    }
  }
  
  // Load static data immediately (no API calls)
  void _loadStaticData() {
    try {
      // Load categories and filters immediately
      _loadCategories();
      _loadFilters();
      
      // Load initial carousel items (will be updated with real data)
      _loadCarouselItems();
      
      // Initialize idList with default values
      if (idList == null) {
        idList = ['', '', '', ''];
        print('✅ Default idList initialized');
      }
      
      print('✅ Static data loaded immediately');
    } catch (e) {
      print('❌ Error loading static data: $e');
    }
  }
  
  // Load all API data in parallel for faster loading
  Future<void> _loadAllDataInParallel() async {
    try {
      print('🚀 Starting parallel data loading...');
      
      // Create a list of all async operations
      List<Future<void>> operations = [
        getAuctionCaraousalsDataOptimized(),
        getAuctionCatalogueDataOptimized(), // Use the correct method name
        getCategoryListDataOptimized(), // Ensure category data is loaded
      ];
      
      // Execute all operations in parallel
      await Future.wait(operations, eagerError: false);
      
      // Populate idList after category data is loaded
      if (categoryList.isNotEmpty) {
        populateIdList();
        print('✅ idList populated after category data loading');
      }
      
      print('✅ All parallel data loading completed');
    } catch (e) {
      print('❌ Error in _loadAllDataInParallel: $e');
      // Continue with available data even if some operations fail
    }
  }
  
  // Optimized auction data loading
  Future<void> _loadAuctionDataOptimized() async {
    try {
      print('📊 Loading auction data (optimized)...');
      await getAuctionCatalogueDataOptimized();
    } catch (e) {
      print('❌ Error loading auction data: $e');
    }
  }
  
  // Optimized carousel data loading
  Future<void> _loadCarouselDataOptimized() async {
    try {
      print('🖼️ Loading carousel data (optimized)...');
      await getAuctionCaraousalsDataOptimized();
    } catch (e) {
      print('❌ Error loading carousel data: $e');
    }
  }
  
  // Optimized category data loading
  Future<void> _loadCategoryDataOptimized() async {
    try {
      print('📂 Loading category data (optimized)...');
      await getCategoryListDataOptimized();
      
      // Ensure idList is populated after category data is loaded
      if (categoryList.isNotEmpty) {
        populateIdList();
        print('✅ idList populated with category data');
      }
    } catch (e) {
      print('❌ Error loading category data: $e');
    }
  }
  
  // Optimized brand data loading
  Future<void> _loadBrandDataOptimized() async {
    try {
      print('🏷️ Loading brand data (optimized)...');
      await getBrandNameOptimized();
    } catch (e) {
      print('❌ Error loading brand data: $e');
    }
  }
  
  // Optimized lot number data loading
  Future<void> _loadLotNumberDataOptimized() async {
    try {
      print('🔢 Loading lot number data (optimized)...');
      await getAuctionLotNumberCallOptimized(selectedText.value);
    } catch (e) {
      print('❌ Error loading lot number data: $e');
    }
  }
  
  // Optimized auction counts loading
  Future<void> _loadAuctionCountsOptimized() async {
    try {
      print('📈 Loading auction counts (optimized)...');
      await getAuctionAllCountsCallOptimized(isSearchingController.text);
    } catch (e) {
      print('❌ Error loading auction counts: $e');
    }
  }
  
  // Load carousel items
  void _loadCarouselItems() {
    try {
      carouselItems.value = [
        {
          'imageUrl': 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&h=300&fit=crop',
          'imageUrl1': 'https://images.unsplash.com/photo-1547996160-81dfa63595aa?w=400&h=300&fit=crop',
          'heading': 'Spring Auction 2024',
          'text': 'Discover amazing vintage watches and modern timepieces',
          'buttonText': 'Learn More',
          'auctionRegistrationUrl': 'https://example.com/auction1',
        },
        {
          'imageUrl': 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400&h=300&fit=crop',
          'imageUrl1': 'https://images.unsplash.com/photo-1524592094714-0f0654e20314?w=400&h=300&fit=crop',
          'heading': 'Summer Collection',
          'text': 'Exclusive luxury watches from renowned brands',
          'buttonText': 'View Collection',
          'auctionRegistrationUrl': 'https://example.com/auction2',
        },
        {
          'imageUrl': 'https://images.unsplash.com/photo-1547996160-81dfa63595aa?w=400&h=300&fit=crop',
          'imageUrl1': 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&h=300&fit=crop',
          'heading': 'Autumn Special',
          'text': 'Limited edition timepieces and rare finds',
          'buttonText': 'Explore Now',
          'auctionRegistrationUrl': 'https://example.com/auction3',
        },
      ];
      print('✅ Fallback carousel data loaded: ${carouselItems.length} items');
    } catch (e) {
      print('❌ Error loading carousel items: $e');
    }
  }
  
  // Carousel navigation methods
  void updateCurrentCarouselIndex(int index) {
    try {
      currentCarouselIndex.value = index;
      update();
    } catch (e) {
      print('Error updating carousel index: $e');
    }
  }
  
  void previousCarouselPage() {
    try {
      if (currentCarouselIndex.value > 0) {
        currentCarouselIndex.value--;
        update();
      }
    } catch (e) {
      print('Error navigating to previous carousel page: $e');
    }
  }
  
  void nextCarouselPage() {
    try {
      if (currentCarouselIndex.value < carouselItems.length - 1) {
        currentCarouselIndex.value++;
        update();
      }
    } catch (e) {
      print('Error navigating to next carousel page: $e');
    }
  }
  
  // Search methods (Updated to use enhanced search)
  void performSearch() {
    try {
      isSearching.value = false;
      performSearchWithDebounce(searchController.text);
    } catch (e) {
      print('Error performing search: $e');
    }
  }
  
  // Search auctions method for compatibility (Updated to use enhanced search)
  Future<void> searchAuctions(String query) async {
    try {
      isSearching.value = true;
      performSearchWithDebounce(query);
    } catch (e) {
      print('Error searching auctions: $e');
    } finally {
      isSearching.value = false;
    }
  }
  
  // Load auctions method for compatibility
  Future<void> loadAuctions({bool refresh = false}) async {
    try {
      await getAuctionCatalogueData(fromTap: refresh);
    } catch (e) {
      print('Error loading auctions: $e');
    }
  }
  
  // Enhanced updateFilters method with month/year search functionality
  void updateFilters() {
    try {
      print('🔄 Updating filters...');
      print('🔍 Current tab: ${selectedTab.value}');
      print('🔍 Available data: ${auctionsCatalogueList.length} auctions');
      
      // Debug month/year selections
      if (selectedTab.value == 'calendar') {
        print('🔍 Calendar tab - Month: ${selectedValueOfMonthCalendar.value}, Year: ${selectedValueOfYearCalendar.value}');
      } else if (selectedTab.value == 'result') {
        print('🔍 Result tab - Month: ${selectedValueOfMonthResult.value}, Year: ${selectedValueOfYearResult.value}');
      }
      
      // Reset pagination state when switching tabs to ensure fresh data loading
      if (currentPage.value > 1) {
        print('🔄 Resetting pagination state for tab switch');
        currentPage.value = 1;
        hasMoreData.value = true;
      }
      
      // Re-filter existing data based on current tab
      if (auctionsCatalogueList.isNotEmpty) {
        // Use the consistent _filterAuctionsByTab method
        List<Map<String, dynamic>> filteredAuctions = _filterAuctionsByTab(auctionsCatalogueList, selectedTab.value);
        filteredAuctionsForDisplay.value = filteredAuctions;
        auctions.value = filteredAuctions;
        
        print('📊 Tab: ${selectedTab.value}, Filtered=${filteredAuctions.length}');
        
        _debugTabInfo();
        _debugDataState();
        
        // Force UI update
        update();
      } else {
        print('⚠️ No data available, loading fresh data...');
        // If no data, load fresh data
        getAuctionCatalogueData(fromTap: true);
      }
    } catch (e) {
      print('❌ Error updating filters: $e');
    }
  }
  
  void clearAllFilters() {
    try {
      print('🧹 Clearing all filters...');
      
      // Clear basic filters
      selectedCategory.value = 'All';
      selectedFilter.value = 'All';
      searchController.clear();
      searchQuery.value = '';
      
      // Clear month/year selections
      selectedValueOfMonthCalendar.value = 'All';
      selectedValueOfYearCalendar.value = 'All';
      selectedValueOfMonthResult.value = 'All';
      selectedValueOfYearResult.value = 'All';
      
      // Close dropdowns
      isCalendarDropdownOpen.value = false;
      isResultDropdownOpen.value = false;
      openDropdown.value = '';
      
      print('✅ Cleared all filters including month/year selections');
      
      // Update filters to show all data
      updateFilters();
      
    } catch (e) {
      print('❌ Error clearing all filters: $e');
    }
  }
  
  // Load categories
  void _loadCategories() {
    try {
      categories.value = [
        'All',
        'Modern Independents',
        'Vintage Watches',
        'Pocket Watches',
      ];
    } catch (e) {
      print('Error loading categories: $e');
    }
  }
  
  // Load filters
  void _loadFilters() {
    try {
      filters.value = [
        'All',
        'Upcoming',
        'Live',
        'Past',
      ];
    } catch (e) {
      print('Error loading filters: $e');
    }
  }
  
  // API Methods from original controller
  
  // Get Auction Data by Status
  Future<void> getAuctionData(String? auctionStatus, String? categoryId, String? searchBrand, {bool fromTap = false}) async {
    try {
      isActive.value = true;
      isLoading.value = true;
      
      if (fromTap) {
        auctions.clear();
        currentPage.value = 1;
      }
      
      int items = isShowAll.value ? 1000 : 9;
      final headers = await _getAuthHeaders();
      
      final map = {
        if (categoryId != null && categoryId.isNotEmpty) "categoryId": categoryId,
        "includeNullBids": false,
      };
      
      final response = await _dio.get(
        '$baseUri/auction/by-status/?page=${currentPage.value}&items=$items&auctionStatus=$auctionStatus&searchBrand=$searchBrand&filter=${jsonEncode(map)}',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['data'] != null && data['data']['auctions'] != null) {
          final List<dynamic> auctionList = data['data']['auctions'];
          
          if (currentPage.value == 1) {
            auctions.value = auctionList.cast<Map<String, dynamic>>();
          } else {
            auctions.addAll(auctionList.cast<Map<String, dynamic>>());
          }
          
          totalItems.value = data['data']['pageMeta']?['totalItems'] ?? 0;
          
          if (auctions.length >= totalItems.value) {
            isShowAll.value = true;
          } else {
            isShowAll.value = false;
          }
          
          update();
        }
      }
    } catch (e) {
      print('Error in getAuctionData: $e');
      Get.snackbar(
        'Error',
        'Failed to load auction data by status',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isActive.value = false;
      isLoading.value = false;
    }
  }
  
  // Filter auctions based on selected tab
  List<Map<String, dynamic>> _filterAuctionsByTab(List<Map<String, dynamic>> auctions, String tab) {
    try {
      print('🔍 Filtering ${auctions.length} auctions for tab: $tab');
      
      if (auctions.isEmpty) {
        print('⚠️ No auctions to filter');
        return [];
      }
      
      // Get current month/year selections based on tab
      String selectedMonth;
      String selectedYear;
      
      if (tab == 'calendar') {
        selectedMonth = selectedValueOfMonthCalendar.value;
        selectedYear = selectedValueOfYearCalendar.value;
      } else if (tab == 'result') {
        selectedMonth = selectedValueOfMonthResult.value;
        selectedYear = selectedValueOfYearResult.value;
      } else {
        // Default to 'All' for unknown tabs
        selectedMonth = 'All';
        selectedYear = 'All';
      }
      
      print('🔍 Filtering with month: $selectedMonth, year: $selectedYear');
      
      // Apply month/year filtering based on tab
      if (tab == 'calendar') {
        return _filterCalendarAuctionsByMonthYear(auctions, selectedMonth, selectedYear);
      } else if (tab == 'result') {
        return _filterResultAuctionsByMonthYear(auctions, selectedMonth, selectedYear);
      }
      
      print('🔍 Unknown tab "$tab", returning all ${auctions.length} auctions');
      return auctions; // Return all if tab is not recognized
    } catch (e) {
      print('❌ Error filtering auctions by tab: $e');
      // Return all auctions as fallback on error
      return auctions;
    }
  }

  // Debug method to track data state
  void _debugDataState() {
    print('🔍 DEBUG DATA STATE:');
    print('   - auctionsCatalogueList: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay: ${filteredAuctionsForDisplay.length}');
    print('   - selectedTab: ${selectedTab.value}');
    print('   - isLoading: ${isLoading.value}');
    print('   - isActive: ${isActive.value}');
    if (filteredAuctionsForDisplay.isNotEmpty) {
      print('   - First filtered item: ${filteredAuctionsForDisplay.first['title'] ?? 'No title'}');
    }
  }
  
  // Force refresh display data
  void refreshDisplayData() {
    if (auctionsCatalogueList.isNotEmpty) {
      List<Map<String, dynamic>> filteredAuctions = _filterAuctionsByTab(auctionsCatalogueList, selectedTab.value);
      filteredAuctionsForDisplay.value = filteredAuctions;
      auctions.value = filteredAuctions;
      print('🔄 Refreshed display data: ${filteredAuctions.length} items');
      update();
    }
  }

  // Calculate auction status based on dates (same logic as UI)
  String _calculateAuctionStatus(Map<String, dynamic> auction) {
    try {
      // TEMPORARY: Return a default status to test if date parsing is the issue
      // return 'Upcoming';
      
      DateTime now = DateTime.now();
      DateTime? startDate = auction['auctionStartDate'] != null 
          ? DateTime.parse(auction['auctionStartDate']) 
          : null;
      DateTime? endDate = auction['auctionEndDate'] != null 
          ? DateTime.parse(auction['auctionEndDate']) 
          : null;

      print('🔍 Status calculation for ${auction['title'] ?? 'No title'}:');
      print('   - startDate: $startDate');
      print('   - endDate: $endDate');
      print('   - now: $now');

      if (startDate != null && endDate != null) {
        if (startDate.isBefore(now) && endDate.isAfter(now)) {
          print('   - Status: Live');
          return 'Live';
        } else if (startDate.isAfter(now)) {
          print('   - Status: Upcoming');
          return 'Upcoming';
        } else if (endDate.isBefore(now)) {
          print('   - Status: Past');
          return 'Past';
        }
      }
      
      // Fallback to the status from API if date calculation fails
      String fallbackStatus = auction['status'] ?? 'Upcoming';
      print('   - Status: $fallbackStatus (fallback)');
      return fallbackStatus;
    } catch (e) {
      print('Error calculating auction status: $e');
      return auction['status'] ?? 'Upcoming';
    }
  }

  // Get Auction Catalogue Data - Now uses optimized implementation
  Future<void> getAuctionCatalogueData({bool fromTap = false, String? searchBrand}) async {
    // Use optimized implementation for better performance
    return await getAuctionCatalogueDataOptimized(fromTap: fromTap, searchBrand: searchBrand);
  }
  

  
  // Get Auction Catalogue Data By ID
  Future<void> getAuctionCatalogueDataById({
    int? id,
    String? categoryId,
    String? searchBrand,
    bool fromTap = false,
    bool loadMore = false,
    bool showAll = false,
  }) async {
    try {
      print('Starting getAuctionCatalogueDataById...');
      print('Parameters: id=$id, categoryId=$categoryId, searchBrand=$searchBrand, fromTap=$fromTap, loadMore=$loadMore, showAll=$showAll');
      
      // Input validation
      if (id == null || id <= 0) {
        printMyLog('Invalid auction ID provided: $id');
        Get.snackbar(
          'Error',
          'Invalid auction ID provided',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      
      // Check cache first (only for fresh loads, not pagination)
      if (!loadMore && fromTap) {
        final cacheKey = _getCacheKey(id, categoryId ?? '', searchBrand ?? '');
        if (_isCacheValid(cacheKey)) {
          print('Using cached data for key: $cacheKey');
          final cachedData = _categoryCache[cacheKey]!;
          
          print('Debug: Cached data structure:');
          print('Length: ${cachedData.length}');
          if (cachedData.isNotEmpty) {
            print('   First item keys: ${cachedData.first.keys.toList()}');
            print('   First item assetEdition: ${cachedData.first['assetEdition']}');
          }
          
          // Set loading state briefly for UI feedback
          isAssetsLoading.value = true;
          await Future.delayed(Duration(milliseconds: 300)); // Brief loading animation
          
          // Apply cached data
          auctionsCatalogueListById.value = List.from(cachedData);
          assetsData.value = List.from(cachedData);
          isShowingAssets.value = true;
          isAssetsLoading.value = false;
          
          print('Loaded ${cachedData.length} items from cache');
          print('Debug: assetsData length after cache load: ${assetsData.length}');
          
          // Show success message
          Get.snackbar(
            'Success',
            'Data loaded from cache',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: Duration(seconds: 1),
          );
          
          return; // Exit early with cached data
        } else {
          print('Cache miss or expired for key: $cacheKey');
        }
      }
      
      isActive.value = true;
      isLoading.value = true;
      isAssetsLoading.value = true;
      
      // Only clear data if this is a fresh load (not pagination) and not from a category tap
      if (!loadMore && currentPage.value == 1) {
        print('Clearing data for fresh load');
        auctionsCatalogueListById.clear();
        assetsData.clear();
        isShowAll.value = showAll;
      }
      
      // int items = isShowAll.value ? 1000 : 10;
      int items = 1000;  
      final headers = await _getAuthHeaders();
      
      final map = {
        if (categoryId != null && categoryId.isNotEmpty) "categoryId": categoryId,
        "includeNullBids": false,
      };
      
      final url = '$baseUri/auctionCatalogue/$id/assets?page=${currentPage.value}&items=$items&searchBrand=$searchBrand&filter=${jsonEncode(map)}';
      print('Making API call to: $url');
        // var url = "$baseUri/auctionCatalogue/$id/assets?page=${currentPage.value}&items=$items&searchBrand=$searchBrand&filter=${jsonEncode(map)}";
    
      final response = await _dio.get(
        url,
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500, // Accept all status codes less than 500
          sendTimeout: Duration(seconds: 60), // Increased timeout for assets
          receiveTimeout: Duration(seconds: 60), // Increased timeout for assets
        ),
      );
      
      print('Response status: ${response.statusCode}');
      print('Response data: getAuctionCatalogueDataById ${response.data}');
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // Try to parse using the model first
        try {
          final auctionModel = AuctionCatalogueModel.fromJson(data);
          print('Parsed model - message: ${auctionModel.message}');
          print('Parsed model - data: ${auctionModel.data}');
          
          if (auctionModel.data != null && auctionModel.data!.rows != null && auctionModel.data!.rows!.isNotEmpty) {
            print('Found ${auctionModel.data!.rows!.length} items in rows');
            
            if (currentPage.value == 1) {
              // Convert Row objects to Map<String, dynamic> with original auction screen structure
              final List<Map<String, dynamic>> auctionList = auctionModel.data!.rows!.map((row) {
                return {
                  'id': row.id,
                  'auctionId': row.auctionId,
                  'lotNumber': row.lotNumber,
                  'minPrice': row.minPrice,
                  'maxPrice': row.maxPrice,
                  'endTime': row.endTime?.toIso8601String(),
                  'status': row.status,
                  'bidAmount': row.bidAmount?.toString() ?? '0',
                  'reservePrice': row.reservePrice?.toString(),
                  'currentBidData': row.currentBidData != null ? {
                    'bidAmount': row.currentBidData!.bidAmount?.toString(),
                    'upperLimit': row.currentBidData!.upperLimit?.toString(),
                  } : null,
                  'assetEdition': {
                    'assetsData': {
                      'id': row.assetEdition?.assetsData?.id,
                      'name': row.assetEdition?.assetsData?.name ?? 'No Title',
                      'year': row.assetEdition?.assetsData?.year,
                      'refNo': row.assetEdition?.assetsData?.refNo,
                      'refName': row.assetEdition?.assetsData?.refName ?? 'No Location',
                      'thumbnailUrl': row.assetEdition?.assetsData?.thumbnailUrl ?? row.assetEdition?.assetsData?.mainAssetUrl,
                    }
                  },
                  'auctionStartDate': row.startTime?.toIso8601String(),
                  'auctionEndDate': row.endTime?.toIso8601String(),
                  'totalSale': row.bidAmount?.toString() ?? '0',
                  'clickable': true,
                  'createdAt': row.createdAt?.toIso8601String(),
                  'updatedAt': row.updatedAt?.toIso8601String(),
                };
              }).toList();
              
              auctionsCatalogueListById.value = auctionList;
              
              // Populate assets data for GridView display
              assetsData.value = auctionList;
              isShowingAssets.value = true;
              print('✅ Assets data loaded: ${assetsData.length} items');
              
              // Reset pagination when new data is loaded
              resetAssetPagination();
              
              // Also populate the variables that the UI is checking
              auctionsCatalogueList.value = auctionList;
              filteredAuctionsForDisplay.value = auctionList;
              print('✅ UI variables populated: auctionsCatalogueList=${auctionsCatalogueList.length}, filteredAuctionsForDisplay=${filteredAuctionsForDisplay.length}');
              
              // Cache the data for future use (only for fresh loads)
              if (fromTap && currentPage.value == 1) {
                final cacheKey = _getCacheKey(id!, categoryId ?? '', searchBrand ?? '');
                _categoryCache[cacheKey] = List.from(auctionList);
                _cacheTimestamps[cacheKey] = DateTime.now();
                print('💾 Cached data for key: $cacheKey (${auctionList.length} items)');
                print('🔍 Debug: Storing data structure:');
                print('   Length: ${auctionList.length}');
                if (auctionList.isNotEmpty) {
                  print('   First item keys: ${auctionList.first.keys.toList()}');
                  print('   First item assetEdition: ${auctionList.first['assetEdition']}');
                }
              }
              
              // Show success message only for fresh loads
              if (fromTap && currentPage.value == 1) {
                Get.snackbar(
                  'Success',
                  'Assets data loaded successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  duration: Duration(seconds: 2),
                );
              }
            } else {
              // Convert Row objects to Map<String, dynamic> for pagination (matching original structure)
              final List<Map<String, dynamic>> auctionList = auctionModel.data!.rows!.map((row) {
                return {
                  'id': row.id,
                  'auctionId': row.auctionId,
                  'lotNumber': row.lotNumber,
                  'minPrice': row.minPrice,
                  'maxPrice': row.maxPrice,
                  'endTime': row.endTime?.toIso8601String(),
                  'status': row.status,
                  'bidAmount': row.bidAmount?.toString() ?? '0',
                  'reservePrice': row.reservePrice?.toString(),
                  'currentBidData': row.currentBidData != null ? {
                    'bidAmount': row.currentBidData!.bidAmount?.toString(),
                    'upperLimit': row.currentBidData!.upperLimit?.toString(),
                  } : null,
                  'assetEdition': {
                    'assetsData': {
                      'id': row.assetEdition?.assetsData?.id,
                      'name': row.assetEdition?.assetsData?.name ?? 'No Title',
                      'year': row.assetEdition?.assetsData?.year,
                      'refNo': row.assetEdition?.assetsData?.refNo,
                      'refName': row.assetEdition?.assetsData?.refName ?? 'No Location',
                      'thumbnailUrl': row.assetEdition?.assetsData?.thumbnailUrl ?? row.assetEdition?.assetsData?.mainAssetUrl,
                    }
                  },
                  'auctionStartDate': row.startTime?.toIso8601String(),
                  'auctionEndDate': row.endTime?.toIso8601String(),
                  'totalSale': row.bidAmount?.toString() ?? '0',
                  'clickable': true,
                  'createdAt': row.createdAt?.toIso8601String(),
                  'updatedAt': row.updatedAt?.toIso8601String(),
                };
              }).toList();
              
              auctionsCatalogueListById.addAll(auctionList);
            }
            
            totalItems.value = auctionModel.data!.count ?? 0;
            print('📈 Total items: $totalItems');
            
            if (auctionsCatalogueListById.length >= totalItems.value) {
              isShowAll.value = true;
            } else {
              isShowAll.value = false;
            }
            
            update();
            print('✅ Successfully loaded ${auctionsCatalogueListById.length} auction items');
          } else {
            print('⚠️ No data found in model response');
            print('📊 Data structure: ${auctionModel.data}');
            print('📊 Rows: ${auctionModel.data?.rows}');
            
            // Only clear data if this is a fresh load and no data was found
            if (currentPage.value == 1) {
              auctionsCatalogueListById.clear();
              assetsData.clear();
              isShowingAssets.value = false;
            }
            
            // Show no data message only for fresh loads
            if (fromTap && currentPage.value == 1) {
              // Get.snackbar(
              //   'No Data',
              //   'No assets found for this auction',
              //   snackPosition: SnackPosition.BOTTOM,
              //   backgroundColor: Colors.orange,
              //   colorText: Colors.white,
              //   duration: Duration(seconds: 3),
              // );
            }
          }
        } catch (modelError) {
          print('❌ Error parsing with model: $modelError');
          print('🔄 Falling back to manual parsing...');
          
          // Fallback to manual parsing based on actual API response structure
          if (data['data'] != null && data['data']['rows'] != null) {
            final List<dynamic> auctionList = data['data']['rows'];
            print('📊 Found ${auctionList.length} items in rows');
            
            if (currentPage.value == 1) {
              // Map the raw API response to match original auction screen structure
              final List<Map<String, dynamic>> mappedList = auctionList.map((item) {
                return {
                  'id': item['id'],
                  'auctionId': item['auctionId'],
                  'lotNumber': item['lotNumber'],
                  'minPrice': item['minPrice'],
                  'maxPrice': item['maxPrice'],
                  'endTime': item['endTime'],
                  'status': item['status'],
                  'bidAmount': item['bidAmount']?.toString() ?? '0',
                  'reservePrice': item['reservePrice']?.toString(),
                  'currentBidData': item['currentBidData'],
                  'assetEdition': {
                    'assetsData': {
                      'id': item['assetEdition']?['assetsData']?['id'],
                      'name': item['assetEdition']?['assetsData']?['name'] ?? 'No Title',
                      'year': item['assetEdition']?['assetsData']?['year'],
                      'refNo': item['assetEdition']?['assetsData']?['refNo'],
                      'refName': item['assetEdition']?['assetsData']?['refName'] ?? 'No Location',
                      'thumbnailUrl': item['assetEdition']?['assetsData']?['thumbnailUrl'] ?? item['assetEdition']?['assetsData']?['mainAssetUrl'],
                    }
                  },
                  'auctionStartDate': item['startTime'],
                  'auctionEndDate': item['endTime'],
                  'totalSale': item['bidAmount']?.toString() ?? '0',
                  'clickable': true,
                  'createdAt': item['createdAt'],
                  'updatedAt': item['updatedAt'],
                };
              }).toList();
              
              auctionsCatalogueListById.value = mappedList;
              
              // Populate assets data for GridView display
              assetsData.value = mappedList;
              isShowingAssets.value = true;
              print('✅ Assets data loaded (fallback): ${assetsData.length} items');
              
              // Reset pagination when new data is loaded
              resetAssetPagination();
              
              // Also populate the variables that the UI is checking
              auctionsCatalogueList.value = mappedList;
              filteredAuctionsForDisplay.value = mappedList;
              print('✅ UI variables populated (fallback): auctionsCatalogueList=${auctionsCatalogueList.length}, filteredAuctionsForDisplay=${filteredAuctionsForDisplay.length}');
              
              // Cache the data for future use (only for fresh loads)
              if (fromTap && currentPage.value == 1) {
                final cacheKey = _getCacheKey(id!, categoryId ?? '', searchBrand ?? '');
                _categoryCache[cacheKey] = List.from(mappedList);
                _cacheTimestamps[cacheKey] = DateTime.now();
                print('💾 Cached data for key: $cacheKey (${mappedList.length} items)');
                print('🔍 Debug: Storing data structure (fallback):');
                print('   Length: ${mappedList.length}');
                if (mappedList.isNotEmpty) {
                  print('   First item keys: ${mappedList.first.keys.toList()}');
                  print('   First item assetEdition: ${mappedList.first['assetEdition']}');
                }
              }
              
              // Show success message only for fresh loads
              if (fromTap && currentPage.value == 1) {
                Get.snackbar(
                  'Success',
                  'Assets data loaded successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  duration: Duration(seconds: 2),
                );
              }
            } else {
              // Map for pagination (matching original structure)
              final List<Map<String, dynamic>> mappedList = auctionList.map((item) {
                return {
                  'id': item['id'],
                  'auctionId': item['auctionId'],
                  'lotNumber': item['lotNumber'],
                  'minPrice': item['minPrice'],
                  'maxPrice': item['maxPrice'],
                  'endTime': item['endTime'],
                  'status': item['status'],
                  'bidAmount': item['bidAmount']?.toString() ?? '0',
                  'reservePrice': item['reservePrice']?.toString(),
                  'currentBidData': item['currentBidData'],
                  'assetEdition': {
                    'assetsData': {
                      'id': item['assetEdition']?['assetsData']?['id'],
                      'name': item['assetEdition']?['assetsData']?['name'] ?? 'No Title',
                      'year': item['assetEdition']?['assetsData']?['year'],
                      'refNo': item['assetEdition']?['assetsData']?['refNo'],
                      'refName': item['assetEdition']?['assetsData']?['refName'] ?? 'No Location',
                      'thumbnailUrl': item['assetEdition']?['assetsData']?['thumbnailUrl'] ?? item['assetEdition']?['assetsData']?['mainAssetUrl'],
                    }
                  },
                  'auctionStartDate': item['startTime'],
                  'auctionEndDate': item['endTime'],
                  'totalSale': item['bidAmount']?.toString() ?? '0',
                  'clickable': true,
                  'createdAt': item['createdAt'],
                  'updatedAt': item['updatedAt'],
                };
              }).toList();
              
              auctionsCatalogueListById.addAll(mappedList);
            }
            
            totalItems.value = data['data']['count'] ?? 0;
            print('📈 Total items: $totalItems');
            
            if (auctionsCatalogueListById.length >= totalItems.value) {
              isShowAll.value = true;
            } else {
              isShowAll.value = false;
            }
            
            update();
            print('✅ Successfully loaded ${auctionsCatalogueListById.length} auction items (manual parsing)');
          } else {
            print('❌ No data found in response');
            print('📊 Response structure: $data');
            
            // Only clear data if this is a fresh load and no data was found
            if (currentPage.value == 1) {
              auctionsCatalogueListById.clear();
              assetsData.clear();
              isShowingAssets.value = false;
            }
            
            // Show no data message only for fresh loads
            if (fromTap && currentPage.value == 1) {
              Get.snackbar(
                'No Data',
                'No assets found for this auction',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.orange,
                colorText: Colors.white,
                duration: Duration(seconds: 3),
              );
            }
          }
        }
      } else {
        // Enterprise-level error handling for different status codes
        String errorMessage = 'Unknown error occurred';
        
        switch (response.statusCode) {
          case 400:
            errorMessage = 'Bad request - Invalid parameters provided';
            break;
          case 401:
            errorMessage = 'Unauthorized - Please login again';
            break;
          case 403:
            errorMessage = 'Forbidden - Access denied';
            break;
          case 404:
            errorMessage = 'Auction not found - The requested auction does not exist';
            break;
          case 500:
            errorMessage = 'Server error - Please try again later';
            break;
          default:
            errorMessage = 'Request failed with status: ${response.statusCode}';
        }
        
        print('❌ API call failed: $errorMessage');
        print('📊 Response: ${response.data}');
        
        // Only clear data on error if this is a fresh load
        if (currentPage.value == 1) {
          auctionsCatalogueListById.clear();
          assetsData.clear();
          isShowingAssets.value = false;
        }
        
        // Show error message only for fresh loads
        if (fromTap && currentPage.value == 1) {
          Get.snackbar(
            'Error',
            errorMessage,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
          );
        }
      }
    } catch (e) {
      print('❌ Error in getAuctionCatalogueDataById: $e');
      print('🔍 Stack trace: ${StackTrace.current}');
      
      // Only clear data on error if this is a fresh load
      if (currentPage.value == 1) {
        auctionsCatalogueListById.clear();
        assetsData.clear();
        isShowingAssets.value = false;
      }
      
      String errorMessage = 'Failed to load auction details';
      
      if (e is DioException) {
        switch (e.type) {
          case DioExceptionType.connectionTimeout:
            errorMessage = 'Connection timeout - Server is taking too long to respond. Please try again in a moment.';
            break;
          case DioExceptionType.sendTimeout:
            errorMessage = 'Request timeout - Server is taking too long to respond. Please try again in a moment.';
            break;
          case DioExceptionType.receiveTimeout:
            errorMessage = 'Response timeout - Server is taking too long to respond. Please try again in a moment.';
            break;
          case DioExceptionType.badResponse:
            errorMessage = 'Server error - Please try again later';
            break;
          case DioExceptionType.cancel:
            errorMessage = 'Request cancelled';
            break;
          case DioExceptionType.connectionError:
            errorMessage = 'Connection error - Please check your internet connection';
            break;
          default:
            errorMessage = 'Network error - Please try again';
        }
      }
      
      // Show error message only for fresh loads
      if (fromTap && currentPage.value == 1) {
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 4),
        );
      }
    } finally {
      isActive.value = false;
      isLoading.value = false;
      isAssetsLoading.value = false;
      update(); // Ensure UI updates
      print('🏁 Finished getAuctionCatalogueDataById');
    }
  }
  
  // Get Auction Carousals Data with retry mechanism
  Future<void> getAuctionCaraousalsData() async {
    int retryCount = 0;
    const maxRetries = 3;
    
    while (retryCount < maxRetries) {
      try {
        print('🔄 Attempting carousel data fetch (attempt ${retryCount + 1}/$maxRetries)');
        await getAuctionCaraousalsDataOptimized();
        return; // Success, exit retry loop
      } catch (e) {
        retryCount++;
        print('❌ Carousel data fetch failed (attempt $retryCount/$maxRetries): $e');
        
        if (retryCount >= maxRetries) {
          print('❌ Carousel data fetch failed after $maxRetries attempts');
          Get.snackbar(
            'Connection Issue',
            'Unable to load carousel data. Please check your connection and try again.',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          // Wait before retrying
          await Future.delayed(Duration(seconds: 2 * retryCount));
        }
      }
    }
  }
  
  // Get Category List Data with retry mechanism
  Future<void> getCategoryListData() async {
    int retryCount = 0;
    const maxRetries = 3;
    
    while (retryCount < maxRetries) {
      try {
        print('🔄 Attempting category data fetch (attempt ${retryCount + 1}/$maxRetries)');
        final headers = await _getAuthHeaders();
        
        final response = await _dio.get(
          '$baseUri/category?page=1&items=10&filter=${jsonEncode({"type": "buy"})}',
          options: Options(
            headers: headers,
            sendTimeout: Duration(seconds: 60), // Increased timeout
            receiveTimeout: Duration(seconds: 60), // Increased timeout
          ),
        );
        
        if (response.statusCode == 200) {
          final data = response.data;
          
          if (data['data'] != null && data['data']['categoryList'] != null) {
            final List<dynamic> categoryListData = data['data']['categoryList'];
            categoryList.value = categoryListData.cast<Map<String, dynamic>>();
            update();
          }
        }
        return; // Success, exit retry loop
      } catch (e) {
        retryCount++;
        print('❌ Category data fetch failed (attempt $retryCount/$maxRetries): $e');
        
        if (retryCount >= maxRetries) {
          print('❌ Category data fetch failed after $maxRetries attempts');
          Get.snackbar(
            'Connection Issue',
            'Unable to load category data. Please check your connection and try again.',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          // Wait before retrying
          await Future.delayed(Duration(seconds: 2 * retryCount));
        }
      }
    }
  }
  
  // Get Brand Name
  Future<void> getBrandName() async {
    try {
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/brand',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['data'] != null && data['data']['brands'] != null) {
          final List<dynamic> brandListData = data['data']['brands'];
          brandList.value = brandListData.cast<Map<String, dynamic>>();
          update();
        }
      }
    } catch (e) {
      print('Error in getBrandName: $e');
    }
  }
  
  // Get Auction All Counts
  Future<void> getAuctionAllCountsCall(String? searchBrandName) async {
    try {
      final response = await _dio.get(
        '$baseUri/auction/all/counts?searchBrand=$searchBrandName',
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        // Handle counts data
        print('Auction counts: $data');
      }
    } catch (e) {
      print('Error in getAuctionAllCountsCall: $e');
    }
  }
  
  // Get Auction Lot Number Call
  Future<void> getAuctionLotNumberCall(String? auctionStatus) async {
    try {
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/auction/by-status/lotNumber?auctionStatus=$auctionStatus',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        // Handle lot number data
        print('Auction lot numbers: $data');
      }
    } catch (e) {
      print('Error in getAuctionLotNumberCall: $e');
    }
  }
  
  // Get Current Page Lot Number Call
  Future<void> getCurrentPageLotNumberCall(String? auctionID, String? currentLotNo, String? id) async {
    try {
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/auction/current/page/lotNumber?auctionID=$auctionID&currentLotNo=$currentLotNo',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        // Handle current page lot number data
        print('Current page lot number: $data');
        
        // Navigate to product page if needed
        // Get.to(() => ProductPageMobileRegister(
        //   id: id,
        //   auctionId: auctionID,
        //   currentLotNumber: currentLotNo,
        // ));
      }
    } catch (e) {
      print('Error in getCurrentPageLotNumberCall: $e');
    }
  }
  
  // Toggle Widget
  void toggleWidget() {
    // Implementation for toggling widget visibility
    update();
  }
  
  // Reset Widget
  void resetWidget() {
    // Implementation for resetting widget state
    update();
  }
  
  // Update Price
  void updatePrice(int increment) {
    // Implementation for updating price
    update();
  }
  
  // Update Max Price
  void updateMaxPrice(int maxvalue) {
    // Implementation for updating max price
    update();
  }
  
  // Scroll to Tab Position
  void scrollToTabPosition(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }
  
  // Load more auctions (pagination)
  Future<void> loadMoreAuctions() async {
    if (!hasMoreData.value || isLoading.value || isAuctionListLoading.value) {
      print('🔄 Pagination blocked: hasMoreData=${hasMoreData.value}, isLoading=${isLoading.value}, isAuctionListLoading=${isAuctionListLoading.value}');
      return;
    }
    
    print('🔄 Loading more auctions - page ${currentPage.value + 1}');
    currentPage.value++;
    
    try {
      await getAuctionCatalogueDataOptimized(fromTap: false);
      
      // After loading more data, apply filtering to the entire dataset
      print('🔍 Applying filtering after pagination for tab: ${selectedTab.value}');
      await _updateFilteredAuctions();
      
      print('✅ Pagination completed successfully');
    } catch (e) {
      print('❌ Error in pagination: $e');
      // Reset page if there's an error
      currentPage.value--;
    }
  }
  
  // Refresh auctions
  Future<void> refreshAuctions() async {
    currentPage.value = 1;
    hasMoreData.value = true;
    await getAuctionCatalogueData(fromTap: true);
  }
  
  // Reset pagination state
  void resetPaginationState() {
    currentPage.value = 1;
    hasMoreData.value = true;
    print('🔄 Pagination state reset');
  }
  
  // Update category filter
  void updateCategoryFilter(String category) {
    try {
      selectedCategory.value = category;
      getAuctionCatalogueData(fromTap: true);
    } catch (e) {
      print('Error updating category filter: $e');
    }
  }
  
  // Update filter
  void updateFilter(String filter) {
    try {
      selectedFilter.value = filter;
      getAuctionCatalogueData(fromTap: true);
    } catch (e) {
      print('Error updating filter: $e');
    }
  }
  
  // Clear search (Updated to use enhanced search)
  void clearSearch() {
    try {
      clearSearchEnhanced();
    } catch (e) {
      print('Error clearing search: $e');
    }
  }
  
  // Enhanced API Methods
  
  // Get Category List Data with Model
  Future<void> getCategoryListDataWithModel() async {
    try {
      isCategoryListData.value = true;
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/category?page=1&items=10&filter=${jsonEncode({"type": "buy"})}',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        categoryListModel.value = data;
        
        if (data['data'] != null && data['data']['categoryList'] != null) {
          final List<dynamic> categoryListData = data['data']['categoryList'];
          categoryList.value = categoryListData.cast<Map<String, dynamic>>();
        }
        
        isCategoryListData.value = false;
        update();
      }
    } catch (e) {
      print('Error in getCategoryListDataWithModel: $e');
      isCategoryListData.value = false;
    }
  }
  
  // Get Brand Name with Model
  Future<void> getBrandNameWithModel() async {
    try {
      isBrandsName.value = true;
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/brand',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        brandNameModel.value = data;
        
        if (data['data'] != null && data['data']['brands'] != null) {
          final List<dynamic> brandListData = data['data']['brands'];
          brandList.value = brandListData.cast<Map<String, dynamic>>();
        }
        
        isBrandsName.value = false;
        update();
      }
    } catch (e) {
      print('Error in getBrandNameWithModel: $e');
      isBrandsName.value = false;
    }
  }
  
  // Get Auction All Counts with Model
  Future<void> getAuctionAllCountsCallWithModel(String? searchBrandName) async {
    try {
      isAuctionAllCounts.value = true;
      
      final response = await _dio.get(
        '$baseUri/auction/all/counts?searchBrand=$searchBrandName',
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        auctionAllCountsModel.value = data;
        isAuctionAllCounts.value = false;
        update();
      }
    } catch (e) {
      print('Error in getAuctionAllCountsCallWithModel: $e');
      isAuctionAllCounts.value = false;
    }
  }
  
  // Get Current Page Lot Number with Model
  Future<void> getCurrentPageLotNumberCallWithModel(String? auctionID, String? currentLotNo, String? id) async {
    try {
      isCurrentPageLotNumber.value = true;
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/auction/current/page/lotNumber?auctionID=$auctionID&currentLotNo=$currentLotNo',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        currentPageLotNumberModel.value = data;
        isCurrentPageLotNumber.value = false;
        
        // Navigate to product page if data exists
        if (data['data'] != null) {
          // Uncomment when ProductPageMobileRegister is available
          // Get.to(() => ProductPageMobileRegister(
          //   id: id,
          //   auctionId: auctionID,
          //   currentLotNumber: currentLotNo,
          // ));
        }
        
        update();
      }
    } catch (e) {
      print('Error in getCurrentPageLotNumberCallWithModel: $e');
      isCurrentPageLotNumber.value = false;
    }
  }
  
  // Get Auction Lot Number with Model
  Future<void> getAuctionLotNumberCallWithModel(String? auctionStatus) async {
    try {
      isLotNumber.value = true;
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/auction/by-status/lotNumber?auctionStatus=$auctionStatus',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        auctionModel.value = data;
        
        // Sort lot numbers if data exists
        if (data['data'] != null && data['data'] is List) {
          final List<dynamic> sortedData = List.from(data['data']);
          sortedData.sort((a, b) {
            final lotA = int.tryParse(a['lotNumber']?.toString() ?? '') ?? double.infinity.toInt();
            final lotB = int.tryParse(b['lotNumber']?.toString() ?? '') ?? double.infinity.toInt();
            return lotA.compareTo(lotB);
          });
          data['data'] = sortedData;
        }
        
        isLotNumber.value = false;
        update();
      }
    } catch (e) {
      print('Error in getAuctionLotNumberCallWithModel: $e');
      isLotNumber.value = false;
    }
  }
  
  // Enhanced Carousel Data with Model
  Future<void> getAuctionCaraousalsDataWithModel() async {
    try {
      isActive.value = true;
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/caraousal/public?type=auction',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['data'] != null) {
          final List<dynamic> carouselList = data['data'];
          auctionsCaraousalsList.value = carouselList.cast<Map<String, dynamic>>();
          
          // Update carousel items with real data
          if (carouselList.isNotEmpty) {
            carouselItems.value = carouselList.map((item) => {
              'imageUrl': item['imageUrl'] ?? 'https://via.placeholder.com/300x200',
              'imageUrl1': item['imageUrl1'] ?? 'https://via.placeholder.com/300x200',
              'heading': item['heading'] ?? 'Auction',
              'text': item['text'] ?? 'Discover amazing items',
              'buttonText': item['buttonText'] ?? 'Learn More',
              'auctionRegistrationUrl': item['auctionRegistrationUrl'] ?? '',
            }).toList();
          }
          
          update();
        }
      }
    } catch (e) {
      print('Error in getAuctionCaraousalsDataWithModel: $e');
    } finally {
      isActive.value = false;
    }
  }
  
  // Auction Catalogue Data with Backup
  Future<void> getAuctionCatalogueDataByIdWithBackup({
    int? id,
    String? categoryId,
    String? searchBrand,
    bool fromTap = false,
    bool loadMore = false,
    bool showAll = false,
    bool fetchSameCount = false,
  }) async {
    try {
      print('🚀 Starting getAuctionCatalogueDataByIdWithBackup...');
      print('📋 Parameters: id=$id, categoryId=$categoryId, searchBrand=$searchBrand, fromTap=$fromTap, loadMore=$loadMore, showAll=$showAll');
      
      isActive.value = true;
      
      if (fromTap || !loadMore) {
        auctionsCatalogueListById.clear();
        currentPage.value = 1;
        isShowAll.value = showAll;
      }
      
      // Always fetch all items for filtering purposes, but display based on pagination
      int items = 1000; // Fetch all items from server
      final headers = await _getAuthHeaders();
      
      final map = {
        if (categoryId != null && categoryId.isNotEmpty) "categoryId": categoryId,
        "includeNullBids": false,
      };
      
      final url = '$baseUri/auctionCatalogue/$id/assets?page=${currentPage.value}&items=$items&searchBrand=$searchBrand&filter=${jsonEncode(map)}';
      print('🌐 Making API call to: $url');
      
      final response = await _dio.get(
        url,
        options: Options(headers: headers),
      );
      
      print('✅ Response status: ${response.statusCode}');
      print('📦 Response data: ${response.data}');
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // Try to parse using the model first
        try {
          final auctionModel = AuctionCatalogueModel.fromJson(data);
          print('📊 Parsed model - message: ${auctionModel.message}');
          print('📊 Parsed model - data: ${auctionModel.data}');
          
          if (auctionModel.data != null && auctionModel.data!.rows != null && auctionModel.data!.rows!.isNotEmpty) {
            print('✅ Found ${auctionModel.data!.rows!.length} items in rows');
            
            if (currentPage.value == 1) {
              // Convert Row objects to Map<String, dynamic>
              final List<Map<String, dynamic>> auctionList = auctionModel.data!.rows!.map((row) => {
                'id': row.id,
                'auctionId': row.auctionId,
                'title': row.assetEdition?.assetsData?.name ?? 'No Title',
                'description': row.assetEdition?.assetsData?.description ?? 'No Description',
                'imageUrl': row.assetEdition?.assetsData?.thumbnailUrl ?? row.assetEdition?.assetsData?.mainAssetUrl,
                'location': row.assetEdition?.assetsData?.refName ?? 'No Location',
                'auctionStartDate': row.startTime?.toIso8601String(),
                'auctionEndDate': row.endTime?.toIso8601String(),
                'status': row.status,
                'totalSale': row.bidAmount ?? '0',
                'clickable': true,
                'createdAt': row.createdAt?.toIso8601String(),
                'updatedAt': row.updatedAt?.toIso8601String(),
              }).toList();
              
              auctionsCatalogueListById.value = auctionList;
              // Create backup
              auctionsCatalogueListByIdBackup.value = List.from(auctionsCatalogueListById);
            } else {
              // Convert Row objects to Map<String, dynamic> for pagination
              final List<Map<String, dynamic>> auctionList = auctionModel.data!.rows!.map((row) => {
                'id': row.id,
                'auctionId': row.auctionId,
                'title': row.assetEdition?.assetsData?.name ?? 'No Title',
                'description': row.assetEdition?.assetsData?.description ?? 'No Description',
                'imageUrl': row.assetEdition?.assetsData?.thumbnailUrl ?? row.assetEdition?.assetsData?.mainAssetUrl,
                'location': row.assetEdition?.assetsData?.refName ?? 'No Location',
                'auctionStartDate': row.startTime?.toIso8601String(),
                'auctionEndDate': row.endTime?.toIso8601String(),
                'status': row.status,
                'totalSale': row.bidAmount ?? '0',
                'clickable': true,
                'createdAt': row.createdAt?.toIso8601String(),
                'updatedAt': row.updatedAt?.toIso8601String(),
              }).toList();
              
              auctionsCatalogueListById.addAll(auctionList);
            }
            
            totalValue.value = auctionModel.data!.count ?? 0;
            print('📈 Total items: $totalValue');
            
            if (auctionsCatalogueListById.length >= totalValue.value) {
              isShowAll.value = true;
            } else {
              isShowAll.value = false;
            }
            
            update();
            print('✅ Successfully loaded ${auctionsCatalogueListById.length} auction items with backup');
          } else {
            print('⚠️ No data found in model response');
            print('📊 Data structure: ${auctionModel.data}');
            print('📊 Rows: ${auctionModel.data?.rows}');
          }
        } catch (modelError) {
          print('❌ Error parsing with model: $modelError');
          print('🔄 Falling back to manual parsing...');
          
          // Fallback to manual parsing
          if (data['data'] != null && data['data']['list'] != null) {
            final List<dynamic> auctionList = data['data']['list'];
            print('📊 Found ${auctionList.length} items in list');
            
            if (currentPage.value == 1) {
              auctionsCatalogueListById.value = auctionList.cast<Map<String, dynamic>>();
              // Create backup
              auctionsCatalogueListByIdBackup.value = List.from(auctionsCatalogueListById);
            } else {
              auctionsCatalogueListById.addAll(auctionList.cast<Map<String, dynamic>>());
            }
            
            totalValue.value = data['data']['pageMeta']?['totalItems'] ?? 0;
            print('📈 Total items: $totalValue');
            
            if (auctionsCatalogueListById.length >= totalValue.value) {
              isShowAll.value = true;
            } else {
              isShowAll.value = false;
            }
            
            update();
            print('✅ Successfully loaded ${auctionsCatalogueListById.length} auction items with backup (manual parsing)');
          } else {
            print('❌ No data found in response');
            print('📊 Response structure: $data');
          }
        }
      } else {
        print('❌ API call failed with status: ${response.statusCode}');
        print('📊 Response: ${response.data}');
      }
    } catch (e) {
      print('❌ Error in getAuctionCatalogueDataByIdWithBackup: $e');
      print('🔍 Stack trace: ${StackTrace.current}');
      Get.snackbar(
        'Error',
        'Failed to load auction details: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isActive.value = false;
      print('🏁 Finished getAuctionCatalogueDataByIdWithBackup');
    }
  }
  
  // Load More Data
  Future<void> loadMoreData() async {
    if (!isLoading.value && hasMoreItems.value) {
      currentPage.value++;
      await getAuctionCatalogueData(fromTap: false);
    }
  }
  
  // Asset Display Pagination Methods
  void displayAllAssets() {
    showAllAssets.value = true;
    displayedAssetsCount.value = assetsData.length;
    print('🔄 Showing all ${assetsData.length} assets');
  }
  
  void loadMoreAssets() {
    if (displayedAssetsCount.value < assetsData.length) {
      final newCount = displayedAssetsCount.value + assetsPerPage.value;
      displayedAssetsCount.value = newCount > assetsData.length ? assetsData.length : newCount;
      print('🔄 Loaded more assets. Now showing ${displayedAssetsCount.value} of ${assetsData.length}');
    }
  }
  
  void resetAssetPagination() {
    displayedAssetsCount.value = 10;
    showAllAssets.value = false;
    print('🔄 Reset asset pagination to show 10 assets');
  }
  
  // Get the assets to display based on current pagination state
  List<Map<String, dynamic>> getDisplayAssets() {
    final bool useFiltered = isAssetFilterActive.value;
    final RxList<Map<String, dynamic>> rxSource = useFiltered ? filteredAssetsData : assetsData;
    
    if (showAllAssets.value) {
      return rxSource.toList();
    } else {
      return rxSource.take(displayedAssetsCount.value).toList();
    }
  }
  
  // Check if there are more assets to load
  bool get hasMoreAssetsToLoad {
    final bool useFiltered = isAssetFilterActive.value;
    final RxList<Map<String, dynamic>> rxSource = useFiltered ? filteredAssetsData : assetsData;
    return displayedAssetsCount.value < rxSource.length;
  }
  
  // Refresh Data
  Future<void> refreshData() async {
    currentPage.value = 1;
    isShowAll.value = false;
    await getAuctionCatalogueData(fromTap: true);
  }
  
  // Search with Debounce (Legacy - replaced by enhanced version)
  Timer? _searchTimer;
  void performSearchWithDebounceLegacy(String query) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 500), () {
      searchQuery.value = query;
      getAuctionCatalogueData(fromTap: true);
    });
  }
  
  // Clear Search (Enhanced)
  void clearSearchEnhanced() {
    searchQuery.value = '';
    searchController.clear();
    isSearchingController.clear();
    
    print('🔍 Clearing search for current view: showCatalogueAuctionWidget = ${showCatalogueAuctionWidget.value}');
    
    if (showCatalogueAuctionWidget.value) {
      // Restore original auction list
      filteredAuctionsForDisplay.value = auctionsCatalogueList;
      print('🔍 Restored ${auctionsCatalogueList.length} auction items');
    } else {
      // Restore original assets data
      if (auctionsCatalogueListById.isNotEmpty) {
        assetsData.value = auctionsCatalogueListById;
        print('🔍 Restored ${auctionsCatalogueListById.length} asset items');
      }
    }
    
    searchResultCount.value = 0;
    lastSearchQuery.value = '';
    isSearchActive.value = false;
    update();
  }
  
  // Enhanced Search Methods
  void performSearchWithDebounce(String query) {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(_searchDebounceDelay, () {
      _executeSearch(query);
    });
  }
  
  void _executeSearch(String query) async {
    try {
      isSearchLoading.value = true;
      isSearchActive.value = true;
      
      print('🔍 Executing search for: $query');
      print('🔍 Current view: showCatalogueAuctionWidget = ${showCatalogueAuctionWidget.value}');
      
      if (showCatalogueAuctionWidget.value) {
        // Search in auction list
        await _searchInAuctionList(query);
      } else {
        // Search in assets data
        await _searchInAssetsData(query);
      }
      
    } catch (e) {
      print('❌ Error in search execution: $e');
      _showSearchError(e.toString());
    } finally {
      isSearchLoading.value = false;
    }
  }
  
  Future<void> _searchInAuctionList(String query) async {
    print('🔍 Searching in auction list for: $query');
    
    // Filter the existing auction list
    List<Map<String, dynamic>> searchResults = auctionsCatalogueList.where((auction) {
      String title = (auction['title'] ?? '').toString().toLowerCase();
      String description = (auction['description'] ?? '').toString().toLowerCase();
      String auctionId = (auction['auctionId'] ?? '').toString().toLowerCase();
      
      return title.contains(query.toLowerCase()) ||
             description.contains(query.toLowerCase()) ||
             auctionId.contains(query.toLowerCase());
    }).toList();
    
    print('🔍 Found ${searchResults.length} results in auction list');
    
    // Update the filtered display
    filteredAuctionsForDisplay.value = searchResults;
    searchResultCount.value = searchResults.length;
    lastSearchQuery.value = query;
    update();
  }
  
  Future<void> _searchInAssetsData(String query) async {
    print('🔍 Searching in assets data for: $query');
    
    // Filter the existing assets data
    List<Map<String, dynamic>> searchResults = assetsData.where((asset) {
      // Extract data with proper fallbacks (matching UI logic)
      var assetEdition = asset['assetEdition'] as Map<String, dynamic>?;
      var assetsData = assetEdition?['assetsData'] as Map<String, dynamic>?;
      
      String title = (asset['title'] ?? '').toString().toLowerCase();
      String name = (assetsData?['name'] ?? asset['name'] ?? '').toString().toLowerCase();
      String description = (asset['description'] ?? '').toString().toLowerCase();
      String lotNumber = (asset['lotNumber'] ?? '').toString().toLowerCase();
      String auctionId = (asset['auctionId'] ?? '').toString().toLowerCase();
      String refNo = (assetsData?['refNo'] ?? asset['refNo'] ?? '').toString().toLowerCase();
      String refName = (assetsData?['refName'] ?? asset['location'] ?? asset['refName'] ?? '').toString().toLowerCase();
      String year = (assetsData?['year'] ?? asset['year'] ?? '').toString().toLowerCase();
      
      return title.contains(query.toLowerCase()) ||
             name.contains(query.toLowerCase()) ||
             description.contains(query.toLowerCase()) ||
             lotNumber.contains(query.toLowerCase()) ||
             auctionId.contains(query.toLowerCase()) ||
             refNo.contains(query.toLowerCase()) ||
             refName.contains(query.toLowerCase()) ||
             year.contains(query.toLowerCase());
    }).toList();
    
    print('🔍 Found ${searchResults.length} results in assets data');
    
    // Update the assets data for display
    assetsData.value = searchResults;
    searchResultCount.value = searchResults.length;
    lastSearchQuery.value = query;
    
    // Reset pagination when search results are loaded
    resetAssetPagination();
    
    update();
  }

  void _updateSearchResults(List<Map<String, dynamic>> results, String query) {
    filteredAuctionsForDisplay.value = results;
    searchResultCount.value = results.length;
    lastSearchQuery.value = query;
    update();
  }
  
  void _clearSearchResults() {
    filteredAuctionsForDisplay.value = [];
    searchResultCount.value = 0;
    lastSearchQuery.value = '';
    isSearchActive.value = false;
    update();
  }
  
  void _addToSearchHistory(String query) {
    if (query.isNotEmpty && !searchHistory.contains(query)) {
      searchHistory.insert(0, query);
      if (searchHistory.length > 10) {
        searchHistory.removeLast();
      }
    }
  }
  
  String _getSearchCacheKey(String query) {
    return 'search_${query.toLowerCase()}_${searchFilters.toString()}';
  }
  
  bool _isSearchCacheValid(String cacheKey) {
    if (!_searchCache.containsKey(cacheKey) || !_searchCacheTimestamps.containsKey(cacheKey)) {
      return false;
    }
    
    final timestamp = _searchCacheTimestamps[cacheKey]!;
    return DateTime.now().difference(timestamp) < _searchCacheValidity;
  }
  
  void _clearSearchCache() {
    _searchCache.clear();
    _searchCacheTimestamps.clear();
  }
  
  void _showSearchError(String error) {
    Get.snackbar(
      'Search Error',
      error,
      snackPosition: SnackPosition.BOTTOM,
      duration: Duration(seconds: 3),
    );
  }
  
  // Search filter management
  void setSearchFilter(String key, dynamic value) {
    searchFilters[key] = value;
    if (isSearchActive.value) {
      _executeSearch(lastSearchQuery.value);
    }
  }
  
  void clearSearchFilter(String key) {
    searchFilters.remove(key);
    if (isSearchActive.value) {
      _executeSearch(lastSearchQuery.value);
    }
  }
  
  void clearAllSearchFilters() {
    searchFilters.clear();
    if (isSearchActive.value) {
      _executeSearch(lastSearchQuery.value);
    }
  }
  
  List<String> getSearchSuggestions(String query) {
    List<String> suggestions = [];
    
    // Add search history suggestions
    suggestions.addAll(searchHistory.where((history) => 
      history.toLowerCase().contains(query.toLowerCase())
    ));
    
    // Add suggestions from current data
    final allTitles = <String>{};
    allTitles.addAll(auctionsCatalogueList.map((item) => item['title']?.toString() ?? '').where((title) => title.isNotEmpty));
    allTitles.addAll(assetsData.map((item) => item['title']?.toString() ?? '').where((title) => title.isNotEmpty));
    allTitles.addAll(carouselItems.map((item) => item['title']?.toString() ?? '').where((title) => title.isNotEmpty));
    
    suggestions.addAll(allTitles.where((title) => 
      title.toLowerCase().contains(query.toLowerCase()) && !suggestions.contains(title)
    ));
    
    return suggestions.take(5).toList();
  }
  
  // Filter by Category
  void filterByCategory(String categoryId) {
    selectedCategoryIdContoller.value = categoryId;
    selectedCategoryId.value = categoryId;
    getAuctionCatalogueData(fromTap: true);
  }
  
  // Filter by Brand
  void filterByBrand(String brandName) {
    getAuctionCatalogueData(searchBrand: brandName, fromTap: true);
  }
  
  // Filter by Status
  void filterByStatus(String status) {
    selectedText.value = status;
    selectedCategoryId.value = selectedCategoryIdContoller.value;
    getAuctionData(status, selectedCategoryIdContoller.value, null, fromTap: true);
  }
  
  // Toggle Favorite
  void toggleFavorite(String auctionId) {
    // Implementation for favorite functionality
    isFavorite.value = !isFavorite.value;
    update();
  }
  
  // Jump to Lot
  void jumpToLotNumber(String lotNumber) {
    selectLotNumber.value = lotNumber;
    jumpToLot.value = true;
    update();
  }
  
  // Manual data loading for testing
  Future<void> loadDataManually() async {
    print('🔄 Manual data loading triggered...');
    try {
      isLoading.value = true;
      update();
      
      // Clear existing data
      auctions.clear();
      auctionsCatalogueList.clear();
      
      // Load fresh data
      await getAuctionCatalogueData(fromTap: true);
      
      print('✅ Manual data loading completed');
    } catch (e) {
      print('❌ Error in manual data loading: $e');
    } finally {
      isLoading.value = false;
      update();
    }
  }
  
  // Force refresh data
  Future<void> forceRefresh() async {
    print('🔄 Force refresh triggered...');
    try {
      currentPage.value = 1;
      isShowAll.value = false;
      await getAuctionCatalogueData(fromTap: true);
      print('✅ Force refresh completed');
    } catch (e) {
      print('❌ Error in force refresh: $e');
    }
  }
  
  // Auction Selection Helper Methods
  
  // Set catalogue auction list ID
  void setCatalogueAuctionListId(int id) {
    catalogueAuctionListId.value = id;
    print('📋 Set catalogue auction list ID: $id');
  }
  
  // Get catalogue auction list ID
  int getCatalogueAuctionListId() {
    return catalogueAuctionListId.value;
  }
  
  // Handle auction selection
  Future<void> selectAuction(int id, String status) async {
    try {
      print('🎯 Selecting auction - ID: $id, Status: $status');
      
      // Set the catalogue auction list ID
      catalogueAuctionListId.value = id;
      
      // Set the selected calendar status
      selectedCalendar.value = status;
      
      // Call the getAuctionCatalogueDataById method with the selected ID
      await getAuctionCatalogueDataById(
        id: id,
        categoryId: selectedCategoryId.value,
        searchBrand: isSearchingController.text,
        fromTap: true,
        loadMore: false,
        showAll: isShowAll.value,
      );
      
      print('✅ Auction selection completed');
    } catch (e) {
      print('❌ Error selecting auction: $e');
    }
  }
  
  // Reset catalogue auction list ID
  void resetCatalogueAuctionListId() {
    catalogueAuctionListId.value = 0;
    print('🔄 Reset catalogue auction list ID');
  }
  
  // Check if an auction is selected
  bool isAuctionSelected() {
    return catalogueAuctionListId.value > 0;
  }
  
  // Month and Year Dropdown Helper Methods
  
  // Handle dropdown toggle
  void handleToggle(String? label) {
    openDropdown.value = label ?? '';
    update();
  }
  
  // Generate year dropdown items
  List<String> generateYearDropdownItems() {
    return List.generate(
      20,
      (index) => (DateTime.now().year - index - 1).toString(),
    );
  }
  
  // Get filtered months based on tab and selected year
  List<String> getFilteredMonths(bool isCalendarTab, String? selectedYear) {
    if (isCalendarTab) {
      if (selectedYear == currentYear.toString()) {
        return dropdownItemsOfMonth.sublist(currentMonth - 1);
      } else {
        return dropdownItemsOfMonth;
      }
    } else {
      if (selectedYear == currentYear.toString()) {
        return dropdownItemsOfMonth.sublist(0, currentMonth);
      } else {
        return dropdownItemsOfMonth;
      }
    }
  }
  
  // Get filtered years based on tab
  List<String> getFilteredYears(bool isCalendarTab) {
    if (isCalendarTab) {
      return dropdownItemsOfYearCalendar.where((year) => int.parse(year) >= currentYear).toList();
    } else {
      return generateYearDropdownItems().where((year) => year != "All" && int.parse(year) <= DateTime.now().year).toList();
    }
  }
  
  // Check if month should be disabled
  bool isMonthDisabled(String month, bool isCalendarTab, String? selectedYear) {
    if (month == 'All') return false;
    int monthIndex = dropdownItemsOfMonth.indexOf(month);
    if (isCalendarTab) {
      if (selectedYear == currentYear.toString()) {
        return monthIndex < currentMonth - 1;
      } else {
        return false;
      }
    } else {
      if (selectedYear == currentYear.toString()) {
        return monthIndex >= currentMonth;
      } else {
        return false;
      }
    }
  }
  
  // Check if year should be disabled
  bool isYearDisabled(String year, bool isCalendarTab) {
    if (year == 'All') return false;
    int yearValue = int.parse(year);
    if (isCalendarTab) {
      return yearValue < currentYear;
    } else {
      return yearValue > currentYear;
    }
  }
  
  // Update month selection
  void updateMonthSelection(String? newValue, bool isCalendarTab) {
    if (isCalendarTab) {
      selectedValueOfMonthCalendar.value = newValue ?? 'All';
      if (newValue == 'All') {
        selectedValueOfYearCalendar.value = 'All';
      }
    } else {
      selectedValueOfMonthResult.value = newValue ?? 'All';
      if (newValue == 'All') {
        selectedValueOfYearResult.value = 'All';
      }
    }
    openDropdown.value = '';
    updateFilters();
    update();
  }
  
  // Update year selection
  void updateYearSelection(String? newValue, bool isCalendarTab) {
    if (isCalendarTab) {
      selectedValueOfYearCalendar.value = newValue ?? 'All';
      if (newValue == 'All') {
        selectedValueOfMonthCalendar.value = 'All';
      }
    } else {
      selectedValueOfYearResult.value = newValue ?? 'All';
      if (newValue == 'All') {
        selectedValueOfMonthResult.value = 'All';
      }
    }
    openDropdown.value = '';
    updateFilters();
    update();
  }
  
  // Filter auctions like the original screen
  Future<void> filterAuctions() async {
    try {
      print('🔍 Starting filterAuctions...');
      isLoading.value = true;
      
      // Call the optimized data loading method
      await getAuctionCatalogueDataOptimized();
      
      // Apply filtering logic similar to the original screen
      String? selectedValueOfMonth;
      String? selectedValueOfYear;
      
      if (selectedTab.value != 'calendar') {
        selectedValueOfMonth = selectedValueOfMonthResult.value;
        selectedValueOfYear = selectedValueOfYearResult.value;
      } else {
        selectedValueOfMonth = selectedValueOfMonthCalendar.value;
        selectedValueOfYear = selectedValueOfYearCalendar.value;
      }
      
      print('📊 Filtering with month: $selectedValueOfMonth, year: $selectedValueOfYear');
      
      // Apply filters to the auctions list
      if (selectedValueOfMonth == 'All' && selectedValueOfYear == 'All') {
        // Show all auctions
        print('✅ Showing all auctions');
      } else {
        // Apply date-based filtering
        print('🔍 Applying date-based filtering');
        // The filtering logic would go here, similar to the original screen
      }
      
      // Update filtered auctions after data is loaded
      await _updateFilteredAuctions();
      
      print('✅ filterAuctions completed');
    } catch (e) {
      print('❌ Error in filterAuctions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Search and filter auctions based on month and year for Calendar tab
  List<Map<String, dynamic>> _filterCalendarAuctionsByMonthYear(List<Map<String, dynamic>> auctions, String month, String year) {
    try {
      print('🔍 Filtering Calendar auctions - Month: $month, Year: $year');
      
      // Map of month names to their corresponding integer values
      const monthMap = {
        'January': 1, 'February': 2, 'March': 3, 'April': 4, 'May': 5, 'June': 6,
        'July': 7, 'August': 8, 'September': 9, 'October': 10, 'November': 11, 'December': 12
      };

      DateTime now = DateTime.now();
      List<Map<String, dynamic>> filteredAuctions = [];

      // Handle "All Months & All Years" → Get all Live & Upcoming auctions
      if (month == 'All' && year == 'All') {
        for (var auction in auctions) {
          String status = _calculateAuctionStatus(auction);
          if (status == 'Live' || status == 'Upcoming') {
            filteredAuctions.add(auction);
          }
        }
        print('✅ Calendar: Showing all Live & Upcoming auctions (${filteredAuctions.length})');
        return filteredAuctions;
      }

      // Parse month and year
      int parsedMonth = month != 'All' ? (monthMap[month] ?? 0) : 0;
      int parsedYear = year != 'All' ? (int.tryParse(year) ?? 0) : 0;

      for (var auction in auctions) {
        try {
          DateTime? startDate = auction['auctionStartDate'] != null
              ? DateTime.parse(auction['auctionStartDate'])
              : null;
          DateTime? endDate = auction['auctionEndDate'] != null
              ? DateTime.parse(auction['auctionEndDate'])
              : null;

          if (startDate != null) {
            bool matchesMonth = month == 'All' || 
                               startDate.month == parsedMonth || 
                               (endDate != null && endDate.month == parsedMonth);
            
            bool matchesYear = year == 'All' || 
                              startDate.year == parsedYear || 
                              (endDate != null && endDate.year == parsedYear);

            if (matchesMonth && matchesYear) {
              String status = _calculateAuctionStatus(auction);
              if (status == 'Live' || status == 'Upcoming') {
                filteredAuctions.add(auction);
              }
            }
          }
        } catch (e) {
          print('❌ Error parsing auction dates: $e');
        }
      }

      // Sort by auction start date (newest first)
      filteredAuctions.sort((a, b) {
        try {
          DateTime? aDate = a['auctionStartDate'] != null ? DateTime.parse(a['auctionStartDate']) : null;
          DateTime? bDate = b['auctionStartDate'] != null ? DateTime.parse(b['auctionStartDate']) : null;
          
          if (aDate == null && bDate == null) return 0;
          if (aDate == null) return 1;
          if (bDate == null) return -1;
          
          return bDate.compareTo(aDate);
        } catch (e) {
          return 0;
        }
      });

      print('✅ Calendar: Filtered ${filteredAuctions.length} auctions');
      return filteredAuctions;
    } catch (e) {
      print('❌ Error in _filterCalendarAuctionsByMonthYear: $e');
      return [];
    }
  }

  // Search and filter auctions based on month and year for Result tab
  List<Map<String, dynamic>> _filterResultAuctionsByMonthYear(List<Map<String, dynamic>> auctions, String month, String year) {
    try {
      print('🔍 Filtering Result auctions - Month: $month, Year: $year');
      
      // Map of month names to their corresponding integer values
      const monthMap = {
        'January': 1, 'February': 2, 'March': 3, 'April': 4, 'May': 5, 'June': 6,
        'July': 7, 'August': 8, 'September': 9, 'October': 10, 'November': 11, 'December': 12
      };

      DateTime now = DateTime.now();
      List<Map<String, dynamic>> filteredAuctions = [];

      // Handle "All Passed Auctions"
      if (month == 'All' && year == 'All') {
        for (var auction in auctions) {
          try {
            DateTime? endDate = auction['auctionEndDate'] != null
                ? DateTime.parse(auction['auctionEndDate'])
                : null;
            
            if (endDate != null && endDate.isBefore(now)) {
              filteredAuctions.add(auction);
            }
          } catch (e) {
            print('❌ Error parsing auction end date: $e');
          }
        }
        print('✅ Result: Showing all Past auctions (${filteredAuctions.length})');
        return filteredAuctions;
      }

      // Parse month and year
      int parsedMonth = month != 'All' ? (monthMap[month] ?? 0) : 0;
      int parsedYear = year != 'All' ? (int.tryParse(year) ?? 0) : 0;

      for (var auction in auctions) {
        try {
          DateTime? endDate = auction['auctionEndDate'] != null
              ? DateTime.parse(auction['auctionEndDate'])
              : null;
          
          if (endDate != null && endDate.isBefore(now)) {
            bool matchesMonth = month == 'All' || endDate.month == parsedMonth;
            bool matchesYear = year == 'All' || endDate.year == parsedYear;

            if (matchesMonth && matchesYear) {
              filteredAuctions.add(auction);
            }
          }
        } catch (e) {
          print('❌ Error parsing auction end date: $e');
        }
      }

      // Sort by auction end date (newest first)
      filteredAuctions.sort((a, b) {
        try {
          DateTime? aDate = a['auctionEndDate'] != null ? DateTime.parse(a['auctionEndDate']) : null;
          DateTime? bDate = b['auctionEndDate'] != null ? DateTime.parse(b['auctionEndDate']) : null;
          
          if (aDate == null && bDate == null) return 0;
          if (aDate == null) return 1;
          if (bDate == null) return -1;
          
          return bDate.compareTo(aDate);
        } catch (e) {
          return 0;
        }
      });

      print('✅ Result: Filtered ${filteredAuctions.length} auctions');
      return filteredAuctions;
    } catch (e) {
      print('❌ Error in _filterResultAuctionsByMonthYear: $e');
      return [];
    }
  }

  // Debug method to show current tab and auction counts
  void _debugTabInfo() {
    print('🔍 DEBUG TAB INFO:');
    print('   Current Tab: ${selectedTab.value}');
    print('   Total Auctions: ${auctionsCatalogueList.length}');
    print('   Filtered Auctions: ${auctionsCatalogueListById.length}');
    
    // Count auctions by status
    Map<String, int> statusCounts = {};
    for (var auction in auctionsCatalogueList) {
      String status = _calculateAuctionStatus(auction);
      statusCounts[status] = (statusCounts[status] ?? 0) + 1;
    }
    print('   Status Counts: $statusCounts');
  }
  
  // Clear assets data and return to auction list view
  void clearAssetsData() {
    assetsData.clear();
    isShowingAssets.value = false;
    update();
    print('✅ Assets data cleared, returning to auction list view');
  }
  
  // Optimized auction catalogue data loading with better error handling and caching
  Future<void> getAuctionCatalogueDataOptimized({bool fromTap = false, String? searchBrand}) async {
    try {
      print('🚀 Starting getAuctionCatalogueDataOptimized...');
      print('📋 Parameters: fromTap=$fromTap, searchBrand=$searchBrand');
      print('🌐 Base URL: $baseUri');
      
      // Set loading states
      isLoading.value = true;
      isAuctionListLoading.value = true;
      
      // Clear existing data only for fresh loads
      if (!fromTap || currentPage.value == 1) {
        print('🧹 Clearing existing auction data for fresh load');
        auctionsCatalogueList.clear();
        filteredAuctionsForDisplay.clear();
      }
      
      // Get auth headers
      final headers = await _getAuthHeaders();
      print('🔑 Auth headers: $headers');
      
      // Build request parameters (simplified to match working API)
      final Map<String, dynamic> params = {
        'page': currentPage.value,
        'items': 100, // Fixed page size for consistency
      };
      
      // Add search brand if provided
      if (searchBrand != null && searchBrand.isNotEmpty) {
        params['searchBrand'] = searchBrand;
      }
      
      print('📡 Making API request with params: $params');
      print('📡 Full URL: $baseUri/auctionCatalogue');
      
      // Make API call with better error handling
      final response = await _dio.get(
        '/auctionCatalogue', // Fixed endpoint - removed /catalogue part
        queryParameters: params,
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
          sendTimeout: Duration(seconds: 60), // Increased timeout
          receiveTimeout: Duration(seconds: 60), // Increased timeout
        ),
      );
      
      print('✅ API Response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseData = response.data;
        print('📊 Response data type: ${responseData.runtimeType}');
        
        if (responseData != null) {
          List<Map<String, dynamic>> newAuctions = [];
          
          // Handle different response structures
          if (responseData is Map<String, dynamic>) {
            print('📊 Response structure: ${responseData.keys.toList()}');
            
            // Strategy 1: Check for nested data.auctions structure (most common)
            if (responseData.containsKey('data')) {
              final data = responseData['data'];
              print('📊 Found "data" field: ${data.runtimeType}');
              
              if (data is Map<String, dynamic>) {
                print('📊 Data field keys: ${data.keys.toList()}');
                
                // Check for auctions inside data
                if (data.containsKey('auctions')) {
                  final auctions = data['auctions'];
                  if (auctions is List) {
                    newAuctions = List<Map<String, dynamic>>.from(auctions);
                    print('✅ Parsed ${newAuctions.length} auctions from data.auctions');
                  }
                }
                // Check for list inside data (new API structure)
                else if (data.containsKey('list')) {
                  final list = data['list'];
                  if (list is List) {
                    newAuctions = List<Map<String, dynamic>>.from(list);
                    print('✅ Parsed ${newAuctions.length} auctions from data.list');
                  }
                }
              } else if (data is List) {
                newAuctions = List<Map<String, dynamic>>.from(data);
                print('✅ Parsed ${newAuctions.length} auctions from data (direct list)');
              }
            }
            
            // Strategy 2: Check for direct auctions field
            if (newAuctions.isEmpty && responseData.containsKey('auctions')) {
              final auctions = responseData['auctions'];
              if (auctions is List) {
                newAuctions = List<Map<String, dynamic>>.from(auctions);
                print('✅ Parsed ${newAuctions.length} auctions from direct auctions field');
              }
            }
            
            // Strategy 3: Look for any List in the response
            if (newAuctions.isEmpty) {
              for (var entry in responseData.entries) {
                print('📊 Checking field "${entry.key}": ${entry.value.runtimeType}');
                if (entry.value is List) {
                  newAuctions = List<Map<String, dynamic>>.from(entry.value);
                  print('✅ Parsed ${newAuctions.length} auctions from "${entry.key}" field');
                  break;
                }
              }
            }
          } else if (responseData is List) {
            newAuctions = List<Map<String, dynamic>>.from(responseData);
            print('✅ Parsed ${newAuctions.length} auctions from direct list response');
          }
          
          print('📊 Parsed ${newAuctions.length} auctions from response');
          
          // Add new auctions to existing list (for pagination)
          if (fromTap && currentPage.value == 1) {
            // Fresh load - replace all data
            auctionsCatalogueList.value = newAuctions;
            print('🔄 Fresh load: Replaced with ${newAuctions.length} auctions');
          } else {
            // Pagination - append to existing data
            auctionsCatalogueList.addAll(newAuctions);
            print('📄 Pagination: Added ${newAuctions.length} auctions to existing ${auctionsCatalogueList.length}');
          }
          
          // Update pagination info
          if (responseData is Map<String, dynamic>) {
            // Check for pagination in data.pageMeta structure
            if (responseData.containsKey('data')) {
              final data = responseData['data'];
              if (data is Map<String, dynamic> && data.containsKey('pageMeta')) {
                final pageMeta = data['pageMeta'];
                if (pageMeta is Map<String, dynamic>) {
                  final totalItems = pageMeta['totalItems'] ?? 0;
                  final currentPageNum = pageMeta['page'] ?? 1;
                  final itemsPerPage = pageMeta['items'] ?? 10;
                  
                  // Calculate if there are more pages
                  final hasMore = (currentPageNum * itemsPerPage) < totalItems;
                  hasMoreData.value = hasMore;
                  print('📄 Pagination from pageMeta: totalItems=$totalItems, page=$currentPageNum, items=$itemsPerPage, hasMore=$hasMore');
                }
              }
            } else {
              // Fallback to old pagination structure
              final pagination = responseData['pagination'] ?? responseData['meta'];
              if (pagination != null) {
                final hasMore = pagination['hasNextPage'] ?? pagination['hasMore'] ?? false;
                hasMoreData.value = hasMore;
                print('📄 Pagination: hasMoreData = $hasMore');
              }
            }
          }
          
          // Apply filtering immediately after data is loaded
          print('🔍 Applying filtering for tab: ${selectedTab.value}');
          await _updateFilteredAuctions();
          
          // Force UI update after filtering
          update();
          
          print('✅ Auction data loaded successfully: ${auctionsCatalogueList.length} total, ${filteredAuctionsForDisplay.length} filtered');
          
          // Show success message for fresh loads
          // if (fromTap && currentPage.value == 1) {
          //   Get.snackbar(
          //     'Success',
          //     'Auction data loaded successfully',
          //     snackPosition: SnackPosition.BOTTOM,
          //     backgroundColor: Colors.green,
          //     colorText: Colors.white,
          //     duration: Duration(seconds: 2),
          //   );
          // }
        } else {
          print('⚠️ Response data is null');
          if (fromTap) {
            Get.snackbar(
              'Warning',
              'No auction data received',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.orange,
              colorText: Colors.white,
            );
          }
        }
      } else {
        print('❌ API returned status code: ${response.statusCode}');
        print('❌ Response data: ${response.data}');
        
        // Handle specific status codes
        String errorMessage = 'Failed to load auction data (Status: ${response.statusCode})';
        if (response.statusCode == 412) {
          errorMessage = 'Precondition failed - check authentication or parameters';
        } else if (response.statusCode == 401) {
          errorMessage = 'Authentication failed - please login again';
        } else if (response.statusCode == 403) {
          errorMessage = 'Access denied - insufficient permissions';
        }
        
        if (fromTap) {
          Get.snackbar(
            'Error',
            errorMessage,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      print('❌ Error in getAuctionCatalogueDataOptimized: $e');
      print('🔍 Error type: ${e.runtimeType}');
      
      if (e is DioException) {
        print('🔍 DioException details:');
        print('   - Type: ${e.type}');
        print('   - Message: ${e.message}');
        print('   - Response: ${e.response?.data}');
        print('   - Status code: ${e.response?.statusCode}');
        print('   - Request: ${e.requestOptions.uri}');
        print('   - Headers: ${e.requestOptions.headers}');
      }
      
      // Try fallback method if primary method fails (now both use same endpoint)
      if (fromTap) {
        print('🔄 Primary API failed, trying fallback method...');
        try {
          await getAuctionDataFallback(fromTap: fromTap, searchBrand: searchBrand);
          return; // Exit if fallback succeeds
        } catch (fallbackError) {
          print('❌ Fallback method also failed: $fallbackError');
        }
      }
      
      if (fromTap) {
        String errorMessage = 'Failed to load auction data';
        if (e is DioException) {
          switch (e.type) {
            case DioExceptionType.connectionTimeout:
              errorMessage = 'Connection timeout. Please check your internet connection.';
              break;
            case DioExceptionType.sendTimeout:
              errorMessage = 'Request timeout. Please try again.';
              break;
            case DioExceptionType.receiveTimeout:
              errorMessage = 'Response timeout. Please try again.';
              break;
            case DioExceptionType.badResponse:
              errorMessage = 'Server error (${e.response?.statusCode}). Please try again later.';
              break;
            case DioExceptionType.cancel:
              errorMessage = 'Request was cancelled.';
              break;
            case DioExceptionType.connectionError:
              errorMessage = 'Connection error. Please check your internet connection.';
              break;
            default:
              errorMessage = 'Network error: ${e.message}';
          }
        }
        
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      // Always reset loading states
      isLoading.value = false;
      isAuctionListLoading.value = false;
      print('🔄 Loading states reset');
    }
  }
  
  // Async filtered auctions update to prevent blocking
  Future<void> _updateFilteredAuctionsAsync() async {
    try {
      await _updateFilteredAuctions();
    } catch (e) {
      print('❌ Error updating filtered auctions: $e');
    }
  }
  
  // Optimized carousel data loading with caching
  Future<void> getAuctionCaraousalsDataOptimized() async {
    try {
      final cacheKey = _getCarouselCacheKey();
      
      // Check if we have valid cached data
      if (_isCarouselCacheValid(cacheKey)) {
        print('✅ Using cached carousel data: ${_carouselCache[cacheKey]!.length} items');
        carouselItems.value = List.from(_carouselCache[cacheKey]!);
        return;
      }
      
      // Only skip if we have real API data (not fallback data)
      if (carouselItems.isNotEmpty && !_isFallbackCarouselData()) {
        print('✅ Using existing carousel data: ${carouselItems.length} items');
        return;
      }
      
      isCarouselLoading.value = true;
      print('🖼️ Loading carousel data (optimized)...');
      
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/caraousal/public?type=auction',
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
                sendTimeout: Duration(seconds: 60), // Increased timeout for carousel
      receiveTimeout: Duration(seconds: 60), // Increased timeout for carousel
        ),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        print('📊 Carousel API Response: $data');
        
        if (data['data'] != null) {
          final List<dynamic> carouselList = data['data'];
          print('📊 Found ${carouselList.length} carousel items');
          
          // Process carousel data efficiently with better image URL mapping
          final List<Map<String, dynamic>> processedCarouselItems = carouselList.map((item) {
            // Debug the item structure
            print('📊 Carousel item: $item');
            
            // Try different possible image URL fields
            String imageUrl = item['imageUrl'] ?? 
                             item['image'] ?? 
                             item['imageUrl1'] ?? 
                             item['mainImage'] ?? 
                             item['thumbnailUrl'] ?? 
                             'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&h=300&fit=crop';
            
            String imageUrl1 = item['imageUrl1'] ?? 
                              item['image2'] ?? 
                              item['secondaryImage'] ?? 
                              item['imageUrl'] ?? 
                              'https://images.unsplash.com/photo-1547996160-81dfa63595aa?w=400&h=300&fit=crop';
            
            print('🖼️ Mapped imageUrl: $imageUrl');
            print('🖼️ Mapped imageUrl1: $imageUrl1');
            
            return {
              'imageUrl': imageUrl,
              'imageUrl1': imageUrl1,
              'heading': item['heading'] ?? item['title'] ?? 'Auction',
              'text': item['text'] ?? item['description'] ?? 'Discover amazing items',
              'buttonText': item['buttonText'] ?? item['button'] ?? 'Learn More',
              'auctionRegistrationUrl': item['auctionRegistrationUrl'] ?? item['url'] ?? '',
              'isRealData': true, // Mark as real API data
            };
          }).toList();
          
          // Cache the processed data
          _carouselCache[cacheKey] = List.from(processedCarouselItems);
          _carouselCacheTimestamps[cacheKey] = DateTime.now();
          print('💾 Cached carousel data for key: $cacheKey (${processedCarouselItems.length} items)');
          
          // Update carousel items efficiently
          carouselItems.value = processedCarouselItems;
          auctionsCaraousalsList.value = carouselList.cast<Map<String, dynamic>>();
          
          print('✅ Optimized carousel data loaded: ${carouselItems.length} items');
          print('✅ Carousel items: ${carouselItems.value}');
        } else {
          print('⚠️ No carousel data found in API response');
          // Keep fallback data if API has no data
        }
      } else {
        print('❌ Carousel API failed with status: ${response.statusCode}');
        // Keep fallback data if API fails
      }
    } catch (e) {
      print('❌ Error in optimized getAuctionCaraousalsData: $e');
      // Keep fallback data if API fails
    } finally {
      isCarouselLoading.value = false;
    }
  }
  
  // Helper method to check if current carousel data is fallback data
  bool _isFallbackCarouselData() {
    if (carouselItems.isEmpty) return true;
    
    // Check if the first item has fallback URLs
    final firstItem = carouselItems.first;
    return firstItem['imageUrl']?.toString().contains('unsplash.com') == true ||
           firstItem['imageUrl']?.toString().contains('placeholder.com') == true;
  }
  
  // Optimized category data loading
  Future<void> getCategoryListDataOptimized() async {
    try {
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/category?page=1&items=10&filter=${jsonEncode({"type": "buy"})}',
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
        ),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['data'] != null && data['data']['categoryList'] != null) {
          final List<dynamic> categoryListData = data['data']['categoryList'];
          categoryList.value = categoryListData.cast<Map<String, dynamic>>();
          print('✅ Optimized category data loaded: ${categoryList.length} items');
          
          // Populate idList after category data is loaded
          populateIdList();
        }
      }
    } catch (e) {
      print('❌ Error in optimized getCategoryListData: $e');
    }
  }
  
  // Optimized brand data loading
  Future<void> getBrandNameOptimized() async {
    try {
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/brand',
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
        ),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['data'] != null && data['data']['brands'] != null) {
          final List<dynamic> brandListData = data['data']['brands'];
          brandList.value = brandListData.cast<Map<String, dynamic>>();
          print('✅ Optimized brand data loaded: ${brandList.length} items');
        }
      }
    } catch (e) {
      print('❌ Error in optimized getBrandName: $e');
    }
  }
  
  // Optimized lot number data loading
  Future<void> getAuctionLotNumberCallOptimized(String status) async {
    try {
      final headers = await _getAuthHeaders();
      
      final response = await _dio.get(
        '$baseUri/auction/lotNumbers?status=$status',
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
        ),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        // Process lot number data efficiently
        print('✅ Optimized lot number data loaded for status: $status');
      }
    } catch (e) {
      print('❌ Error in optimized getAuctionLotNumberCall: $e');
    }
  }
  
  // Optimized auction counts loading
  Future<void> getAuctionAllCountsCallOptimized(String? searchBrandName) async {
    try {
      final response = await _dio.get(
        '$baseUri/auction/all/counts?searchBrand=$searchBrandName',
        options: Options(
          validateStatus: (status) => status! < 500,
        ),
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        // Process counts data efficiently
        print('✅ Optimized auction counts loaded');
      }
    } catch (e) {
      print('❌ Error in optimized getAuctionAllCountsCall: $e');
    }
  }
  
  // Efficient filtered auctions update
  Future<void> _updateFilteredAuctions() async {
    try {
      print('🔍 _updateFilteredAuctions called');
      print('🔍 auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
      print('🔍 selectedTab.value: ${selectedTab.value}');
      
      if (auctionsCatalogueList.isEmpty) {
        print('⚠️ auctionsCatalogueList is empty, clearing filteredAuctionsForDisplay');
        filteredAuctionsForDisplay.clear();
        return;
      }
      
      // Use the existing _filterAuctionsByTab method for consistent filtering
      List<Map<String, dynamic>> filtered = _filterAuctionsByTab(auctionsCatalogueList, selectedTab.value);
      
      print('🔍 Filtering result: ${filtered.length} auctions for tab ${selectedTab.value}');
      
      // Update filtered data efficiently
      filteredAuctionsForDisplay.value = filtered;
      
      // Don't update auctions.value here to avoid conflicts
      // auctions.value = filtered;
      
      print('✅ Filtered auctions updated: ${filteredAuctionsForDisplay.length} items');
      if (filteredAuctionsForDisplay.isNotEmpty) {
        print('🔍 First auction data: ${filteredAuctionsForDisplay.first['title'] ?? 'No title'}');
      } else {
        print('⚠️ No filtered auctions found');
      }
      
      // Force UI update
      update();
    } catch (e) {
      print('❌ Error updating filtered auctions: $e');
      // Clear filtered data on error
      filteredAuctionsForDisplay.clear();
      auctions.clear();
    }
  }
  
  // Efficient data refresh method
  Future<void> refreshDataEfficiently() async {
    try {
      print('🔄 Refreshing data efficiently...');
      
      // Clear cache
      auctionsCatalogueList.clear();
      carouselItems.clear();
      auctionsCaraousalsList.clear();
      
      // Reload priority data
      await Future.wait([
        _loadCarouselDataOptimized(),
        _loadAuctionDataOptimized(),
      ]);
      
      print('✅ Data refreshed efficiently');
    } catch (e) {
      print('❌ Error refreshing data: $e');
    }
  }
  
  // Update original methods to use optimized versions for better performance
  // Note: These methods now use the optimized implementations internally
  
  // Optimized search method that doesn't block UI
  Future<void> performSearchOptimized(String query) async {
    try {
      print('🔍 Starting optimized search for: $query');
      
      // Update search query
      searchQuery.value = query;
      
      // If query is empty, show all auctions
      if (query.isEmpty) {
        await _updateFilteredAuctions();
        return;
      }
      
      // Perform search efficiently
      List<Map<String, dynamic>> searchResults = auctionsCatalogueList.where((auction) {
        String title = (auction['title'] ?? '').toString().toLowerCase();
        String description = (auction['description'] ?? '').toString().toLowerCase();
        String location = (auction['location'] ?? '').toString().toLowerCase();
        
        return title.contains(query.toLowerCase()) ||
               description.contains(query.toLowerCase()) ||
               location.contains(query.toLowerCase());
      }).toList();
      
      // Update filtered data with search results
      filteredAuctionsForDisplay.value = searchResults;
      
      print('✅ Search completed: ${searchResults.length} results found');
    } catch (e) {
      print('❌ Error in optimized search: $e');
    }
  }
  
  // Force refresh carousel data
  Future<void> refreshCarouselData() async {
    try {
      print('🔄 Force refreshing carousel data...');
      carouselItems.clear(); // Clear existing data
      isCarouselLoading.value = true;
      await getAuctionCaraousalsDataOptimized();
      print('✅ Carousel data refreshed');
    } catch (e) {
      print('❌ Error refreshing carousel data: $e');
    }
  }
  
  // Clear all data method for reset
  void clearAllData() {
    print('🗑️ Clearing all data...');
    auctionsCatalogueList.clear();
    auctionsCatalogueListById.clear();
    assetsData.clear();
    filteredAuctionsForDisplay.clear();
    carouselItems.clear();
    isShowingAssets.value = false;
    isLoading.value = false;
    isCarouselLoading.value = false;
    isAssetsLoading.value = false;
    isAuctionListLoading.value = false;
    update();
  }

    // Force refresh data and filters for debugging
  Future<void> forceRefreshData() async {
    try {
      print('🔄 Force refreshing all data...');
      
      // Reset all states
      currentPage.value = 1;
      hasMoreData.value = true;
      isLoading.value = false;
      isAuctionListLoading.value = false;
      
      // Clear all data
      auctionsCatalogueList.clear();
      filteredAuctionsForDisplay.clear();
      auctions.clear();
      
      // Load fresh data
      await getAuctionCatalogueDataOptimized(fromTap: true);
      
      print('✅ Force refresh completed');
    } catch (e) {
      print('❌ Error in force refresh: $e');
    }
  }

  // Handle tab switching with proper pagination reset
  void switchTab(String newTab) {
    try {
      print('🔄 Switching tab from ${selectedTab.value} to $newTab');
      
      // Update selected tab
      selectedTab.value = newTab;
      
      // Reset pagination state for new tab
      currentPage.value = 1;
      hasMoreData.value = true;
      
      // Re-filter existing data for the new tab
      if (auctionsCatalogueList.isNotEmpty) {
        List<Map<String, dynamic>> filteredAuctions = _filterAuctionsByTab(auctionsCatalogueList, newTab);
        filteredAuctionsForDisplay.value = filteredAuctions;
        auctions.value = filteredAuctions;
        
        print('📊 Tab switched to $newTab: ${filteredAuctions.length} auctions');
        
        // Force UI update
        update();
      } else {
        print('⚠️ No data available for tab switch, loading fresh data...');
        // Load fresh data for the new tab
        getAuctionCatalogueDataOptimized(fromTap: true);
      }
    } catch (e) {
      print('❌ Error switching tab: $e');
    }
  }

  // Debug method to track pagination and data state
  void debugPaginationState() {
    print('🔍 DEBUG PAGINATION STATE:');
    print('   - currentPage: ${currentPage.value}');
    print('   - hasMoreData: ${hasMoreData.value}');
    print('   - isLoading: ${isLoading.value}');
    print('   - isAuctionListLoading: ${isAuctionListLoading.value}');
    print('   - selectedTab: ${selectedTab.value}');
    print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay.length: ${filteredAuctionsForDisplay.length}');
    print('   - auctions.length: ${auctions.length}');
    
    if (filteredAuctionsForDisplay.isNotEmpty) {
      print('   - First filtered auction: ${filteredAuctionsForDisplay.first['title'] ?? 'No title'}');
    }
    
    if (auctionsCatalogueList.isNotEmpty) {
      print('   - First raw auction: ${auctionsCatalogueList.first['title'] ?? 'No title'}');
    }
  }

  // Test API connection to debug Dio errors
  Future<void> testApiConnection() async {
    try {
      print('🧪 Testing API connection...');
      print('🌐 Base URL: $baseUri');
      
      // Test basic connectivity
      final headers = await _getAuthHeaders();
      print('🔑 Auth headers: $headers');
      
      // Test a simple endpoint first
      final testResponse = await _dio.get(
        '/auction/all/counts',
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
        ),
      );
      
      print('✅ API connection test successful: ${testResponse.statusCode}');
      print('📊 Test response: ${testResponse.data}');
      
      return;
    } catch (e) {
      print('❌ API connection test failed: $e');
      if (e is DioException) {
        print('🔍 DioException details:');
        print('   - Type: ${e.type}');
        print('   - Message: ${e.message}');
        print('   - Response: ${e.response?.data}');
        print('   - Status code: ${e.response?.statusCode}');
        print('   - Request: ${e.requestOptions.uri}');
      }
      rethrow;
    }
  }

  // Fallback method to load auction data using alternative endpoint
  Future<void> getAuctionDataFallback({bool fromTap = false, String? searchBrand}) async {
    try {
      print('🔄 Trying fallback API endpoint...');
      
      // Set loading states
      isLoading.value = true;
      isAuctionListLoading.value = true;
      
      // Clear existing data only for fresh loads
      if (!fromTap || currentPage.value == 1) {
        print('🧹 Clearing existing auction data for fresh load');
        auctionsCatalogueList.clear();
        filteredAuctionsForDisplay.clear();
      }
      
      // Get auth headers
      final headers = await _getAuthHeaders();
      
      // Build request parameters (simplified to match working API)
      final Map<String, dynamic> params = {
        'page': currentPage.value,
        'items': 10,
      };
      
      // Add search brand if provided
      if (searchBrand != null && searchBrand.isNotEmpty) {
        params['searchBrand'] = searchBrand;
      }
      
      print('📡 Making fallback API request with params: $params');
      
      // Try alternative endpoint (same as main endpoint now)
      final response = await _dio.get(
        '/auctionCatalogue', // Fixed endpoint
        queryParameters: params,
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
          sendTimeout: Duration(seconds: 30),
          receiveTimeout: Duration(seconds: 30),
        ),
      );
      
      print('✅ Fallback API Response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseData = response.data;
        print('📊 Fallback response data type: ${responseData.runtimeType}');
        
        if (responseData != null) {
          List<Map<String, dynamic>> newAuctions = [];
          
          // Handle different response structures
          if (responseData is Map<String, dynamic>) {
            print('📊 Fallback response structure: ${responseData.keys.toList()}');
            
            if (responseData.containsKey('data')) {
              final data = responseData['data'];
              print('📊 Fallback data field: ${data.runtimeType}');
              
              if (data is Map<String, dynamic>) {
                print('📊 Fallback data field keys: ${data.keys.toList()}');
                
                // Check for auctions inside data
                if (data.containsKey('auctions')) {
                  final auctions = data['auctions'];
                  if (auctions is List) {
                    newAuctions = List<Map<String, dynamic>>.from(auctions);
                    print('✅ Fallback parsed ${newAuctions.length} auctions from data.auctions');
                  }
                }
                // Check for list inside data (new API structure)
                else if (data.containsKey('list')) {
                  final list = data['list'];
                  if (list is List) {
                    newAuctions = List<Map<String, dynamic>>.from(list);
                    print('✅ Fallback parsed ${newAuctions.length} auctions from data.list');
                  }
                }
              } else if (data is List) {
                newAuctions = List<Map<String, dynamic>>.from(data);
                print('✅ Fallback parsed ${newAuctions.length} auctions from data (direct list)');
              }
            } else if (responseData.containsKey('auctions')) {
              final auctions = responseData['auctions'];
              if (auctions is List) {
                newAuctions = List<Map<String, dynamic>>.from(auctions);
                print('✅ Fallback parsed ${newAuctions.length} auctions from direct auctions field');
              }
            } else {
              // If responseData itself contains the list, try to find it
              for (var value in responseData.values) {
                if (value is List) {
                  newAuctions = List<Map<String, dynamic>>.from(value);
                  print('✅ Fallback parsed ${newAuctions.length} auctions from found list');
                  break;
                }
              }
            }
          } else if (responseData is List) {
            newAuctions = List<Map<String, dynamic>>.from(responseData);
            print('✅ Fallback parsed ${newAuctions.length} auctions from direct list response');
          }
          
          print('📊 Parsed ${newAuctions.length} auctions from fallback response');
          
          // Add new auctions to existing list (for pagination)
          if (fromTap && currentPage.value == 1) {
            // Fresh load - replace all data
            auctionsCatalogueList.value = newAuctions;
            print('🔄 Fallback fresh load: Replaced with ${newAuctions.length} auctions');
          } else {
            // Pagination - append to existing data
            auctionsCatalogueList.addAll(newAuctions);
            print('📄 Fallback pagination: Added ${newAuctions.length} auctions to existing ${auctionsCatalogueList.length}');
          }
          
          // Update pagination info
          if (responseData is Map<String, dynamic>) {
            final pagination = responseData['pagination'] ?? responseData['meta'];
            if (pagination != null) {
              final hasMore = pagination['hasNextPage'] ?? pagination['hasMore'] ?? false;
              hasMoreData.value = hasMore;
              print('📄 Fallback pagination: hasMoreData = $hasMore');
            }
          }
          
          // Apply filtering immediately after data is loaded
          print('🔍 Applying filtering for tab: ${selectedTab.value}');
          await _updateFilteredAuctions();
          
          print('✅ Fallback auction data loaded successfully: ${auctionsCatalogueList.length} total, ${filteredAuctionsForDisplay.length} filtered');
          
          // Show success message for fresh loads
          if (fromTap && currentPage.value == 1) {
            Get.snackbar(
              'Success',
              'Auction data loaded successfully (fallback)',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
              duration: Duration(seconds: 2),
            );
          }
        } else {
          print('⚠️ Fallback response data is null');
          if (fromTap) {
            Get.snackbar(
              'Warning',
              'No auction data received from fallback endpoint',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.orange,
              colorText: Colors.white,
            );
          }
        }
      } else {
        print('❌ Fallback API returned status code: ${response.statusCode}');
        print('❌ Fallback response data: ${response.data}');
        if (fromTap) {
          Get.snackbar(
            'Error',
            'Fallback API failed (Status: ${response.statusCode})',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      print('❌ Error in fallback API call: $e');
      if (fromTap) {
        Get.snackbar(
          'Error',
          'Both API endpoints failed. Please check your connection.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      // Always reset loading states
      isLoading.value = false;
      isAuctionListLoading.value = false;
      print('🔄 Fallback loading states reset');
    }
  }

  // Debug method to check filtering logic
  void debugFilteringLogic() {
    print('🔍 DEBUG FILTERING LOGIC:');
    print('   - Raw auctions count: ${auctionsCatalogueList.length}');
    print('   - Filtered auctions count: ${filteredAuctionsForDisplay.length}');
    print('   - Selected tab: ${selectedTab.value}');
    
    if (auctionsCatalogueList.isNotEmpty) {
      print('   - Sample raw auction: ${auctionsCatalogueList.first}');
      
      // Test filtering manually
      List<Map<String, dynamic>> testFiltered = _filterAuctionsByTab(auctionsCatalogueList, selectedTab.value);
      print('   - Manual filtering result: ${testFiltered.length} auctions');
      
      if (testFiltered.isNotEmpty) {
        print('   - Sample filtered auction: ${testFiltered.first}');
      }
      
      // Check status calculation
      for (int i = 0; i < min(3, auctionsCatalogueList.length); i++) {
        var auction = auctionsCatalogueList[i];
        String status = _calculateAuctionStatus(auction);
        print('   - Auction $i status: $status (${auction['title'] ?? 'No title'})');
      }
    }
    
    // Check if filtering is being called
    print('   - Is filtering being called: ${filteredAuctionsForDisplay.length == 0 && auctionsCatalogueList.length > 0 ? 'NO - This is the problem!' : 'YES'}');
  }

  // Test API connection to debug Dio errors

  // Force update filtering and UI
  void forceUpdateFiltering() {
    try {
      print('🔄 Force updating filtering...');
      print('🔍 Current state:');
      print('   - Raw auctions: ${auctionsCatalogueList.length}');
      print('   - Filtered auctions: ${filteredAuctionsForDisplay.length}');
      print('   - Selected tab: ${selectedTab.value}');
      
      if (auctionsCatalogueList.isNotEmpty) {
        // Force filtering
        List<Map<String, dynamic>> filtered = _filterAuctionsByTab(auctionsCatalogueList, selectedTab.value);
        filteredAuctionsForDisplay.value = filtered;
        
        print('✅ Force filtering completed: ${filteredAuctionsForDisplay.length} auctions');
        
        // Force UI update
        update();
        
        if (filteredAuctionsForDisplay.isNotEmpty) {
          print('🔍 First filtered auction: ${filteredAuctionsForDisplay.first['title'] ?? 'No title'}');
        }
      } else {
        print('⚠️ No raw auctions to filter');
      }
    } catch (e) {
      print('❌ Error in force update filtering: $e');
    }
  }

  // Validate data structure and check required fields
  void validateDataStructure() {
    print('🔍 VALIDATING DATA STRUCTURE:');
    print('   - Raw auctions count: ${auctionsCatalogueList.length}');
    
    if (auctionsCatalogueList.isNotEmpty) {
      var sample = auctionsCatalogueList.first;
      print('   - Sample auction keys: ${sample.keys.toList()}');
      
      // Check required fields for filtering
      bool hasTitle = sample.containsKey('title');
      bool hasStartDate = sample.containsKey('auctionStartDate');
      bool hasEndDate = sample.containsKey('auctionEndDate');
      bool hasStatus = sample.containsKey('status');
      
      print('   - Has title: $hasTitle');
      print('   - Has start date: $hasStartDate');
      print('   - Has end date: $hasEndDate');
      print('   - Has status: $hasStatus');
      
      if (hasStartDate && hasEndDate) {
        print('   - Start date: ${sample['auctionStartDate']}');
        print('   - End date: ${sample['auctionEndDate']}');
      }
      
      // Test status calculation
      String calculatedStatus = _calculateAuctionStatus(sample);
      print('   - Calculated status: $calculatedStatus');
      
      // Test filtering with this sample
      List<Map<String, dynamic>> testList = [sample];
      List<Map<String, dynamic>> filtered = _filterAuctionsByTab(testList, selectedTab.value);
      print('   - Test filtering result: ${filtered.length} auctions');
    } else {
      print('   - No auctions to validate');
    }
  }

  // Simple method to check data loading and trigger manual load
  Future<void> checkAndLoadData() async {
    try {
      print('🔍 CHECKING DATA LOADING...');
      print('   - Current auctions count: ${auctionsCatalogueList.length}');
      print('   - Current filtered count: ${filteredAuctionsForDisplay.length}');
      print('   - Is loading: ${isLoading.value}');
      
      if (auctionsCatalogueList.isEmpty) {
        print('🔄 No data found, loading fresh data...');
        await getAuctionCatalogueDataOptimized(fromTap: true);
      } else {
        print('✅ Data exists, forcing filtering...');
        await _updateFilteredAuctions();
        update();
      }
      
      print('✅ Check and load completed');
      print('   - Final auctions count: ${auctionsCatalogueList.length}');
      print('   - Final filtered count: ${filteredAuctionsForDisplay.length}');
    } catch (e) {
      print('❌ Error in check and load: $e');
    }
  }

  // Force load auction data for initial display
  Future<void> forceLoadAuctionData() async {
    try {
      print('🔄 Force loading auction data...');
      
      // Reset pagination
      currentPage.value = 1;
      hasMoreData.value = true;
      
      // Clear existing data
      auctionsCatalogueList.clear();
      filteredAuctionsForDisplay.clear();
      
      // Load fresh data
      await getAuctionCatalogueDataOptimized(fromTap: true);
      
      print('✅ Force load completed');
      print('   - Raw auctions: ${auctionsCatalogueList.length}');
      print('   - Filtered auctions: ${filteredAuctionsForDisplay.length}');
    } catch (e) {
      print('❌ Error in force load: $e');
    }
  }

  // Test the corrected API endpoint
  Future<void> testCorrectedEndpoint() async {
    try {
      print('🧪 Testing corrected API endpoint...');
      print('🌐 Testing: $baseUri/auctionCatalogue');
      
      // Get auth headers
      final headers = await _getAuthHeaders();
      
      // Build request parameters (simplified to match working API)
      final Map<String, dynamic> params = {
        'page': 1,
        'items': 5, // Small number for testing
      };
      
      print('📡 Testing API request with params: $params');
      
      // Test the corrected endpoint
      final response = await _dio.get(
        '/auctionCatalogue',
        queryParameters: params,
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
          sendTimeout: Duration(seconds: 30),
          receiveTimeout: Duration(seconds: 30),
        ),
      );
      
      print('✅ Corrected endpoint test successful: ${response.statusCode}');
      print('📊 Response data type: ${response.data.runtimeType}');
      
      if (response.statusCode == 200 && response.data != null) {
        print('✅ Corrected endpoint is working properly!');
        return;
      } else {
        print('⚠️ Corrected endpoint returned unexpected status: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error testing corrected endpoint: $e');
      if (e is DioException) {
        print('🔍 DioException details:');
        print('   - Type: ${e.type}');
        print('   - Message: ${e.message}');
        print('   - Response: ${e.response?.data}');
        print('   - Status code: ${e.response?.statusCode}');
      }
      rethrow;
    }
  }

  // Check authentication and debug 412 error
  Future<void> checkAuthenticationAndDebug() async {
    try {
      print('🔍 CHECKING AUTHENTICATION AND DEBUGGING 412 ERROR...');
      
      // Check token
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String? token = preferences.getString("token");
      
      print('🔑 Token exists: ${token != null && token.isNotEmpty}');
      if (token != null) {
        print('🔑 Token length: ${token.length}');
        print('🔑 Token starts with: ${token.substring(0, min(20, token.length))}...');
      }
      
      // Test simple API call without parameters
      final headers = await _getAuthHeaders();
      print('🔑 Auth headers: $headers');
      
      // Test with minimal parameters
      final Map<String, dynamic> testParams = {
        'page': 1,
        'items': 1, // Just 1 item for testing
      };
      
      print('📡 Testing minimal API call...');
      
      final response = await _dio.get(
        '/auctionCatalogue',
        queryParameters: testParams,
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
        ),
      );
      
      print('✅ Minimal API call successful: ${response.statusCode}');
      print('📊 Response: ${response.data}');
      
    } catch (e) {
      print('❌ Error in authentication check: $e');
      if (e is DioException) {
        print('🔍 DioException details:');
        print('   - Type: ${e.type}');
        print('   - Message: ${e.message}');
        print('   - Response: ${e.response?.data}');
        print('   - Status code: ${e.response?.statusCode}');
      }
    }
  }

  // Test the corrected API endpoint

  // Debug data loading and force UI refresh
  void debugDataLoadingAndRefresh() {
    print('🔍 DEBUG DATA LOADING AND REFRESH:');
    print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay.length: ${filteredAuctionsForDisplay.length}');
    print('   - auctions.length: ${auctions.length}');
    print('   - isLoading: ${isLoading.value}');
    print('   - isAuctionListLoading: ${isAuctionListLoading.value}');
    
    if (auctionsCatalogueList.isNotEmpty) {
      print('   - First auction: ${auctionsCatalogueList.first}');
    }
    
    if (filteredAuctionsForDisplay.isNotEmpty) {
      print('   - First filtered auction: ${filteredAuctionsForDisplay.first}');
    }
    
    if (auctions.isNotEmpty) {
      print('   - First auction in auctions: ${auctions.first}');
    }
    
    // Force UI update
    update();
    print('✅ UI update triggered');
  }

  // Check raw API response and data structure
  Future<void> checkRawApiResponse() async {
    try {
      print('🔍 CHECKING RAW API RESPONSE...');
      
      // Get auth headers
      final headers = await _getAuthHeaders();
      
      // Build request parameters
      final Map<String, dynamic> params = {
        'page': 1,
        'items': 2, // Just 2 items for testing
      };
      
      print('📡 Making API request with params: $params');
      
      // Make API call
      final response = await _dio.get(
        '/auctionCatalogue',
        queryParameters: params,
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
        ),
      );
      
      print('✅ API Response received: ${response.statusCode}');
      print('📊 Raw response data: ${response.data}');
      print('📊 Response data type: ${response.data.runtimeType}');
      
      if (response.data != null) {
        if (response.data is Map<String, dynamic>) {
          print('📊 Response is Map with keys: ${response.data.keys.toList()}');
          
          // Check for data field
          if (response.data.containsKey('data')) {
            print('📊 Data field exists: ${response.data['data']}');
            print('📊 Data field type: ${response.data['data'].runtimeType}');
            
            if (response.data['data'] is Map<String, dynamic>) {
              print('📊 Data field keys: ${response.data['data'].keys.toList()}');
            }
          }
          
          // Check for auctions field
          if (response.data.containsKey('auctions')) {
            print('📊 Auctions field exists: ${response.data['auctions']}');
            print('📊 Auctions field type: ${response.data['auctions'].runtimeType}');
          }
        } else if (response.data is List) {
          print('📊 Response is List with ${response.data.length} items');
          if (response.data.isNotEmpty) {
            print('📊 First item: ${response.data.first}');
          }
        }
      }
      
    } catch (e) {
      print('❌ Error checking raw API response: $e');
      if (e is DioException) {
        print('🔍 DioException details:');
        print('   - Type: ${e.type}');
        print('   - Message: ${e.message}');
        print('   - Response: ${e.response?.data}');
        print('   - Status code: ${e.response?.statusCode}');
      }
    }
  }

  // Debug data loading and force UI refresh

  // Force load test data to debug the issue
  void forceLoadTestData() {
    print('🧪 FORCE LOADING TEST DATA...');
    
    // Clear all existing data
    auctionsCatalogueList.clear();
    filteredAuctionsForDisplay.clear();
    auctions.clear();
    
    // Add some test data
    final testData = [
      {
        'id': 'test1',
        'title': 'Test Auction 1',
        'auctionStartDate': '2024-01-01T10:00:00Z',
        'auctionEndDate': '2024-01-02T10:00:00Z',
        'status': 'Live',
        'lotNumber': '1',
        'imageUrl': 'https://via.placeholder.com/300x200',
      },
      {
        'id': 'test2',
        'title': 'Test Auction 2',
        'auctionStartDate': '2024-01-03T10:00:00Z',
        'auctionEndDate': '2024-01-04T10:00:00Z',
        'status': 'Upcoming',
        'lotNumber': '2',
        'imageUrl': 'https://via.placeholder.com/300x200',
      },
    ];
    
    // Add to all data sources
    auctionsCatalogueList.value = testData;
    filteredAuctionsForDisplay.value = testData;
    auctions.value = testData;
    
    print('🧪 Test data loaded:');
    print('   - auctionsCatalogueList: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay: ${filteredAuctionsForDisplay.length}');
    print('   - auctions: ${auctions.length}');
    
    // Force UI update
    update();
    
    Get.snackbar(
      'Test Data Loaded',
      '${testData.length} test auctions loaded',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  // Check actual API response structure and parse correctly
  Future<void> checkAndParseApiResponse() async {
    try {
      print('🔍 CHECKING AND PARSING API RESPONSE...');
      
      // Get auth headers
      final headers = await _getAuthHeaders();
      
      // Build request parameters
      final Map<String, dynamic> params = {
        'page': 1,
        'items': 5, // Just 5 items for testing
      };
      
      print('📡 Making API request with params: $params');
      
      // Make API call
      final response = await _dio.get(
        '/auctionCatalogue',
        queryParameters: params,
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
        ),
      );
      
      print('✅ API Response received: ${response.statusCode}');
      print('📊 Raw response data: ${response.data}');
      print('📊 Response data type: ${response.data.runtimeType}');
      
      if (response.statusCode == 200 && response.data != null) {
        final responseData = response.data;
        List<Map<String, dynamic>> parsedData = [];
        
        // Try different parsing strategies
        if (responseData is Map<String, dynamic>) {
          print('📊 Response is Map with keys: ${responseData.keys.toList()}');
          
          // Strategy 1: Check for 'data' field
          if (responseData.containsKey('data')) {
            final data = responseData['data'];
            print('📊 Found "data" field: $data');
            print('📊 Data field type: ${data.runtimeType}');
            
            if (data is List) {
              parsedData = List<Map<String, dynamic>>.from(data);
              print('✅ Parsed ${parsedData.length} items from "data" field');
            } else if (data is Map<String, dynamic>) {
              // Check if data contains another list
              for (var value in data.values) {
                if (value is List) {
                  parsedData = List<Map<String, dynamic>>.from(value);
                  print('✅ Parsed ${parsedData.length} items from nested data');
                  break;
                }
              }
            }
          }
          
          // Strategy 2: Check for 'auctions' field
          if (parsedData.isEmpty && responseData.containsKey('auctions')) {
            final auctions = responseData['auctions'];
            print('📊 Found "auctions" field: $auctions');
            if (auctions is List) {
              parsedData = List<Map<String, dynamic>>.from(auctions);
              print('✅ Parsed ${parsedData.length} items from "auctions" field');
            }
          }
          
          // Strategy 3: Look for any List in the response
          if (parsedData.isEmpty) {
            for (var entry in responseData.entries) {
              print('📊 Checking field "${entry.key}": ${entry.value} (${entry.value.runtimeType})');
              if (entry.value is List) {
                parsedData = List<Map<String, dynamic>>.from(entry.value);
                print('✅ Parsed ${parsedData.length} items from "${entry.key}" field');
                break;
              }
            }
          }
        } else if (responseData is List) {
          parsedData = List<Map<String, dynamic>>.from(responseData);
          print('✅ Parsed ${parsedData.length} items from direct list response');
        }
        
        // Store the parsed data
        if (parsedData.isNotEmpty) {
          print('💾 Storing ${parsedData.length} parsed auctions');
          auctionsCatalogueList.value = parsedData;
          filteredAuctionsForDisplay.value = parsedData;
          
          // Force UI update
          update();
          
          Get.snackbar(
            'Success',
            'Parsed and stored ${parsedData.length} auctions',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        } else {
          print('❌ No data could be parsed from response');
          Get.snackbar(
            'Warning',
            'No auction data could be parsed from response',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
        }
      } else {
        print('❌ API returned error status: ${response.statusCode}');
        Get.snackbar(
          'Error',
          'API returned status ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
      
    } catch (e) {
      print('❌ Error checking and parsing API response: $e');
      Get.snackbar(
        'Error',
        'Failed to check API response: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Force load test data to debug the issue

  // Force refresh UI and check data state
  void forceRefreshUI() {
    print('🔄 FORCE REFRESHING UI...');
    print('📊 Current data state:');
    print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay.length: ${filteredAuctionsForDisplay.length}');
    print('   - auctions.length: ${auctions.length}');
    print('   - isLoading: ${isLoading.value}');
    print('   - isAuctionListLoading: ${isAuctionListLoading.value}');
    
    if (auctionsCatalogueList.isNotEmpty) {
      print('   - First auction: ${auctionsCatalogueList.first}');
    }
    
    if (filteredAuctionsForDisplay.isNotEmpty) {
      print('   - First filtered auction: ${filteredAuctionsForDisplay.first}');
    }
    
    // Force UI update multiple times to ensure it rebuilds
    update();
    Future.delayed(Duration(milliseconds: 100), () => update());
    Future.delayed(Duration(milliseconds: 200), () => update());
    
    print('✅ UI refresh triggered');
    
    Get.snackbar(
      'UI Refresh',
      'UI refresh triggered - check console for data state',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  // Check actual API response structure and parse correctly

  // Temporarily disable filtering and show all data
  void showAllDataWithoutFiltering() {
    print('🔓 SHOWING ALL DATA WITHOUT FILTERING...');
    
    // Copy all data to filtered display
    if (auctionsCatalogueList.isNotEmpty) {
      filteredAuctionsForDisplay.value = List.from(auctionsCatalogueList);
      print('✅ Copied ${auctionsCatalogueList.length} auctions to filtered display');
    } else if (auctions.isNotEmpty) {
      filteredAuctionsForDisplay.value = List.from(auctions);
      print('✅ Copied ${auctions.length} auctions to filtered display');
    } else {
      print('❌ No data available to copy');
    }
    
    // Force UI update
    update();
    
    Get.snackbar(
      'All Data Shown',
      'Filtering disabled - showing all available data',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  // Check if reactive variables are working properly
  void checkReactiveVariables() {
    print('🔍 CHECKING REACTIVE VARIABLES...');
    
    // Test if reactive variables are working
    print('📊 Testing reactive variables:');
    print('   - auctionsCatalogueList type: ${auctionsCatalogueList.runtimeType}');
    print('   - filteredAuctionsForDisplay type: ${filteredAuctionsForDisplay.runtimeType}');
    print('   - isLoading type: ${isLoading.runtimeType}');
    
    // Try to trigger reactive updates
    print('🔄 Triggering reactive updates...');
    
    // Add a test item to see if UI updates
    if (auctionsCatalogueList.isEmpty) {
      auctionsCatalogueList.add({
        'id': 'test-reactive',
        'title': 'Test Reactive Variable',
        'status': 'Live',
      });
      print('✅ Added test item to auctionsCatalogueList');
    }
    
    // Force multiple updates
    update();
    Future.delayed(Duration(milliseconds: 50), () {
      update();
      print('✅ Second update triggered');
    });
    Future.delayed(Duration(milliseconds: 100), () {
      update();
      print('✅ Third update triggered');
    });
    
    Get.snackbar(
      'Reactive Test',
      'Testing reactive variables - check console',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.purple,
      colorText: Colors.white,
    );
  }

  // Temporarily disable filtering and show all data

  // Force populate UI variables from existing data
  void forcePopulateUIVariables() {
    print('🔄 FORCE POPULATING UI VARIABLES...');
    
    // Check what data we have
    print('📊 Current data state:');
    print('   - assetsData.length: ${assetsData.length}');
    print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay.length: ${filteredAuctionsForDisplay.length}');
    print('   - auctionsCatalogueListById.length: ${auctionsCatalogueListById.length}');
    
    // Try to populate UI variables from any available data
    if (assetsData.isNotEmpty) {
      print('✅ Using assetsData to populate UI variables');
      auctionsCatalogueList.value = List.from(assetsData);
      filteredAuctionsForDisplay.value = List.from(assetsData);
    } else if (auctionsCatalogueListById.isNotEmpty) {
      print('✅ Using auctionsCatalogueListById to populate UI variables');
      auctionsCatalogueList.value = List.from(auctionsCatalogueListById);
      filteredAuctionsForDisplay.value = List.from(auctionsCatalogueListById);
    } else if (auctionsCatalogueList.isNotEmpty) {
      print('✅ Using auctionsCatalogueList to populate filtered display');
      filteredAuctionsForDisplay.value = List.from(auctionsCatalogueList);
    } else {
      print('❌ No data available to populate UI variables');
    }
    
    print('📊 After population:');
    print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay.length: ${filteredAuctionsForDisplay.length}');
    
    // Force UI update
    update();
    
    Get.snackbar(
      'UI Variables Populated',
      'Forced population of UI variables - check console',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  // Check if reactive variables are working properly

  // Check current data display state
  void checkDataDisplayState() {
    print('🔍 CHECKING DATA DISPLAY STATE...');
    print('📊 Data availability:');
    print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay.length: ${filteredAuctionsForDisplay.length}');
    print('   - assetsData.length: ${assetsData.length}');
    print('   - auctionsCatalogueListById.length: ${auctionsCatalogueListById.length}');
    print('   - auctions.length: ${auctions.length}');
    
    print('📊 Pagination state:');
    print('   - currentPage: ${currentPage.value}');
    print('   - hasMoreData: ${hasMoreData.value}');
    print('   - totalItems: ${totalItems.value}');
    
    print('📊 Filtering state:');
    print('   - selectedTab: ${selectedTab.value}');
    print('   - isShowAll: ${isShowAll.value}');
    
    if (auctionsCatalogueList.isNotEmpty) {
      print('📊 Sample auction data:');
      final firstAuction = auctionsCatalogueList.first;
      print('   - First auction keys: ${firstAuction.keys.toList()}');
      print('   - First auction title: ${firstAuction['title']}');
      print('   - First auction status: ${firstAuction['status']}');
    }
    
    if (filteredAuctionsForDisplay.isNotEmpty) {
      print('📊 Filtered data sample:');
      final firstFiltered = filteredAuctionsForDisplay.first;
      print('   - First filtered keys: ${firstFiltered.keys.toList()}');
      print('   - First filtered title: ${firstFiltered['title']}');
    }
    
    // Calculate what should be displayed
    final totalAvailable = auctionsCatalogueList.length;
    final totalFiltered = filteredAuctionsForDisplay.length;
    final totalDisplayed = totalFiltered > 0 ? totalFiltered : totalAvailable;
    
    print('📊 Display summary:');
    print('   - Total available: $totalAvailable');
    print('   - Total filtered: $totalFiltered');
    print('   - Should be displayed: $totalDisplayed');
    
    if (totalAvailable > totalDisplayed) {
      print('⚠️ Some data is not being displayed!');
      print('   - Missing: ${totalAvailable - totalDisplayed} items');
    }
    
    Get.snackbar(
      'Data State Check',
      'Available: $totalAvailable, Filtered: $totalFiltered, Displayed: $totalDisplayed',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  // Force populate UI variables from existing data

  // Force load more data to check pagination
  Future<void> forceLoadMoreData() async {
    print('📄 FORCE LOADING MORE DATA...');
    print('📊 Current state before loading:');
    print('   - currentPage: ${currentPage.value}');
    print('   - hasMoreData: ${hasMoreData.value}');
    print('   - totalItems: ${totalItems.value}');
    print('   - current data count: ${auctionsCatalogueList.length}');
    
    if (hasMoreData.value) {
      print('📄 Loading next page...');
      currentPage.value++;
      
      try {
        await getAuctionCatalogueDataOptimized(fromTap: false);
        print('✅ More data loaded successfully');
        print('📊 New state after loading:');
        print('   - currentPage: ${currentPage.value}');
        print('   - hasMoreData: ${hasMoreData.value}');
        print('   - totalItems: ${totalItems.value}');
        print('   - current data count: ${auctionsCatalogueList.length}');
        
        Get.snackbar(
          'More Data Loaded',
          'Loaded page ${currentPage.value} - Total: ${auctionsCatalogueList.length} items',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } catch (e) {
        print('❌ Error loading more data: $e');
        currentPage.value--; // Revert page number
        Get.snackbar(
          'Error',
          'Failed to load more data: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      print('❌ No more data available to load');
      Get.snackbar(
        'No More Data',
        'All available data has been loaded',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  // Check current data display state

  // Disable filtering and show all available data
  void showAllAvailableData() {
    print('🔓 SHOWING ALL AVAILABLE DATA...');
    
    // Copy all available data to filtered display
    if (auctionsCatalogueList.isNotEmpty) {
      filteredAuctionsForDisplay.value = List.from(auctionsCatalogueList);
      print('✅ Copied all ${auctionsCatalogueList.length} auctions to filtered display');
    } else if (assetsData.isNotEmpty) {
      filteredAuctionsForDisplay.value = List.from(assetsData);
      print('✅ Copied all ${assetsData.length} assets to filtered display');
    } else if (auctionsCatalogueListById.isNotEmpty) {
      filteredAuctionsForDisplay.value = List.from(auctionsCatalogueListById);
      print('✅ Copied all ${auctionsCatalogueListById.length} auctions to filtered display');
    } else {
      print('❌ No data available to show');
    }
    
    // Force UI update
    update();
    
    print('📊 After showing all data:');
    print('   - filteredAuctionsForDisplay.length: ${filteredAuctionsForDisplay.length}');
    
    Get.snackbar(
      'All Data Shown',
      'Showing all ${filteredAuctionsForDisplay.length} available items',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  // Force load more data to check pagination

  // Check and fix authentication issues
  Future<void> checkAndFixAuthentication() async {
    print('🔐 CHECKING AUTHENTICATION...');
    
    try {
      // Get current token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      
      print('📊 Current token: ${token != null ? 'Present (${token.length} chars)' : 'NULL'}');
      
      if (token == null || token.isEmpty) {
        print('❌ No authentication token found');
        Get.snackbar(
          'Authentication Error',
          'No authentication token found. Please login again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      
      // Test authentication with a simple API call
      final headers = await _getAuthHeaders();
      print('🔑 Auth headers: ${headers.containsKey('Authorization') ? 'Present' : 'Missing'}');
      
      // Make a test API call
      final response = await _dio.get(
        '/auction/all/counts',
        options: Options(
          headers: headers,
          validateStatus: (status) => status! < 500,
          sendTimeout: Duration(seconds: 30),
          receiveTimeout: Duration(seconds: 30),
        ),
      );
      
      if (response.statusCode == 200) {
        print('✅ Authentication is working');
        Get.snackbar(
          'Authentication OK',
          'Token is valid and working',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        print('❌ Authentication failed: ${response.statusCode}');
        Get.snackbar(
          'Authentication Failed',
          'Token may be expired. Please login again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
      
    } catch (e) {
      print('❌ Authentication check failed: $e');
      Get.snackbar(
        'Authentication Error',
        'Failed to check authentication: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Check current data display state

  // Preserve existing data and retry with better error handling
  Future<void> retryWithDataPreservation() async {
    print('🔄 RETRYING WITH DATA PRESERVATION...');
    
    // Store current data
    final currentData = List<Map<String, dynamic>>.from(auctionsCatalogueList);
    final currentFiltered = List<Map<String, dynamic>>.from(filteredAuctionsForDisplay);
    
    print('📊 Preserving current data:');
    print('   - auctionsCatalogueList: ${currentData.length} items');
    print('   - filteredAuctionsForDisplay: ${currentFiltered.length} items');
    
    try {
      // Try to load fresh data
      await getAuctionCatalogueDataOptimized(fromTap: true);
      
      // If successful, show success message
      if (auctionsCatalogueList.isNotEmpty) {
        print('✅ Fresh data loaded successfully');
        Get.snackbar(
          'Data Refreshed',
          'Successfully loaded fresh data',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        // If no fresh data, restore previous data
        print('⚠️ No fresh data loaded, restoring previous data');
        auctionsCatalogueList.value = currentData;
        filteredAuctionsForDisplay.value = currentFiltered;
        update();
        
        Get.snackbar(
          'Data Restored',
          'Restored previous data due to API timeout',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
      
    } catch (e) {
      print('❌ Retry failed: $e');
      
      // Restore previous data on error
      print('🔄 Restoring previous data due to error');
      auctionsCatalogueList.value = currentData;
      filteredAuctionsForDisplay.value = currentFiltered;
      update();
      
      Get.snackbar(
        'Data Restored',
        'Restored previous data due to API error',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  // Comprehensive data source check
  void comprehensiveDataCheck() {
    print('🔍 COMPREHENSIVE DATA SOURCE CHECK...');
    
    // Check all possible data sources
    print('📊 ALL DATA SOURCES:');
    print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay.length: ${filteredAuctionsForDisplay.length}');
    print('   - assetsData.length: ${assetsData.length}');
    print('   - auctionsCatalogueListById.length: ${auctionsCatalogueListById.length}');
    print('   - auctions.length: ${auctions.length}');
    print('   - carouselItems.length: ${carouselItems.length}');
    print('   - auctionsCaraousalsList.length: ${auctionsCaraousalsList.length}');
    
    // Check if any data source has content
    bool hasAnyData = false;
    String dataSource = 'None';
    
    if (auctionsCatalogueList.isNotEmpty) {
      hasAnyData = true;
      dataSource = 'auctionsCatalogueList';
      print('✅ Found data in auctionsCatalogueList');
    } else if (filteredAuctionsForDisplay.isNotEmpty) {
      hasAnyData = true;
      dataSource = 'filteredAuctionsForDisplay';
      print('✅ Found data in filteredAuctionsForDisplay');
    } else if (assetsData.isNotEmpty) {
      hasAnyData = true;
      dataSource = 'assetsData';
      print('✅ Found data in assetsData');
    } else if (auctionsCatalogueListById.isNotEmpty) {
      hasAnyData = true;
      dataSource = 'auctionsCatalogueListById';
      print('✅ Found data in auctionsCatalogueListById');
    } else if (auctions.isNotEmpty) {
      hasAnyData = true;
      dataSource = 'auctions';
      print('✅ Found data in auctions');
    } else if (carouselItems.isNotEmpty) {
      hasAnyData = true;
      dataSource = 'carouselItems';
      print('✅ Found data in carouselItems');
    }
    
    print('📊 SUMMARY:');
    print('   - Has any data: $hasAnyData');
    print('   - Data source: $dataSource');
    
    // Show sample data from each source
    if (auctionsCatalogueList.isNotEmpty) {
      print('📊 Sample from auctionsCatalogueList:');
      final sample = auctionsCatalogueList.first;
      print('   - Keys: ${sample.keys.toList()}');
      print('   - Title: ${sample['title']}');
      print('   - ID: ${sample['id']}');
    }
    
    if (filteredAuctionsForDisplay.isNotEmpty) {
      print('📊 Sample from filteredAuctionsForDisplay:');
      final sample = filteredAuctionsForDisplay.first;
      print('   - Keys: ${sample.keys.toList()}');
      print('   - Title: ${sample['title']}');
      print('   - ID: ${sample['id']}');
    }
    
    if (assetsData.isNotEmpty) {
      print('📊 Sample from assetsData:');
      final sample = assetsData.first;
      print('   - Keys: ${sample.keys.toList()}');
      print('   - Title: ${sample['title']}');
      print('   - ID: ${sample['id']}');
    }
    
    // Check UI state
    print('📊 UI STATE:');
    print('   - isLoading: ${isLoading.value}');
    print('   - isAuctionListLoading: ${isAuctionListLoading.value}');
    print('   - selectedTab: ${selectedTab.value}');
    print('   - hasMoreData: ${hasMoreData.value}');
    print('   - currentPage: ${currentPage.value}');
    
    // Force UI update to ensure latest state
    update();
    
    Get.snackbar(
      'Data Source Check',
      'Found data in: $dataSource (${hasAnyData ? 'Yes' : 'No'})',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: hasAnyData ? Colors.green : Colors.orange,
      colorText: Colors.white,
    );
  }

  // Check and fix authentication issues

  // Force load all available data
  Future<void> forceLoadAllData() async {
    print('📄 FORCE LOADING ALL AVAILABLE DATA...');
    
    // Reset pagination
    currentPage.value = 1;
    hasMoreData.value = true;
    
    print('📊 Starting fresh load...');
    print('   - currentPage: ${currentPage.value}');
    print('   - hasMoreData: ${hasMoreData.value}');
    
    try {
      // Load first page
      await getAuctionCatalogueDataOptimized(fromTap: true);
      
      print('📊 After first page load:');
      print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
      print('   - hasMoreData: ${hasMoreData.value}');
      print('   - totalItems: ${totalItems.value}');
      
      // If there's more data, load additional pages
      int pagesLoaded = 1;
      while (hasMoreData.value && pagesLoaded < 5) { // Limit to 5 pages to prevent infinite loop
        print('📄 Loading page ${currentPage.value + 1}...');
        currentPage.value++;
        
        await getAuctionCatalogueDataOptimized(fromTap: false);
        pagesLoaded++;
        
        print('📊 After page $pagesLoaded:');
        print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
        print('   - hasMoreData: ${hasMoreData.value}');
        
        // Small delay to prevent overwhelming the server
        await Future.delayed(Duration(milliseconds: 500));
      }
      
      print('✅ Loaded $pagesLoaded pages with ${auctionsCatalogueList.length} total items');
      
      // Also populate filtered display
      if (auctionsCatalogueList.isNotEmpty) {
        filteredAuctionsForDisplay.value = List.from(auctionsCatalogueList);
        print('✅ Populated filtered display with ${filteredAuctionsForDisplay.length} items');
      }
      
      // Force UI update
      update();
      
      Get.snackbar(
        'All Data Loaded',
        'Loaded $pagesLoaded pages with ${auctionsCatalogueList.length} total items',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
    } catch (e) {
      print('❌ Error loading all data: $e');
      Get.snackbar(
        'Error',
        'Failed to load all data: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Comprehensive data source check

  // Show all data without any filtering
  void showAllDataWithoutAnyFiltering() {
    print('🔓 SHOWING ALL DATA WITHOUT ANY FILTERING...');
    
    if (auctionsCatalogueList.isNotEmpty) {
      // Copy all data to filtered display
      filteredAuctionsForDisplay.value = List.from(auctionsCatalogueList);
      print('✅ Showing all ${auctionsCatalogueList.length} auctions without filtering');
      
      // Force UI update
      update();
      
      Get.snackbar(
        'All Data Shown',
        'Showing all ${auctionsCatalogueList.length} auctions (no filtering)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      print('❌ No data available to show');
      Get.snackbar(
        'No Data',
        'No auction data available',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  // Check what's being filtered out
  void checkFilteringDetails() {
    print('🔍 CHECKING FILTERING DETAILS...');
    
    if (auctionsCatalogueList.isEmpty) {
      print('❌ No data to check filtering');
      return;
    }
    
    print('📊 Total auctions: ${auctionsCatalogueList.length}');
    print('📊 Current filtered: ${filteredAuctionsForDisplay.length}');
    print('📊 Selected tab: ${selectedTab.value}');
    
    // Check each auction's status
    print('📊 Auction status breakdown:');
    Map<String, int> statusCount = {};
    
    for (var auction in auctionsCatalogueList) {
      String status = _calculateAuctionStatus(auction);
      statusCount[status] = (statusCount[status] ?? 0) + 1;
      print('   - ${auction['title'] ?? 'No title'}: $status');
    }
    
    print('📊 Status summary:');
    statusCount.forEach((status, count) {
      print('   - $status: $count auctions');
    });
    
    // Show what should be shown for current tab
    List<Map<String, dynamic>> expectedFiltered = _filterAuctionsByTab(auctionsCatalogueList, selectedTab.value);
    print('📊 Expected for ${selectedTab.value} tab: ${expectedFiltered.length} auctions');
    
    // Show what's missing
    int missing = auctionsCatalogueList.length - expectedFiltered.length;
    if (missing > 0) {
      print('⚠️ $missing auctions are being filtered out');
      
      // Show which auctions are missing
      List<String> filteredTitles = expectedFiltered.map((a) => (a['title'] ?? 'No title').toString()).toList();
      List<String> allTitles = auctionsCatalogueList.map((a) => (a['title'] ?? 'No title').toString()).toList();
      
      print('📊 Missing auctions:');
      for (var title in allTitles) {
        if (!filteredTitles.contains(title)) {
          var auction = auctionsCatalogueList.firstWhere((a) => a['title'] == title);
          String status = _calculateAuctionStatus(auction);
          print('   - $title (Status: $status)');
        }
      }
    }
    
    Get.snackbar(
      'Filtering Details',
      'Total: ${auctionsCatalogueList.length}, Filtered: ${filteredAuctionsForDisplay.length}, Missing: $missing',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  // Comprehensive data source check

  // Load all available data with proper pagination
  Future<void> loadAllAvailableData() async {
    print('📄 LOADING ALL AVAILABLE DATA (133 auctions)...');
    
    // Reset pagination
    currentPage.value = 1;
    hasMoreData.value = true;
    
    // Clear existing data
    auctionsCatalogueList.clear();
    filteredAuctionsForDisplay.clear();
    
    print('📊 Starting to load all data...');
    print('   - Target: 133 auctions');
    print('   - Starting page: ${currentPage.value}');
    
    try {
      int totalLoaded = 0;
      int pagesLoaded = 0;
      
      // Load pages until we have all data or reach a reasonable limit
      while (hasMoreData.value && pagesLoaded < 20) { // Limit to 20 pages to prevent infinite loop
        print('📄 Loading page ${currentPage.value}...');
        
        await getAuctionCatalogueDataOptimized(fromTap: false);
        
        int newItems = auctionsCatalogueList.length - totalLoaded;
        totalLoaded = auctionsCatalogueList.length;
        pagesLoaded++;
        
        print('📊 After page $pagesLoaded:');
        print('   - Total loaded: $totalLoaded');
        print('   - New items: $newItems');
        print('   - hasMoreData: ${hasMoreData.value}');
        print('   - totalItems: ${totalItems.value}');
        
        // Check if we've loaded all available data
        if (totalLoaded >= totalItems.value) {
          print('✅ Reached total items limit: $totalItems');
          break;
        }
        
        // Small delay to prevent overwhelming the server
        await Future.delayed(Duration(milliseconds: 500));
      }
      
      print('✅ Loaded $pagesLoaded pages with $totalLoaded total items');
      
      // Also populate filtered display with all data
      if (auctionsCatalogueList.isNotEmpty) {
        filteredAuctionsForDisplay.value = List.from(auctionsCatalogueList);
        print('✅ Populated filtered display with ${filteredAuctionsForDisplay.length} items');
      }
      
      // Force UI update
      update();
      
      Get.snackbar(
        'All Data Loaded',
        'Loaded $pagesLoaded pages with $totalLoaded total items',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
    } catch (e) {
      print('❌ Error loading all data: $e');
      Get.snackbar(
        'Error',
        'Failed to load all data: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Show all data without any filtering

  // Check pagination state and data availability
  void checkPaginationState() {
    print('📄 CHECKING PAGINATION STATE...');
    
    print('📊 Current state:');
    print('   - currentPage: ${currentPage.value}');
    print('   - hasMoreData: ${hasMoreData.value}');
    print('   - totalItems: ${totalItems.value}');
    print('   - itemsPerPage: 10');
    
    print('📊 Data loaded:');
    print('   - auctionsCatalogueList.length: ${auctionsCatalogueList.length}');
    print('   - filteredAuctionsForDisplay.length: ${filteredAuctionsForDisplay.length}');
    
    // Calculate expected data
    int expectedTotal = totalItems.value;
    int currentlyLoaded = auctionsCatalogueList.length;
    int missingItems = expectedTotal - currentlyLoaded;
    
    print('📊 Analysis:');
    print('   - Expected total: $expectedTotal items');
    print('   - Currently loaded: $currentlyLoaded items');
    print('   - Missing items: $missingItems items');
    
    if (missingItems > 0) {
      print('⚠️ $missingItems items are missing!');
      print('   - This means pagination is not loading all data');
      print('   - Need to load ${(missingItems / 10).ceil()} more pages');
    } else {
      print('✅ All expected data is loaded');
    }
    
    // Check if pagination should be working
    if (hasMoreData.value && missingItems > 0) {
      print('📄 Pagination should continue - hasMoreData is true and items are missing');
    } else if (!hasMoreData.value && missingItems > 0) {
      print('⚠️ Pagination issue - hasMoreData is false but items are missing');
    } else if (hasMoreData.value && missingItems == 0) {
      print('⚠️ Pagination issue - hasMoreData is true but all items are loaded');
    }
    
    Get.snackbar(
      'Pagination Check',
      'Expected: $expectedTotal, Loaded: $currentlyLoaded, Missing: $missingItems',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: missingItems > 0 ? Colors.orange : Colors.green,
      colorText: Colors.white,
    );
  }

  // Load all available data with proper pagination

  // Debug and fix pagination by manually loading multiple pages
  Future<void> debugAndFixPagination() async {
    print('🔧 DEBUGGING AND FIXING PAGINATION...');
    
    // Clear existing data
    auctionsCatalogueList.clear();
    filteredAuctionsForDisplay.clear();
    
    // Reset pagination
    currentPage.value = 1;
    hasMoreData.value = true;
    
    print('📊 Starting pagination debug...');
    print('   - Target: 133 auctions');
    print('   - Starting page: ${currentPage.value}');
    
    try {
      int totalLoaded = 0;
      int pagesLoaded = 0;
      
      // Load first page
      print('📄 Loading page 1...');
      await getAuctionCatalogueDataOptimized(fromTap: true);
      totalLoaded = auctionsCatalogueList.length;
      pagesLoaded++;
      
      print('📊 After page 1:');
      print('   - Total loaded: $totalLoaded');
      print('   - hasMoreData: ${hasMoreData.value}');
      print('   - totalItems: ${totalItems.value}');
      
      // Continue loading pages manually
      while (hasMoreData.value && pagesLoaded < 15) {
        currentPage.value++;
        print('📄 Loading page ${currentPage.value}...');
        
        await getAuctionCatalogueDataOptimized(fromTap: false);
        
        int newItems = auctionsCatalogueList.length - totalLoaded;
        totalLoaded = auctionsCatalogueList.length;
        pagesLoaded++;
        
        print('📊 After page $pagesLoaded:');
        print('   - Total loaded: $totalLoaded');
        print('   - New items: $newItems');
        print('   - hasMoreData: ${hasMoreData.value}');
        print('   - totalItems: ${totalItems.value}');
        
        // Check if we've reached the total
        if (totalLoaded >= totalItems.value) {
          print(' Reached total items: $totalItems');
          break;
        }
        
        // Check if no new items were loaded
        if (newItems == 0) {
          print(' No new items loaded on page $pagesLoaded');
          break;
        }
        
        // Small delay
        await Future.delayed(Duration(milliseconds: 300));
      }
      
      print('Pagination debug completed:');
      print('   - Pages loaded: $pagesLoaded');
      print('   - Total items: $totalLoaded');
      print('   - Expected total: ${totalItems.value}');
      
      // Apply filtering to show all data
      if (auctionsCatalogueList.isNotEmpty) {
        await _updateFilteredAuctions();
        print('Applied filtering: ${filteredAuctionsForDisplay.length} items');
      }
      
      // Force UI update
      update();
      
      Get.snackbar(
        'Pagination Debug Complete',
        'Loaded $pagesLoaded pages with $totalLoaded items',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
    } catch (e) {
      print('Error in pagination debug: $e');
      Get.snackbar(
        'Error',
        'Pagination debug failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Check pagination state and data availability

  // Manually load multiple pages by overriding pagination
  Future<void> manuallyLoadMultiplePages() async {
    print('🔧 MANUALLY LOADING MULTIPLE PAGES...');
    
    // Clear existing data
    auctionsCatalogueList.clear();
    filteredAuctionsForDisplay.clear();
    
    print('📊 Starting manual page loading...');
    print('   - Target: 133 auctions');
    print('   - Will load 14 pages (10 items per page)');
    
    try {
      // Manually load 14 pages (133 items / 10 per page = 14 pages)
      for (int page = 1; page <= 14; page++) {
        print('📄 Manually loading page $page...');
        
        // Set current page
        currentPage.value = page;
        
        // Load data for this page
        await getAuctionCatalogueDataOptimized(fromTap: page == 1);
        
        print('After page $page:');
        print('   - Total loaded: ${auctionsCatalogueList.length}');
        print('   - hasMoreData: ${hasMoreData.value}');
        print('   - totalItems: ${totalItems.value}');
        
        // Small delay
        await Future.delayed(Duration(milliseconds: 200));
      }
      
      print('Manual page loading completed:');
      print('   - Total items loaded: ${auctionsCatalogueList.length}');
      print('   - Expected: 133 items');
      
      // Apply filtering to show all data
      if (auctionsCatalogueList.isNotEmpty) {
        await _updateFilteredAuctions();
        print('Applied filtering: ${filteredAuctionsForDisplay.length} items');
      }
      
      // Force UI update
      update();
      
      Get.snackbar(
        'Manual Loading Complete',
        'Loaded ${auctionsCatalogueList.length} items from 14 pages',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
    } catch (e) {
      print('Error in manual page loading: $e');
      Get.snackbar(
        'Error',
        'Manual loading failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Debug and fix pagination by manually loading multiple pages

  // Load all data and ensure proper filtering
  Future<void> loadAllDataWithProperFiltering() async {
    print('📄 LOADING ALL DATA WITH PROPER FILTERING...');
    
    // Clear existing data
    auctionsCatalogueList.clear();
    filteredAuctionsForDisplay.clear();
    
    print('📊 Starting to load all 133 auctions...');
    
    try {
      // Manually load 14 pages (133 items / 10 per page = 14 pages)
      for (int page = 1; page <= 14; page++) {
        print('📄 Loading page $page...');
        
        // Set current page
        currentPage.value = page;
        
        // Load data for this page
        await getAuctionCatalogueDataOptimized(fromTap: page == 1);
        
        print('📊 After page $page:');
        print('   - Total loaded: ${auctionsCatalogueList.length}');
        
        // Small delay
        await Future.delayed(Duration(milliseconds: 200));
      }
      
      print('All data loaded: ${auctionsCatalogueList.length} items');
      
      // Now apply proper filtering for the current tab
      print('Applying filtering for current tab: ${selectedTab.value}');
      
      if (auctionsCatalogueList.isNotEmpty) {
        // Apply filtering manually
        List<Map<String, dynamic>> filtered = _filterAuctionsByTab(auctionsCatalogueList, selectedTab.value);
        filteredAuctionsForDisplay.value = filtered;
        
        print('Filtering applied:');
        print('   - Total auctions: ${auctionsCatalogueList.length}');
        print('   - Filtered for ${selectedTab.value}: ${filteredAuctionsForDisplay.length}');
        
        // Show breakdown by status
        Map<String, int> statusCount = {};
        for (var auction in auctionsCatalogueList) {
          String status = _calculateAuctionStatus(auction);
          statusCount[status] = (statusCount[status] ?? 0) + 1;
        }
        
        print('Status breakdown:');
        statusCount.forEach((status, count) {
          print('   - $status: $count auctions');
        });
      }
      
      // Force UI update
      update();
      
      Get.snackbar(
        'All Data Loaded & Filtered',
        'Loaded ${auctionsCatalogueList.length} total, ${filteredAuctionsForDisplay.length} for ${selectedTab.value}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
    } catch (e) {
      print('Error loading all data: $e');
      Get.snackbar(
        'Error',
        'Failed to load all data: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Manually load multiple pages by overriding pagination

  // Helper method to safely get search text
  String getSearchText() {
    try {
      return isSearchingController.text.trim();
    } catch (e) {
      print('isSearchingController not initialized, returning empty string');
      return '';
    }
  }

  // Auto-load assets data when assets view is displayed
  Future<void> loadAssetsDataIfNeeded() async {
    if (!showCatalogueAuctionWidget.value && 
        assetsData.isEmpty && 
        !isAssetsLoading.value &&
        catalogueAuctionListId.value > 0) {
      print('🔍 Auto-loading assets data for auction ID: ${catalogueAuctionListId.value}');
      
      // Get search brand safely
      String searchBrand = '';
      try {
        searchBrand = getSearchText();
      } catch (e) {
        print('⚠️ getSearchText not initialized, using empty search brand');
        searchBrand = '';
      }
      
      await getAuctionCatalogueDataById(
        id: catalogueAuctionListId.value,
        categoryId: selectedCategoryId.value,
        searchBrand: searchBrand,
        fromTap: true,
        showAll: false, // Keep pagination behavior but fetch all data
      );
    }
  }

  // Optimized auction catalogue data loading with better error handling and caching
}