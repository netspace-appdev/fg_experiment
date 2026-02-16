import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme_data/color_util.dart';

String assePath = "assets/";
String assetImgPath = "images/";
String assetSoundPath = "audios/";
const String pkgName = "com.myapp.kudos";

String imagePngPath = "assets/images";
String imageSvgPath = "assets/svg_image";

const String keyIsIntro = "${pkgName}isIntroAvailable";
const String keyIsLoggedIn = "${pkgName}isLoggedIn";
double refWidth = 375;
double refHeight = 812;
const String fontFamily = "Sans";
const String fontFamilyLazyDog = "LazyDog";
const String fontFamilyIntroRust = "IntroRust";
const String fontFamilyLeague = "League Spartan";
const String fontFamilyAileron = "Aileron";
const String fontFamilyDef = fontFamily;
const int animSize = 170;
String audioBtnClick = "${assetSoundPath}btn_click.mp3";

initializeScreenUtil(BuildContext context) {
  ScreenUtil.init(
    context,
    designSize: Size(refWidth, refHeight),
  );
}

getEmailValidation(value) {
  bool emailValid = RegExp("^[a-zA-Z0-9.!#\$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*\$").hasMatch(value ?? "");
  if (value?.isEmpty ?? false) {
    return "Email Address is required";
  } else if (!emailValid) {
    return "Please enter valid email";
  }
  return null;
}

getPasswordValidation(value) {
  bool password = RegExp(r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$').hasMatch(value ?? "");
  if (value?.isEmpty ?? false) {
    return "Password is required";
  } else if (!password) {
    return "Password must contain at least 8 characters long";
  }
  return null;
}

String? getPasswordValidation1(String? value) {
  if (value == null || value.isEmpty) {
    return "Password is required";
  } else if (value.length < 8) {
    return "Password must be at least 8 characters long";
  } else if (!RegExp(r'^(?=.*?[A-Z])').hasMatch(value)) {
    return "Password must have at least one uppercase letter";
  } else if (!RegExp(r'^(?=.*?[a-z])').hasMatch(value)) {
    return "Password must have at least one lowercase letter";
  } else if (!RegExp(r'^(?=.*?[!@#\$&*~])').hasMatch(value)) {
    return "Password must contain at least one special\ncharacter from this #?!@\$%^&*-";
  } else if (!RegExp(r'^(?=.*?[0-9])').hasMatch(value)) {
    return "Password must contain at least one number";
  }
  return null; // All validations passed
}

getVerScale() {
  final scale = ScreenUtil().screenHeight / refHeight;
  return scale;
}

getDefaultButtonHeight() {
  return 46.h;
}

getHorScale() {
  final scale = ScreenUtil().screenWidth / refWidth;
  return scale;
}

TextScaler getDefaultTextScaleFactor() {
  return TextScaler.linear(min(getHorScale(), getVerScale()));
}

TextScaler getDeviceTextScaleFactor() {
  return TextScaler.linear((GetPlatform.isMobile) ? getHorScale() : getVerScale());
}

getDefaultHorPadding() {
  return 26.w;
}

sendToNextRoute(String name, {arg}) {
  if (arg == null) {
    Get.toNamed(name);
  } else {
    Get.toNamed(name, arguments: arg);
  }
}

closeApp() {
  if (GetPlatform.isAndroid) {
    SystemNavigator.pop();
  } else {
    exit(0);
  }
}

void printMyLog(String str) {
  if (kDebugMode) {
    print(str);
  }
}

ThemeData getLightTheme() {
  return ThemeData(
      unselectedWidgetColor: txtFieldUnFocusColor,
      toggleButtonsTheme: ToggleButtonsThemeData(
        selectedColor: txtFieldFocusColor,
        disabledColor: txtFieldUnFocusColor,
        disabledBorderColor: txtDisableColor,
        selectedBorderColor: txtActiveColor,
      ),
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme.fromSwatch().copyWith(secondary: accentColor),
      primaryColorLight: viewLight,
      primaryColorDark: viewDark,
      textTheme: TextTheme(
        titleMedium: TextStyle(color: txtLight),
        titleSmall: TextStyle(color: txtDark),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
          if (states.contains(MaterialState.disabled)) {
            return null;
          }
          if (states.contains(MaterialState.selected)) {
            return txtFieldFocusColor;
          }
          return null;
        }),
      ),
      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
          if (states.contains(MaterialState.disabled)) {
            return null;
          }
          if (states.contains(MaterialState.selected)) {
            return txtFieldFocusColor;
          }
          return null;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
          if (states.contains(MaterialState.disabled)) {
            return null;
          }
          if (states.contains(MaterialState.selected)) {
            return txtFieldFocusColor;
          }
          return null;
        }),
        trackColor: MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
          if (states.contains(MaterialState.disabled)) {
            return null;
          }
          if (states.contains(MaterialState.selected)) {
            return txtFieldFocusColor;
          }
          return null;
        }),
      ));
}
