import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../utils/theme_data/color_util.dart';
import '../../../controller/auction_controller/auction_controller_v1.dart';

class AuctionSearchWidget extends StatelessWidget {
  final bool showSuggestions;
  final bool showResultsCount;
  final Function(String)? onSearchSubmitted;
  final Function(String)? onSearchChanged;
  final Function()? onClearSearch;
  
  const AuctionSearchWidget({
    super.key,
    this.showSuggestions = true,
    this.showResultsCount = true,
    this.onSearchSubmitted,
    this.onSearchChanged,
    this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuctionControllerV1>(
      builder: (controller) {
        return Container(
          margin: EdgeInsets.symmetric(vertical: 10.h),
          padding: EdgeInsets.symmetric(horizontal: 15.w),
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(25.r),
            border: Border.all(color: lightGray),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.search,
                    color: taupeGray,
                    size: 20.sp,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: TextField(
                      controller: controller.searchController,
                      decoration: InputDecoration(
                        hintText: 'Search auctions, lots, brands...',
                        hintStyle: TextStyle(
                          color: taupeGray,
                          fontSize: 14.sp,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                        suffixIcon: controller.searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  color: taupeGray,
                                  size: 18.sp,
                                ),
                                onPressed: () {
                                  controller.clearSearchEnhanced();
                                  onClearSearch?.call();
                                },
                              )
                            : null,
                      ),
                      onChanged: (value) {
                        controller.performSearchWithDebounce(value);
                        onSearchChanged?.call(value);
                      },
                      onSubmitted: (value) {
                        controller.performSearchWithDebounce(value);
                        onSearchSubmitted?.call(value);
                      },
                    ),
                  ),
                ],
              ),
              
              // Search suggestions
              if (showSuggestions && controller.searchController.text.isNotEmpty)
                Container(
                  margin: EdgeInsets.only(top: 8.h),
                  constraints: BoxConstraints(maxHeight: 150.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Obx(() {
                    final suggestions = controller.getSearchSuggestions(controller.searchController.text);
                    if (suggestions.isEmpty) {
                      return Container(
                        padding: EdgeInsets.all(16.w),
                        child: Text(
                          'No suggestions found',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12.sp,
                          ),
                        ),
                      );
                    }
                    
                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: suggestions.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.history,
                            size: 16.sp,
                            color: Colors.grey,
                          ),
                          title: Text(
                            suggestions[index],
                            style: TextStyle(fontSize: 13.sp),
                          ),
                          onTap: () {
                            controller.searchController.text = suggestions[index];
                            controller.performSearchWithDebounce(suggestions[index]);
                          },
                        );
                      },
                    );
                  }),
                ),
              
              // Search results count and loading indicator
              if (showResultsCount && controller.isSearchActive.value)
                Container(
                  margin: EdgeInsets.only(top: 8.h),
                  child: Obx(() {
                    return Row(
                      children: [
                        Icon(
                          Icons.search,
                          size: 14.sp,
                          color: Colors.grey,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          '${controller.searchResultCount.value} results found',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey,
                          ),
                        ),
                        if (controller.isSearchLoading.value) ...[
                          SizedBox(width: 12.w),
                          SizedBox(
                            width: 14.sp,
                            height: 14.sp,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (controller.lastSearchQuery.value.isNotEmpty)
                          Text(
                            'for "${controller.lastSearchQuery.value}"',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey.shade600,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    );
                  }),
                ),
            ],
          ),
        );
      },
    );
  }
}

class AuctionSearchFilterWidget extends StatelessWidget {
  final Function(String, dynamic)? onFilterChanged;
  final Function()? onClearFilters;
  
  const AuctionSearchFilterWidget({
    super.key,
    this.onFilterChanged,
    this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuctionControllerV1>(
      builder: (controller) {
        return Container(
          margin: EdgeInsets.symmetric(vertical: 8.h),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.filter_list, size: 16.sp, color: Colors.grey),
                  SizedBox(width: 8.w),
                  Text(
                    'Search Filters',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      controller.clearAllSearchFilters();
                      onClearFilters?.call();
                    },
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              
              // Category Filter
              _buildFilterSection(
                'Category',
                ['All', 'Modern Independents', 'Vintage Watches', 'Pocket Watches'],
                controller.searchFilters['category'] ?? 'All',
                (value) {
                  controller.setSearchFilter('category', value);
                  onFilterChanged?.call('category', value);
                },
              ),
              
              SizedBox(height: 8.h),
              
              // Price Range Filter
              _buildPriceRangeFilter(controller),
              
              SizedBox(height: 8.h),
              
              // Status Filter
              _buildFilterSection(
                'Status',
                ['All', 'Live', 'Upcoming', 'Past'],
                controller.searchFilters['status'] ?? 'All',
                (value) {
                  controller.setSearchFilter('status', value);
                  onFilterChanged?.call('status', value);
                },
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildFilterSection(
    String title,
    List<String> options,
    String selectedValue,
    Function(String) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 4.h),
        Wrap(
          spacing: 8.w,
          children: options.map((option) {
            final isSelected = option == selectedValue;
            return GestureDetector(
              onTap: () => onChanged(option),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: isSelected ? Colors.white : Colors.grey.shade700,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
  
  Widget _buildPriceRangeFilter(AuctionControllerV1 controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Price Range',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 4.h),
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Min Price',
                  hintStyle: TextStyle(fontSize: 11.sp),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 11.sp),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    final price = double.tryParse(value);
                    if (price != null) {
                      controller.setSearchFilter('minPrice', price);
                    }
                  } else {
                    controller.clearSearchFilter('minPrice');
                  }
                },
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'to',
              style: TextStyle(fontSize: 11.sp, color: Colors.grey),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Max Price',
                  hintStyle: TextStyle(fontSize: 11.sp),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 11.sp),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    final price = double.tryParse(value);
                    if (price != null) {
                      controller.setSearchFilter('maxPrice', price);
                    }
                  } else {
                    controller.clearSearchFilter('maxPrice');
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}