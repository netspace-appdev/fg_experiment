import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:searchfield/searchfield.dart';

import '../../controller/buy_controller/buy_controller_v1.dart';
import '../../utils/theme_data/color_util.dart';
import '../../utils/widgets/custom_widgets.dart';

class ProductDataOpenClassV1 extends StatelessWidget {
  //final int index;
  //final ScrollController scrollController;
  final BuyNowControllerV1 buyNowControllerV1 =Get.find();
  ProductDataOpenClassV1({
    super.key,
  //  required this.index,
   // required this.scrollController,
  });


  void _scrollToField() {
   /* Future.delayed(const Duration(milliseconds: 300), () {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });*/
  }

  void _handleTapOutside(BuildContext context) {
    final currentValue = buyNowControllerV1.isSearchingController.text;
    if (currentValue.isNotEmpty && !buyNowControllerV1.brands.contains(currentValue)) {
      buyNowControllerV1.isSearchingController.clear();
    }
    FocusScope.of(context).unfocus();
    buyNowControllerV1.isDropdownOpen.value = false;
  }

  Widget searchChild(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12),
    child: Text(text, style: const TextStyle(fontSize: 18, color: Colors.black)),
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (buyNowControllerV1.focus.hasFocus) {
          _handleTapOutside(context);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              getCustomText(
                //"${buyNowPageController.filterList[index]}",
                "Brands",
                20.sp,
                darkGray,
                weight: FontWeight.w400,
              ),
              const Spacer(),
              Obx(() => InkWell(
                onTap: () => buyNowControllerV1.dataValue.value = !buyNowControllerV1.dataValue.value,
                child: Icon(
                  buyNowControllerV1.dataValue.value ? Icons.expand_more_outlined : Icons.expand_less,
                  color: darkGray,
                ),
              )),
            ],
          ),

          /// Expand/Collapse section
          Obx(() => buyNowControllerV1.dataValue.value
              ? Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                verSpace(10.h),
                SearchField(
                  onTap: () {
                    if (buyNowControllerV1.isSelectedBrands.text.isEmpty) {
                      buyNowControllerV1.focus.requestFocus();
                      _scrollToField();
                    }
                  },
                  suggestionDirection: SuggestionDirection.down,
                  onSearchTextChanged: (query) {
                    buyNowControllerV1.isSearchingController.text = query;
                    final filter = buyNowControllerV1.brands.where((e) => e.toLowerCase().contains(query.toLowerCase())).toList();
                    return filter.map((e) => SearchFieldListItem<String>(e, child: searchChild(e))).toList();
                  },
                  controller: buyNowControllerV1.isSearchingController,
                  emptyWidget: Container(
                    color: whiteColor,
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: Obx(() => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        buyNowControllerV1.isNoDataFoundClickable.value
                            ? RichText(
                            text: TextSpan(
                              text: "noDataTemplatesFound",
                              style: TextStyle(fontSize: 14.sp, color: black131313),
                              children: <TextSpan>[
                                TextSpan(
                                  text: 'clickHereToAdd',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ))
                            : getCustomText('No options', 14.sp, black131313),
                      ],
                    )),
                  ),
                  onSubmit: (value) {
                    if (!buyNowControllerV1.brands.contains(value)) {
                      buyNowControllerV1.isSearchingController.clear();
                    }
                  },
                  autofocus: false,
                  key: const Key('searchfield'),
                  hint: 'Select Brand Name',
                  itemHeight: 50,
                  onTapOutside: (_) => _handleTapOutside(context),
                  suggestionStyle: const TextStyle(fontSize: 18, color: Colors.black),
                  searchInputDecoration: SearchInputDecoration(
                    searchStyle: const TextStyle(fontSize: 18, color: Colors.black),
                    hintStyle: const TextStyle(fontSize: 18, color: Colors.grey),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.r),
                      borderSide: const BorderSide(width: 1, color: Colors.blue),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.r),
                      borderSide: BorderSide(width: 1, color: taupeGray),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.r),
                      borderSide: const BorderSide(width: 1, color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(buyNowControllerV1.focus.hasFocus ? Icons.expand_less : Icons.expand_more_rounded),
                      onPressed: () {
                        buyNowControllerV1.focus.hasFocus
                            ? FocusScope.of(context).unfocus()
                            : FocusScope.of(context).requestFocus(buyNowControllerV1.focus);
                      },
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 15.w),
                  ),
                  suggestionsDecoration: SuggestionDecoration(
                    elevation: 8.0,
                    selectionColor: Colors.grey,
                    color: whiteColor,

                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(5),
                      bottomRight: Radius.circular(5),
                    ),
                  ),
                  suggestions: buyNowControllerV1.brands.map((e) => SearchFieldListItem<String>(e, child: searchChild(e))).toList(),
                  focusNode: buyNowControllerV1.focus,
                  suggestionState: Suggestion.expand,
                  onSuggestionTap: (SearchFieldListItem<String> item) {
                    buyNowControllerV1.isSelectedBrands
                      ..text = item.searchKey
                      ..selection = TextSelection.fromPosition(TextPosition(offset: item.searchKey.length));
                    buyNowControllerV1.isSearchingController.text = item.searchKey;
                    FocusScope.of(context).unfocus();
                  },
                ),
              ],
            ),
          )
              : const SizedBox()),

          verSpace(10.h),
          Obx(() => buyNowControllerV1.dataValue.value ? const SizedBox() : Divider(color: Colors.grey.shade300)),
        ],
      ),
    );
  }
}
