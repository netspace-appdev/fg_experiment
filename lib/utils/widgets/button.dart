import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomAppButton extends StatelessWidget {
  final Color color;
  final Color textColor;
  final String text;
  final VoidCallback buttonTapped;
  final BoxBorder? border;
  final Widget? leftChild;
  final Widget? rightChild;
  final double? height;
  final double? width;
  final double? horizontal;
  final bool? checkVertical;
  final String? fontFamily;

  const CustomAppButton({
    super.key,
    required this.color,
    required this.textColor,
    required this.text,
    required this.buttonTapped,
    this.border,
    this.leftChild,
    this.rightChild,
    this.height,
    this.width,
    this.horizontal,
    this.checkVertical = false,
    this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: buttonTapped,
      child: Container(
        height: height,
        width: width,
        padding: EdgeInsets.symmetric(vertical: checkVertical == true ? 00.h : 14.h, horizontal: horizontal ?? 0),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2.r), border: border),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              leftChild ?? const SizedBox(),
              Text(
                text,
                style: TextStyle(color: textColor, fontSize: 15.sp, fontWeight: FontWeight.w600, fontFamily: 'NeueHaasDisplayRoman', letterSpacing: 1.1),
              ),
              Center(
                child: rightChild,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
