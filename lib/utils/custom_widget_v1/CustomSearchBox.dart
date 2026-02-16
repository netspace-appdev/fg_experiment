import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomSearchBox extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final Duration debounceDuration;
  final ValueChanged<String> onSearch;
  final VoidCallback? onSubmit;

  const CustomSearchBox({
    Key? key,
    required this.controller,
    required this.hintText,
    required this.onSearch,
    this.onSubmit,
    this.debounceDuration = const Duration(milliseconds: 500),
  }) : super(key: key);

  @override
  State<CustomSearchBox> createState() => _CustomSearchBoxState();
}

class _CustomSearchBoxState extends State<CustomSearchBox> {
  Timer? _debounce;

  void _onChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(widget.debounceDuration, () {
      widget.onSearch(value);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      autofocus: false,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.only(
          top: 11.h,
          bottom: 0.h,
          left: 5,
        ),
        constraints: BoxConstraints(maxWidth: 150.w),
        hintText: widget.hintText,
        hintStyle: TextStyle(
          fontSize: 16.sp,
          color: const Color(0xFF8B8B8B), // taupeGray
          fontWeight: FontWeight.w400,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3.0),
          borderSide: const BorderSide(color: Color(0xFF131313)), // black131313
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3.0),
          borderSide: const BorderSide(color: Color(0xFFBDBDBD)), // greyShade400
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3.0),
        ),
      ),
      onChanged: _onChanged,
      onSubmitted: (_) => widget.onSubmit?.call(),
    );
  }
}
