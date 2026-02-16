import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../utils/theme_data/color_util.dart';
import '../../../controller/auction_controller/brand_search_dropdown_controller_v1.dart';

class BrandSearchDropdownV1 extends StatelessWidget {
  final List<String> brands;
  final String? initial;
  final ValueChanged<String?> onSelected;
  final String id;

  const BrandSearchDropdownV1({super.key, required this.brands, required this.initial, required this.onSelected, required this.id});

  @override
  Widget build(BuildContext context) {
    final BrandSearchDropdownControllerV1 c = BrandSearchDropdownControllerV1.ensure();
    c.register(id, brands, initial: initial);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: c.textControllerOf(id),
          focusNode: c.focusNodeOf(id),
          onChanged: (q) => c.filter(id, q),
          onTap: () => c.toggle(id),
          decoration: InputDecoration(
            hintText: 'Search brand',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: Obx(() => IconButton(
                  icon: Icon(c.isExpanded(id) ? Icons.arrow_drop_up : Icons.arrow_drop_down),
                  onPressed: () => c.toggle(id),
                )),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(color: Colors.black),
            ),
          ),
          style: TextStyle(fontSize: 16.sp),
        ),
        SizedBox(height: 8.h),
        Obx(() => c.isExpanded(id)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  constraints: BoxConstraints(maxHeight: 280.h),
                  child: Scrollbar(
                    child: Obx(() {
                      final items = c.filteredOf(id);
                      if (items.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Center(
                            child: Text('No results', style: TextStyle(fontSize: 14.sp, color: Colors.black54)),
                          ),
                        );
                      }
                      return ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => Divider(height: 1.h, color: colorBlack26),
                        itemBuilder: (context, index) {
                          final b = items[index];
                          final bool isSelected = b == c.selectedOf(id);
                          return InkWell(
                            onTap: () {
                              c.select(id, b);
                              onSelected(b);
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      b,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  if (isSelected) const Icon(Icons.check, color: Colors.black),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),
              )
            : const SizedBox.shrink()),
      ],
    );
  }
}


