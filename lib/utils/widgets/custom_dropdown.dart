import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';

class CustomDropdown extends StatefulWidget {
  final String label;
  final String? selectedValue;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String openDropdown; // Identifier for the current dropdown ("month" or "year")
  final ValueChanged<String?> onToggle; // Callback to manage which dropdown is open
  final bool Function(String)? isItemDisabled;

  const CustomDropdown({
    Key? key,
    required this.label,
    required this.selectedValue,
    required this.items,
    required this.onChanged,
    required this.openDropdown,
    required this.onToggle,
    this.isItemDisabled, // ✅ Optional function to check if an item is disabled
  }) : super(key: key);

  @override
  State<CustomDropdown> createState() => _CustomDropdownState();
}

class _CustomDropdownState extends State<CustomDropdown> {
  /// Check if this dropdown is currently open
  bool get _isOpen => widget.openDropdown == widget.label;

  void _toggleDropdown() {
    if (_isOpen) {
      widget.onToggle(null); // Close the dropdown
    } else {
      widget.onToggle(widget.label); // Open this dropdown
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        GestureDetector(
          onTap: _toggleDropdown,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: const BoxDecoration(
              // color: backgroundColor,
               color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.selectedValue ?? 'Select ${widget.label}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black, // Ensure it's always dark
                      fontWeight: FontWeight.bold, // Make it bold
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon( 
                  !_isOpen ?  Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),
        if (_isOpen)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 2.0),
            decoration: BoxDecoration(
              color: backgroundColor,
            ),
            constraints: const BoxConstraints(
              maxHeight: 200.0,
            ),
            // child: ListView(
            //   shrinkWrap: true,
            //   children: widget.items.map((item) {
            //      bool disabled = widget.isItemDisabled?.call(item) ?? false; // ✅ Check if the item is disabled
            //      if(disabled){
            //       print('Ram .... disabled :$item');
            //      } print('Ram .... disabled :$disabled');
            //     return GestureDetector(
            //       // onTap: () {
            //       //   widget.onChanged(item);
            //       //   widget.onToggle(null);
            //       // },
            //       onTap: disabled
            //           ? null // ✅ Disable tapping if item is disabled
            //           : () {
            //               widget.onChanged(item);
            //               widget.onToggle(null);
            //             },
            //       child: Container(
            //         padding: const EdgeInsets.symmetric(
            //             vertical: 12.0, horizontal: 16.0),
            //         child: Text(
            //           item,
            //           style: TextStyle(
            //             fontSize: 16,
            //             // color: Colors.black,
            //             color: disabled ? Colors.red : Colors.black,
            //           ),
            //         ),
            //       ),
            //     );
            //   }).toList(),

            child: ListView(
              shrinkWrap: true,
              children: widget.items.map((item) {
                bool disabled = widget.isItemDisabled?.call(item) ?? false;

                return AbsorbPointer(
                  absorbing: disabled, // ✅ Prevents interaction but still shows the item
                  child: Opacity(
                    opacity: disabled ? 0.5 : 1.0, // ✅ Makes disabled items visually distinct
                    child: GestureDetector(
                      onTap: disabled
                          ? null // ✅ No interaction
                          : () {
                              widget.onChanged(item);
                              widget.onToggle(null);
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                        color: disabled ? Colors.grey[300] : Colors.transparent,
                        child: Text(
                          item,
                          style: TextStyle(
                            fontSize: 16,
                            color: disabled ? Colors.grey : Colors.black, // ✅ Grayed out disabled items
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        Container(color: colorBlack26, width: double.infinity.w, height: 1.h),
      ],
    );
  }
}
