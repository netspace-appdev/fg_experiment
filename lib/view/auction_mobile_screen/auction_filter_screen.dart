import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:searchfield/searchfield.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import 'package:shaerylproject/utils/widgets/custom_widgets.dart';

import '../../utils/constants/constants.dart';
import '../../utils/widgets/button.dart';
import 'auction_mobile_screen.dart';

class AuctionFilterScreen extends StatefulWidget {
  const AuctionFilterScreen({super.key});

  @override
  State<AuctionFilterScreen> createState() => _AuctionFilterScreenState();
}

class _AuctionFilterScreenState extends State<AuctionFilterScreen> {
  
  final ScrollController _scrollController = ScrollController();
   var brands = <String>[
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
    'Gubelin',
    'Haas',
    'Harry Winston',
    'H. Moser & Cie',
    'International Watch Company, IWC',
    'Jaeger-LeCoultre',
    'Laurent Ferrier',
    'Longines',
    'MB&F',
    'Officine Panerai',
    'Omega',
    'Parmigiani Fleurier',
    'Patek Philippe',
    'Piaget',
    'Richard Mille',
    'Roger Dubuis',
    'Rolex',
    'Romain Gauthier',
    'Tiffany & Co.',
    'Tudor',
    'Ulysse Nardin',
    'Urwerk',
    'Vacheron Constantin',
    'Zenith',
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToFocusedField(FocusNode focusNode) {
    Future.delayed(Duration(milliseconds: 300), () {
      if (focusNode.hasFocus) {
        _scrollController.animateTo(
          focusNode.offset.dy,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              verSpace(20.h),
              Row(
                children: [
                  getCustomText(
                    StringFile.filterBy,
                    23.sp,
                    black131313,
                    weight: FontWeight.w600,
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      Get.back();
                     auctionController.getAuctionCatalogueDataById(id: catalogueAuctionListId.value, categoryId: auctionController.selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text, fromTap: true);
                      // auctionController.isSearchingController.clear();
                    },
                    child: const Icon(Icons.close),
                  ),
                ],
              ),
              verSpace(50.h),
              Column(
                children: List.generate(
                  auctionController.filterList.length,
                  (index) => ProductDataOpenClass(index: index, scrollController: _scrollController),
                ),
              ),
              // const Spacer(),
              verSpace(10.h),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.end,
              //   children: [
              //     CustomAppButton(
              //       text: StringFile.reset,
              //       color: backgroundColor,
              //       textColor: black131313,
              //       border: Border.all(color: lightBlack),
              //       buttonTapped: () {
              //         setState(() {
              //           // auctionController.minPriceController.clear();
              //           // auctionController.maxPriceController.clear();
              //           // auctionController.startDateController.clear();
              //           // auctionController.endDateController.clear();
              //           // auctionController.isSearchingController.clear();
              //           // auctionController.formattedStartDate.value = '';
              //           // auctionController.formattedEndDate.value = '';
              //           // auctionController.isSelectedBrands.clear();
              //           auctionController.isSearchingController.clear();
              //           printMyLog("Formatted Start Date reset to: ${auctionController.formattedStartDate}");
              //           printMyLog("Formatted End Date reset to: ${auctionController.formattedEndDate}");
              //         });
              //       },
              //       horizontal: 25.w,
              //     ),
              //     horSpace(10.w),
              //     CustomAppButton(
              //       text: StringFile.apply,
              //       color: black131313,
              //       textColor: backgroundColor,
              //       horizontal: 25.w,
              //       buttonTapped: () async{
              //         // First unfocus to force the field to commit any pending changes
              //             FocusScope.of(context).unfocus();
                          
              //             // Add a small delay to ensure the controller updates
              //             await Future.delayed(const Duration(milliseconds: 50));
                          
              //             final currentValue = auctionController.isSearchingController.text;
              //             debugPrint("Current search value: $currentValue");
                          
              //             if (currentValue.isNotEmpty && !brands.contains(currentValue)) {
              //               // Invalid value - clear it
              //               auctionController.isSearchingController.clear();
              //             } else  {
              //            Get.back();
              //           auctionController.getAuctionData(
              //             fromTap: true,
              //             auctionController.selectedText.value,
              //             selectedCategoryId.value,
              //             auctionController.isSearchingController.text,
              //           );
              //           auctionController.getAuctionCatalogueDataById(id: catalogueAuctionListId.value, categoryId: selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text, fromTap: true);
              //           auctionController.getAuctionAllCountsCall(auctionController.isSearchingController.text);
              //           auctionController.isSearchingController.clear();
              //           auctionController.isActive.value = true;
              //           }
              //       },
              //     ),
              //   ],
              // ),
              
              verSpace(500.h),
            ],
          ).paddingAll(16.w),
        ),
      ),
    );
  }
}

class ProductDataOpenClass extends StatefulWidget {
  final index;
  final ScrollController scrollController;
  const ProductDataOpenClass({
    super.key,
    this.index,
    required this.scrollController,
  });

  @override
  State<ProductDataOpenClass> createState() => _ProductDataOpenClassState();
}

class _ProductDataOpenClassState extends State<ProductDataOpenClass> {
  final focus = FocusNode();
  bool dataValue = true;
  RxInt selectPrice = 0.obs;
  bool isDropdownOpen = false;
  final TextEditingController searchController = TextEditingController();
  final FocusNode focusNode = FocusNode();
 
  @override
  void initState() {
    // brands = [
    //   'A. Lange & Soehne',
    //   'Audemars Freres',
    //   'Audemars Piguet',
    //   'Aventist',
    //   'Breguet',
    //   'Cartier',
    //   'Chopard',
    //   'Christophe Claret',
    //   'Daniel Roth',
    //   'De Bethune',
    //   'F.P. Journe',
    //   'Gerald Genta',
    //   'Girard-Perregaux',
    //   'Glashutte Original',
    //   'Gubelin',
    //   'Haas',
    //   'Harry Winston',
    //   'H. Moser & Cie',
    //   'International Watch Company, IWC',
    //   'Jaeger-LeCoultre',
    //   'Laurent Ferrier',
    //   'Longines',
    //   'MB&F',
    //   'Officine Panerai',
    //   'Omega',
    //   'Parmigiani Fleurier',
    //   'Patek Philippe',
    //   'Piaget',
    //   'Richard Mille',
    //   'Roger Dubuis',
    //   'Rolex',
    //   'Romain Gauthier',
    //   'Tiffany & Co.',
    //   'Tudor',
    //   'Ulysse Nardin',
    //   'Urwerk',
    //   'Vacheron Constantin',
    //   'Zenith',
    // ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focus.addListener(() => _scrollToField(focus));
      auctionController.getBrandName();
      focus.addListener(() {
      if (!focus.hasFocus) {
        _handleTapOutside();
      }
  });
    });
    // Add controller listener for debugging
    auctionController.isSearchingController.addListener(() {
      debugPrint("Controller value changed to: ${auctionController.isSearchingController.text}");
    });
    super.initState();
  }

  TextEditingController controller = TextEditingController();
  DateTime selectedDate = DateTime.now();
  DateTime selectedEndDate = DateTime.now();
  bool isNoDataFoundClickable = false;

  void _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        auctionController.startDateController.text = DateFormat('dd/MM/yyyy').format(selectedDate);
        auctionController.formattedStartDate.value = DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'").format(selectedDate.toUtc());
        printMyLog("formattedDate ===> ${auctionController.formattedStartDate}");
      });
    }
  }

  void _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedEndDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedEndDate) {
      setState(() {
        selectedEndDate = picked;
        auctionController.endDateController.text = DateFormat('dd/MM/yyyy').format(selectedEndDate);
        auctionController.formattedEndDate.value = DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'").format(selectedEndDate.toUtc());
        printMyLog("formattedDate ===> ${auctionController.formattedEndDate}");
      });
    }
  }

  var brands = <String>[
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
    'Gubelin',
    'Haas',
    'Harry Winston',
    'H. Moser & Cie',
    'International Watch Company, IWC',
    'Jaeger-LeCoultre',
    'Laurent Ferrier',
    'Longines',
    'MB&F',
    'Officine Panerai',
    'Omega',
    'Parmigiani Fleurier',
    'Patek Philippe',
    'Piaget',
    'Richard Mille',
    'Roger Dubuis',
    'Rolex',
    'Romain Gauthier',
    'Tiffany & Co.',
    'Tudor',
    'Ulysse Nardin',
    'Urwerk',
    'Vacheron Constantin',
    'Zenith',
  ];

  void _scrollToField(FocusNode focusNode) {
    if (focusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 300), () {
        widget.scrollController.animateTo(
          widget.scrollController.offset + 150.0, // Adjust for your UI
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    }
  }
  
  void _handleTapOutside() {
  final currentValue = auctionController.isSearchingController.text;
  if (currentValue.isNotEmpty && !brands.contains(currentValue)) {
    if (mounted) {
      setState(() {
        auctionController.isSearchingController.clear();
      });
    }
  }
  FocusScope.of(context).unfocus();
  setState(() => isDropdownOpen = false);
}
  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
    if (focus.hasFocus) {
      _handleTapOutside();
    }
  },
  behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              getCustomText("${auctionController.filterList[widget.index]}", 20.sp, darkGray, weight: FontWeight.w400),
              const Spacer(),
              InkWell(
                onTap: () {
                  setState(() {
                    dataValue = !dataValue;
                  });
                },
                child: Icon(
                  dataValue == true ? Icons.expand_more_outlined : Icons.expand_less,
                  color: darkGray,
                ),
              ),
            ],
          ),
          // dataValue == true
          //     ? Padding(
          //   padding: const EdgeInsets.only(top: 10.0),
          //   child: widget.index == 0
          //       ? Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       Row(
          //         children: [
          //           Expanded(
          //               child: FilterTextField(
          //                 onTap: () {
          //                   setState(() {
          //                     _selectStartDate(context);
          //                   });
          //                 },
          //                 filled: true,
          //                 readOnly: true,
          //                 // hintText: StringFile.dateHintText,
          //                 hintText: '',
          //                 controller:
          //                 auctionController.startDateController,
          //                 suffixIcon: IconButton(
          //                   icon: const Icon(Icons.keyboard_arrow_down),
          //                   onPressed: () {
          //                     setState(() {
          //                       _selectStartDate(context);
          //                     });
          //                   },
          //                 ),
          //               )),
          //           horSpace(10.w),
          //           Expanded(
          //             child: FilterTextField(
          //               onTap: () {
          //                 setState(() {
          //                   _selectEndDate(context);
          //                 });
          //               },
          //               // hintText: StringFile.dateHintText,
          //               hintText: '',
          //               controller:
          //               auctionController.endDateController,
          //               filled: true,
          //               readOnly: true,
          //               suffixIcon: IconButton(
          //                 icon:
          //                 const Icon(Icons.keyboard_arrow_down),
          //                 onPressed: () {
          //                   setState(() {
          //                     _selectEndDate(context);
          //                   });
          //                 },
          //               ),
          //             ),
          //           ),
          //         ],
          //       ),
          //       verSpace(15.h),
          //       getCustomText(
          //         StringFile.basedOnDate,
          //         13.sp,
          //         mediumGray,
          //         weight: FontWeight.w300,
          //       ),
          //     ],
          //   )
          //       : widget.index == 1
          //       ? Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       verSpace(15.h),
          //       Row(
          //         children: [
          //           Expanded(
          //             child: FilterTextField(
          //               keyboardType: TextInputType.number,
          //               hintText: '0',
          //               controller: auctionController
          //                   .minPriceController,
          //             ),
          //           ),
          //           horSpace(10.w),
          //           Expanded(
          //             child: FilterTextField(
          //               keyboardType: TextInputType.number,
          //               hintText: '0',
          //               controller: auctionController
          //                   .maxPriceController,
          //             ),
          //           ),
          //         ],
          //       ),
          //       verSpace(15.h),
          //       getCustomText(
          //         StringFile.basedOnTheEstimateRange,
          //         13.sp,
          //         mediumGray,
          //         weight: FontWeight.w300,
          //       ),
          //     ],
          //   )
          //       : Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       verSpace(10.h),
          //       SearchField(
          //         suggestionDirection: SuggestionDirection.down,
          //         onSearchTextChanged: (query) {
          //           final filter = brands
          //               .where((element) => element
          //               .toLowerCase()
          //               .contains(query.toLowerCase()))
          //               .toList();
          //           return filter
          //               .map((e) => SearchFieldListItem<String>(
          //               e,
          //               child: searchChild(e)))
          //               .toList();
          //         },
          //         controller:
          //         auctionController.isSelectedBrands,
          //         autovalidateMode:
          //         AutovalidateMode.onUserInteraction,
          //         emptyWidget: Container(
          //           color: whiteColor,
          //           padding: EdgeInsets.only(
          //             top: 15.h,
          //             bottom: 10.h,
          //           ),
          //           child: Row(
          //             mainAxisAlignment:
          //             MainAxisAlignment.center,
          //             children: [
          //               isNoDataFoundClickable
          //                   ? RichText(
          //                   text: TextSpan(
          //                     text: "noDataTemplatesFound",
          //                     style: TextStyle(
          //                       fontSize: 14.sp,
          //                       color: black131313,
          //                     ),
          //                     children: <TextSpan>[
          //                       TextSpan(
          //                         text: 'clickHereToAdd',
          //                         style: TextStyle(
          //                           fontSize: 14.sp,
          //                           color: Colors.blue,
          //                           decoration: TextDecoration
          //                               .underline,
          //                         ),
          //                       ),
          //                     ],
          //                   ))
          //                   : getCustomText(
          //                 'No options',
          //                 14.sp,
          //                 black131313,
          //               ),
          //             ],
          //           ),
          //         ),
          //         onSubmit: (x) {},
          //
          //         autofocus: false,
          //         key: const Key('searchfield'),
          //         hint: 'Select Brand Name',
          //         itemHeight: 50,
          //         onTapOutside: (x) {},
          //         suggestionStyle: const TextStyle(
          //             fontSize: 18, color: Colors.black),
          //         searchStyle: const TextStyle(
          //             fontSize: 18, color: Colors.black),
          //         searchInputDecoration: InputDecoration(
          //           hintStyle: const TextStyle(
          //               fontSize: 18, color: Colors.grey),
          //           focusedBorder: OutlineInputBorder(
          //             borderRadius: BorderRadius.circular(5.r),
          //             borderSide: const BorderSide(
          //               width: 1,
          //               color: Colors.blue,
          //               style: BorderStyle.solid,
          //             ),
          //           ),
          //           enabledBorder: OutlineInputBorder(
          //             borderRadius: BorderRadius.circular(5.r),
          //             borderSide: BorderSide(
          //               width: 1,
          //               color: taupeGray,
          //               style: BorderStyle.solid,
          //             ),
          //           ),
          //           border: OutlineInputBorder(
          //             borderRadius: BorderRadius.circular(5.r),
          //             borderSide: const BorderSide(
          //               width: 1,
          //               color: Colors.black,
          //               style: BorderStyle.solid,
          //             ),
          //           ),
          //           suffixIcon:
          //           const Icon(Icons.expand_more_rounded),
          //           contentPadding: EdgeInsets.symmetric(
          //             horizontal: 15.w,
          //           ),
          //         ),
          //         suggestionsDecoration: SuggestionDecoration(
          //           elevation: 8.0,
          //           selectionColor: Colors.blue,
          //           color: whiteColor,
          //           borderRadius: const BorderRadius.only(
          //             bottomLeft: Radius.circular(5),
          //             bottomRight: Radius.circular(5),
          //           ),
          //         ),
          //         suggestions: brands
          //             .map((e) => SearchFieldListItem<String>(e,
          //             child: searchChild(e)))
          //             .toList(),
          //         focusNode: focus,
          //         suggestionState: Suggestion.expand,
          //         onSuggestionTap:
          //             (SearchFieldListItem<String> x) {},
          //       ),
          //     ],
          //   ),
          // )
          //     : const SizedBox(),
          dataValue == true
              ? Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verSpace(10.h),
      
                      // SearchField(
                      //   suggestionDirection: SuggestionDirection.down,
                      //   onSearchTextChanged: (query) {
                      //     final filter = auctionController.brandNameModel.value.data?.brands?.where((element) => element
                      //         .toLowerCase()
                      //         .contains(query.toLowerCase()))
                      //         .toList();
                      //     return filter?.map((e) => SearchFieldListItem<String>(e,
                      //         child: searchChild(e)))
                      //         .toList();
                      //   },
                      //   // controller: auctionController.isSelectedBrands,
                      //   controller: auctionController.isSearchingController,  // This should hold the selected brand
                      //   autovalidateMode: AutovalidateMode.onUserInteraction,
                      //   emptyWidget: Container(
                      //     color: whiteColor,
                      //     padding: EdgeInsets.only(
                      //       top: 15.h,
                      //       bottom: 10.h,
                      //     ),
                      //     child: Row(
                      //       mainAxisAlignment: MainAxisAlignment.center,
                      //       children: [
                      //         isNoDataFoundClickable
                      //             ? RichText(
                      //             text: TextSpan(
                      //               text: "noDataTemplatesFound",
                      //               style: TextStyle(
                      //                 fontSize: 14.sp,
                      //                 color: black131313,
                      //               ),
                      //               children: <TextSpan>[
                      //                 TextSpan(
                      //                   text: 'clickHereToAdd',
                      //                   style: TextStyle(
                      //                     fontSize: 14.sp,
                      //                     color: Colors.blue,
                      //                     decoration: TextDecoration.underline,
                      //                   ),
                      //                 ),
                      //               ],
                      //             ))
                      //             : getCustomText(
                      //           'No options',
                      //           14.sp,
                      //           black131313,
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      //   onSubmit: (x) {},
                      //   autofocus: false,
                      //   key: const Key('searchfield'),
                      //   hint: 'Select Brand Name',
                      //   itemHeight: 50,
                      //   onTapOutside: (_) {
                      //     // When the user taps outside, close the dropdown
                      //     FocusScope.of(context).unfocus();
                      //     focus.unfocus();
                      //
                      //   },
                      //   suggestionStyle: const TextStyle(fontSize: 18, color: Colors.black),
                      //   searchStyle: const TextStyle(fontSize: 18, color: Colors.black),
                      //   searchInputDecoration: InputDecoration(
                      //     hintStyle: const TextStyle(fontSize: 18, color: Colors.grey),
                      //     focusedBorder: OutlineInputBorder(
                      //       borderRadius: BorderRadius.circular(5.r),
                      //       borderSide: const BorderSide(
                      //         width: 1,
                      //         color: Colors.blue,
                      //         style: BorderStyle.solid,
                      //       ),
                      //     ),
                      //     enabledBorder: OutlineInputBorder(
                      //       borderRadius: BorderRadius.circular(5.r),
                      //       borderSide: BorderSide(
                      //         width: 1,
                      //         color: taupeGray,
                      //         style: BorderStyle.solid,
                      //       ),
                      //     ),
                      //     border: OutlineInputBorder(
                      //       borderRadius: BorderRadius.circular(5.r),
                      //       borderSide: const BorderSide(
                      //         width: 1,
                      //         color: Colors.black,
                      //         style: BorderStyle.solid,
                      //       ),
                      //     ),
                      //     suffixIcon: const Icon(Icons.expand_more_rounded),
                      //     contentPadding: EdgeInsets.symmetric(
                      //       horizontal: 15.w,
                      //     ),
                      //   ),
                      //   suggestionsDecoration: SuggestionDecoration(
                      //     elevation: 8.0,
                      //     selectionColor: Colors.blue,
                      //     color: whiteColor,
                      //     borderRadius: const BorderRadius.only(
                      //       bottomLeft: Radius.circular(5),
                      //       bottomRight: Radius.circular(5),
                      //     ),
                      //   ),
                      //   // suggestions: brands
                      //   //     .map((e) => SearchFieldListItem<String>(e,
                      //   //     child: searchChild(e)))
                      //   //     .toList(),
                      //   suggestions: (auctionController.brandNameModel.value.data?.brands ?? [])
                      //       .map((e) => SearchFieldListItem<String>(
                      //     e,
                      //     child: searchChild(e),
                      //   ))
                      //       .toList(),
                      //   focusNode: focus,
                      //   suggestionState: Suggestion.expand,
                      //   onSuggestionTap: (SearchFieldListItem<String> item) {
                      //     // When a brand is selected, update the text field with the selected brand
                      //     setState(() {
                      //       auctionController.isSearchingController.text = item.searchKey ?? '';
                      //       FocusScope.of(context).unfocus(); // Dismiss the keyboard when an item is selected
                      //     });
                      //   },
                      // ),
                      SearchField(
                        suggestionDirection: SuggestionDirection.down,
                        onSearchTextChanged: (query) {
                         // Force synchronous update
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            auctionController.isSearchingController.text = query;
                          });
                          // final filter = auctionController.brandNameModel.value.data?.brands?.where((element) => element.toLowerCase().contains(query.toLowerCase())).toList();
                          final filter = brands.where((element) => element.toLowerCase().contains(query.toLowerCase())).toList();
                          
                          return filter?.map((e) => SearchFieldListItem<String>(e, child: searchChild(e))).toList();
                        },
                       // controller: auctionController.isSelectedBrands,
                        controller: auctionController.isSearchingController, // This should hold the selected brand
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        emptyWidget: Container(
                          color: whiteColor,
                          padding: EdgeInsets.only(
                            top: 15.h,
                            bottom: 10.h,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              isNoDataFoundClickable
                                  ? RichText(
                                      text: TextSpan(
                                      text: "noDataTemplatesFound",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: black131313,
                                      ),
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
                                  : getCustomText(
                                      'No options',
                                      14.sp,
                                      black131313,
                                    ),
                            ],
                          ),
                        ),
                        onSubmit: (value) {
                          if (!brands.contains(value)) {
                            setState(() {
                              auctionController.isSearchingController.clear(); // Reset the field
                            });
                          }
                        },
                        autofocus: false,
                        key: const Key('searchfield'),
                        hint: 'Select Brand Name',
                        itemHeight: 50,
                        onTapOutside: (_) {
                          FocusScope.of(context).unfocus();
                          setState(() {
                            isDropdownOpen = false;
                          });
                          _handleTapOutside();
                        },
      
                        suggestionStyle: const TextStyle(fontSize: 18, color: Colors.black),
      
                        searchInputDecoration: SearchInputDecoration(
                          searchStyle: const TextStyle(fontSize: 18, color: Colors.black),
                          hintStyle: const TextStyle(fontSize: 18, color: Colors.grey),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.r),
                            borderSide: const BorderSide(
                              width: 1,
                              color: Colors.blue,
                              style: BorderStyle.solid,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.r),
                            borderSide: BorderSide(
                              width: 1,
                              color: taupeGray,
                              style: BorderStyle.solid,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.r),
                            borderSide: const BorderSide(
                              width: 1,
                              color: Colors.black,
                              style: BorderStyle.solid,
                            ),
                          ),
                          suffixIcon: GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (isDropdownOpen) {
                                    FocusScope.of(context).unfocus(); // Close dropdown
                                  } else {
                                    focus.requestFocus(); // Open dropdown
                                  }
                                  isDropdownOpen = !isDropdownOpen; // Toggle dropdown state
                                });
                              },
                              child: const Icon(Icons.expand_more_rounded)),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 15.w,
                          ),
                        ),
                        suggestionsDecoration: SuggestionDecoration(
                          elevation: 8.0,
                          selectionColor: Colors.blue,
                          color: whiteColor,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(5),
                            bottomRight: Radius.circular(5),
                          ),
                        ),
                        // suggestions: (auctionController.brandNameModel.value.data?.brands ?? [])
                        //     .map((e) => SearchFieldListItem<String>(
                        //   e,
                        //   child: searchChild(e),
                        // ))
                        //     .toList(),
                        suggestions: (brands)
                            .map((e) => SearchFieldListItem<String>(
                                  e,
                                  child: searchChild(e),
                                ))
                            .toList(),
                        focusNode: focus,
                        suggestionState: Suggestion.expand,
                        /*onSuggestionTap: (SearchFieldListItem<String> item) {
                          // When a brand is selected, update the text field with the selected brand
                          setState(() {
                            auctionController.isSearchingController.text = item.searchKey;
                            FocusScope.of(context).unfocus(); // Dismiss the keyboard when an item is selected
                            isDropdownOpen = false;
                          });
                        },*/

                        onSuggestionTap: (SearchFieldListItem<String> item) {
                          setState(() {
                            auctionController.isSearchingController.text = item.searchKey;
                            FocusScope.of(context).unfocus();
                            isDropdownOpen = false;
                          });
                        },

                      ),
                    
                    ],
                  ),
                )
              : const SizedBox(),
          verSpace(10.h),
          // dataValue == true
          //     ? widget.index == 2
          //     ? const SizedBox()
          //     : Divider(
          //     color: Colors.grey.shade300
          // )
          //     : Divider(
          //     color: Colors.grey.shade300),
          dataValue == true
              ? SizedBox()
              : Divider(
                  color: Colors.grey.shade300,
                ),
          verSpace(10.h),
          Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomAppButton(
                    text: StringFile.reset,
                    color: backgroundColor,
                    textColor: black131313,
                    border: Border.all(color: lightBlack),
                    buttonTapped: () {
                       Get.back();
                      setState(() {
                        // auctionController.minPriceController.clear();
                        // auctionController.maxPriceController.clear();
                        // auctionController.startDateController.clear();
                        // auctionController.endDateController.clear();
                        // auctionController.isSearchingController.clear();
                        // auctionController.formattedStartDate.value = '';
                        // auctionController.formattedEndDate.value = '';
                        // auctionController.isSelectedBrands.clear();
                        auctionController.isSearchingController.clear();
                       // Clear all filter-related controllers
                        auctionController.isSearchingController.clear();
                        auctionController.minPriceController.clear();
                        auctionController.maxPriceController.clear();
                        auctionController.startDateController.clear();
                        auctionController.endDateController.clear();
                        // auctionController.isSelectedBrands.clear();

                        // Reset stored filter values
                        auctionController.formattedStartDate.value = '';
                        auctionController.formattedEndDate.value = '';

                        // Manually trigger a reload of unfiltered data
                        auctionController.getAuctionCatalogueDataById(
                          id: catalogueAuctionListId.value,
                          categoryId: auctionController.selectedCategoryId.value,
                          searchBrand: '', // Empty string to reset the filter
                          fromTap: true,
                        );
                        auctionController.getAuctionAllCountsCall(''); // Reset coun
                      });
                    },
                    horizontal: 25.w,
                  ),
                  horSpace(10.w),
                  CustomAppButton(
                    text: StringFile.apply,
                    color: black131313,
                    textColor: backgroundColor,
                    horizontal: 25.w,
                    buttonTapped: () async{
                       FocusScope.of(context).unfocus();
                      // Wait until value is non-empty (max 100ms)
                      String value = '';
                      for (int i = 0; i < 10; i++) {
                        value = auctionController.isSearchingController.text;
                        if (value.isNotEmpty) break;
                        await Future.delayed(const Duration(milliseconds: 10));
                      }

                      if (value.isEmpty) {
                        debugPrint("Value still empty after 100ms");
                        return;
                      }

                      if (!brands.contains(value)) {
                        auctionController.isSearchingController.clear();
                      } else {
                         Get.back();
                        // auctionController.getAuctionData(
                        //   fromTap: true,
                        //   auctionController.selectedText.value,
                        //   selectedCategoryId.value,
                        //   auctionController.isSearchingController.text,
                        // );
                        auctionController.getAuctionCatalogueDataById(id: catalogueAuctionListId.value, categoryId: auctionController.selectedCategoryId.value, searchBrand: auctionController.isSearchingController.text, fromTap: true);
                        auctionController.getAuctionAllCountsCall(auctionController.isSearchingController.text);
                      
                        auctionController.isActive.value = true;
                        }
                    },
                  ),
                ],
              ),
              
        ],
      ),
    );
  }

  Widget searchChild(x) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12),
        child: Text(x, style: const TextStyle(fontSize: 18, color: Colors.black)),
      );
}
