import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'custom_widgets.dart';

class CommonTextFieldClass extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool? alignLabelWithHint;
  final bool? filled;
  final TextInputType? keyboardType;
  final bool borderColorCheck;
  final bool textColorCheck;
  final bool errorTextColorCheck;
  final String? Function(String?)? validator;
  final int? maxLength;
  final Widget? prefixIcon;
  final EdgeInsetsGeometry? contentPadding;
  final bool? readOnly;
  final void Function()? onTap;
  final void Function(String)? onChanged;

  const CommonTextFieldClass({super.key, required this.controller, required this.hintText, this.suffixIcon, this.alignLabelWithHint, this.filled, this.keyboardType, this.obscureText = true, this.borderColorCheck = false, this.textColorCheck = false, this.validator, this.maxLength, this.prefixIcon, this.contentPadding, this.onTap, this.readOnly, this.errorTextColorCheck = false, this.onChanged});

  @override
  State<CommonTextFieldClass> createState() => _CommonTextFieldClassState();
}

class _CommonTextFieldClassState extends State<CommonTextFieldClass> {
  late FocusNode _focusNode;
  ValueNotifier<bool> isFocused = ValueNotifier(false);
  ValueNotifier<String> errorText = ValueNotifier('');
  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      isFocused.value = _focusNode.hasFocus;
      if (!_focusNode.hasFocus) {
        errorText.value = '';
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: errorText,
      builder: (context, error, child) {
        return Column(
          children: [
            TextFormField(
              focusNode: _focusNode,
              obscureText: widget.obscureText,
              controller: widget.controller,
              onChanged: widget.onChanged,
              style: TextStyle(color: widget.textColorCheck ? black131313 : backgroundColor, fontSize: 14.sp, fontWeight: FontWeight.w400),
              decoration: InputDecoration(
                contentPadding: widget.contentPadding,
                counterText: "",
                border: widget.borderColorCheck
                    ? UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: black131313, // Change this to your desired color
                        ),
                      )
                    : UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: whiteColor, // Change this to your desired color
                        ),
                      ),
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  color: taupeGray,
                  fontSize: 14.sp,
                ),
                prefixIcon: widget.prefixIcon,
                enabledBorder: widget.borderColorCheck
                    ? UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: black131313, // Change this to your desired color
                        ),
                      )
                    : UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: whiteColor, // Change this to your desired color
                        ),
                      ),
                focusedBorder: widget.borderColorCheck
                    ? UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: black131313, // Change this to your desired color
                        ),
                      )
                    : UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: whiteColor, // Change this to your desired color
                        ),
                      ),
                suffixIcon: widget.suffixIcon,
                alignLabelWithHint: widget.alignLabelWithHint,
                filled: widget.filled,
                errorStyle: TextStyle(
                  color: widget.errorTextColorCheck ? redColor : backgroundColor,
                  fontSize: 13.sp,
                ),
                errorBorder: widget.borderColorCheck
                    ? UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: black131313, // Change this to your desired color
                        ),
                      )
                    : UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: whiteColor, // Change this to your desired color
                        ),
                      ),
              ),
              onTap: widget.onTap,
              keyboardType: widget.keyboardType,
              textInputAction: TextInputAction.next,
              // validator: widget.validator,
              onFieldSubmitted: (value) {
                String? validationResult = widget.validator!(value);
                errorText.value = validationResult ?? '';
                // If validation passes, move focus to the next field
                if (validationResult == null) {
                  // Move focus to the next field (you may need to manage focus nodes for multiple fields)
                  FocusScope.of(context).nextFocus();
                }
              },
              validator: (value) {
                String? validationResult = widget.validator!(value);
                errorText.value = validationResult ?? '';
                return validationResult; // Return validation result for built-in behavior
              },
              maxLength: widget.maxLength,
              readOnly: widget.readOnly ?? false,
            ),
            // if (error.isNotEmpty)
            //   Padding(
            //     padding: const EdgeInsets.only(top: 4.0),
            //     child: Text(
            //       error,
            //       style: TextStyle(color: redColor, fontSize: 12.sp),
            //     ),
            //   ),
          ],
        );
      },
    );
  }
}

class FilterTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function()? onTap;
  final bool? filled;
  final bool? readOnly;
  final void Function(String)? onChanged;
  final TextInputType? keyboardType;

  const FilterTextField({super.key, required this.controller, required this.hintText, this.suffixIcon, this.validator, this.onTap, this.filled, this.readOnly, this.onChanged, this.keyboardType});

  @override
  State<FilterTextField> createState() => _FilterTextFieldState();
}

class _FilterTextFieldState extends State<FilterTextField> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      style: TextStyle(color: black131313, fontSize: 14.sp, fontWeight: FontWeight.w400),
      onTap: widget.onTap,
      readOnly: widget.readOnly ?? false,
      keyboardType: widget.keyboardType,
      decoration: InputDecoration(
        filled: widget.filled,
        fillColor: Colors.black12.withOpacity(0.10),
        border: OutlineInputBorder(
          borderSide: BorderSide(
            color: greyShade500, // Change this to your desired color
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: greyShade500, // Change this to your desired color
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: greyShade500, // Change this to your desired color
          ),
        ),
        hintText: widget.hintText,
        suffixIcon: widget.suffixIcon,
        hintStyle: TextStyle(
          color: black131313,
          fontSize: 14.sp,
        ),
      ),
      onChanged: widget.onChanged,
    );
  }
}

class PersonalInfoTextField extends StatelessWidget {
  final String title;
  final String hintText;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool focusedBorderColor;
  final bool enabledBorder;
  final bool hintTextColor;
  final bool titleTextShow;
  final double? height;
  final FontWeight? fontWeight;
  final Widget? suffixIcon;
  final int? maxLines;
  final bool readOnly;
  final String? Function(String?)? validator;
  final void Function()? onTap;
  final void Function(String)? onChanged;
  final bool titleText;
  final Widget? prefixIcon;
  // final void Function(String?)? onSaved;
  // final void Function(String)? onFieldSubmitted;
  final bool fillColorCheck;
  final FocusNode? focusNode;

  const PersonalInfoTextField({
    super.key,
    required this.title,
    required this.hintText,
    required this.controller,
    this.keyboardType,
    this.focusedBorderColor = false,
    this.enabledBorder = false,
    this.hintTextColor = false,
    this.suffixIcon,
    this.onTap,
    this.validator,
    this.fontWeight,
    this.height,
    this.titleTextShow = false,
    this.maxLines,
    this.readOnly = false,
    this.titleText = true,
    this.prefixIcon,
    this.fillColorCheck = false,
    this.onChanged,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleText
            ? Row(
                children: [
                  getCustomText(
                    title,
                    15.sp,
                    black131313,
                    weight: FontWeight.w500,
                  ),
                  horSpace(1.w),
                  titleTextShow
                      ? getCustomText(
                          '*',
                          15.sp,
                          Colors.red,
                        )
                      : const SizedBox(),
                ],
              )
            : const SizedBox(),
        SizedBox(
          height: height ?? 10.h,
        ),
        TextFormField(
          focusNode: focusNode,
          onTap: onTap,
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          maxLines: maxLines,
          readOnly: readOnly,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              // borderSide: BorderSide.none,
              borderSide: BorderSide(
                // color: enabledBorder ? Colors.black38 : Colors.transparent,
                color: readOnly ? Colors.black : (enabledBorder ? Colors.black38 : Colors.transparent),
              ),
              borderRadius: BorderRadius.circular(5.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                  // color: focusedBorderColor ? black131313 : Colors.orange,
                  color: readOnly ? Colors.black : (focusedBorderColor ? black131313 : Colors.orange),
                  width: 1.5),
              borderRadius: BorderRadius.circular(5.5),
            ),
            enabledBorder: OutlineInputBorder(
              // borderSide: BorderSide.none,
              borderSide: BorderSide(
                // color: enabledBorder ? Colors.black38 : Colors.transparent,
                color: readOnly ? Colors.black : (enabledBorder ? Colors.black38 : Colors.transparent),
              ),
            ),
            errorBorder: OutlineInputBorder(
              // borderSide: BorderSide.none,
              borderSide: BorderSide(
                color: (enabledBorder ? Colors.black38 : Colors.transparent),
              ),
            ),
            filled: true,
            fillColor: (fillColorCheck)
                ? controller.text.isEmpty
                    ? whiteColor
                    : const Color(0xFFE8F0FE)
                : whiteColor,
            hintText: hintText,
            suffixIcon: suffixIcon,
            prefixIcon: prefixIcon,
            hintStyle: TextStyle(
              color: hintTextColor ? black131313 : mediumGray,
              fontWeight: fontWeight,
            ),
            errorStyle: TextStyle(
              fontSize: 13.sp,
              color: Colors.red,
            ),
          ),
          onChanged: onChanged,
          // onSaved: onSaved,
          // onFieldSubmitted: onFieldSubmitted,
        ),
      ],
    );
  }
}
