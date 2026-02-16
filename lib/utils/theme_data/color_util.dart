import 'package:flutter/material.dart';

// theme color
Color primaryColor = const Color(0xFF9DC449);
Color accentColor = const Color(0xFF3F973E);
Color splashTitleColor = const Color(0xFFFBF88B);
Color whiteColor = Colors.white;
Color backgroundColor = const Color(0xffF6F6F4);
Color greyShade500 = Colors.grey.shade500;
Color black131313 = const Color(0xff131313);
Color taupeGray = const Color(0xff7B7979);
Color lightGray = const Color(0xffD9D9D9);
Color darkGray = const Color(0xff363535);
Color darkGrayShade = const Color(0xff525151);
Color mediumGray = const Color(0xff8a8a8a);
Color dimGray = const Color(0xff4E4E4E);
Color coolGray = const Color(0xff848A8B);
Color colorBlue = Colors.blue;
Color greenColor = Colors.green;
Color orangeColor = Colors.orange;
Color darkBlack = Colors.black87;
Color lightBlack = Colors.black12;
Color greyShade400 = Colors.grey.shade400;
Color colorBlack26 = Colors.black26;
Color colorBlack54 = Colors.black54;

Color customColor = const Color.fromRGBO(75, 85, 99, 1.0);
Color customColor1 = const Color.fromRGBO(31, 41, 55, 1.0);
Color color = const Color.fromRGBO(226, 232, 240, 1.0);

Color txtLight = const Color(0xFFE8F9FF);
Color txtDark = const Color(0xFF025C7D);
Color viewLight = const Color(0xFFE8F9FF);
Color viewDark = const Color(0xFF025C7D);
Color txtFieldUnFocusColor = const Color(0xFFEEEEEE);
Color txtFieldFocusColor = const Color(0xFFE8F9FF);
Color blueColor = Colors.blue.shade600;

Color txtDisableColor = const Color(0xFF888888);
Color txtActiveColor = const Color(0xFF2C2C2C);
Color redColor = Colors.red;

extension ColorExtension on String {
  toColor() {
    var hexString = this;
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}

Color getLightViewColor(BuildContext context) {
  return Theme.of(context).primaryColorLight;
}

Color getDarkViewColor(BuildContext context) {
  return Theme.of(context).primaryColorDark;
}

Color getPrimaryColor(BuildContext context) {
  return Theme.of(context).primaryColor;
}

Color getActiveWidgetColor(BuildContext context) {
  return Theme.of(context).toggleButtonsTheme.selectedColor ?? txtFieldFocusColor;
}

Color getActiveTextColor(BuildContext context) {
  return Theme.of(context).toggleButtonsTheme.selectedBorderColor ?? txtActiveColor;
}

Color getDisableWidgetColor(BuildContext context) {
  return Theme.of(context).toggleButtonsTheme.disabledColor ?? txtFieldUnFocusColor;
}

Color getDisableTextColor(BuildContext context) {
  return Theme.of(context).toggleButtonsTheme.disabledBorderColor ?? txtDisableColor;
}

class DarkColors {
  static const scaffoldBgColor = Color(0xff22252D);
  static const sheetBgColor = Color(0xff292D36);
  static const btnBgColor = Color.fromARGB(255, 33, 36, 42);
  static const leftOperatorColor = Color.fromARGB(255, 7, 255, 209);
}

/// Light Them Colors

class LightColors {
  static const scaffoldBgColor = Color(0xffFFFFFF);
  static const sheetBgColor = Color(0xffF9F9F9);
  static const btnBgColor = Color.fromARGB(255, 243, 243, 243);
  static const operatorColor = Colors.deepPurpleAccent;
  static const leftOperatorColor = Color.fromARGB(255, 1, 157, 128);
}
