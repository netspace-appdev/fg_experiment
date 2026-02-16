import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../api_service/api_call.dart';
import '../constants/constants.dart';
import 'dart:ui' as ui;
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;

Widget getAssetImage(
  String imgName,
  double? width,
  double? height, {
  BoxFit fit = BoxFit.fill,
  Color? color,
}) {
  return Image.asset(
    assePath + imgName,
    width: width,
    height: height,
    fit: fit,
    color: color,
  );
}

Widget getCustomText(
  String text,
  double fontSize,
  Color color, {
  String font = fontFamilyDef,
  FontWeight weight = FontWeight.w400,
  FontStyle styles = FontStyle.normal,
  TextScaler? scaleFactor,
  TextAlign? textAlign,
  TextDecoration? textDecoration,
  Color? decorationColor,
  double? decorationThickness,
  double? height,
  double? letterSpacing,
  TextOverflow? overflow,
  int? maxLines,
}) {
  scaleFactor ??= getDefaultTextScaleFactor();

  // debugPrint("scaletext=wi=${ScreenUtil().screenWidth / refWidth}");
  // debugPrint("scaletext=he=${ScreenUtil().screenHeight / refHeight}");
  // debugPrint("scaletext==${ScreenUtil().scaleText}");
  // debugPrint("scaletewwxt==${ScreenUtil().textScaleFactor}");
  return Text(text,
      textScaler: scaleFactor,
      textAlign: textAlign,
      // overflow: TextOverflow.ellipsis,
      maxLines: maxLines,
      overflow: overflow,
      style: getTextStyle(fontSize, color, font: font, styles: styles, weight: weight, textDecoration: textDecoration, decorationColor: decorationColor, decorationThickness: decorationThickness, height: height, letterSpacing: letterSpacing));
}

getTextStyle(double fontSize, Color color, {String font = fontFamily, FontWeight weight = FontWeight.w400, FontStyle styles = FontStyle.normal, TextDecoration? textDecoration, Color? decorationColor, double? decorationThickness, double? height, double? letterSpacing}) {
  return TextStyle(height: height, fontFamily: font, fontSize: fontSize, color: color, fontWeight: weight, fontStyle: styles, decoration: textDecoration ?? TextDecoration.none, decorationColor: decorationColor, decorationThickness: decorationThickness, letterSpacing: letterSpacing);
}

Widget getIvyPrestoCustomText(String text, double fontSize, Color color, {String font = 'IvyPrestoHeadline', FontWeight weight = FontWeight.w400, FontStyle styles = FontStyle.normal, TextScaler? scaleFactor, TextAlign? textAlign, double? height, double? letterSpacing}) {
  scaleFactor ??= getDefaultTextScaleFactor();

  debugPrint("scaletext=wi=${ScreenUtil().screenWidth / refWidth}");
  debugPrint("scaletext=he=${ScreenUtil().screenHeight / refHeight}");
  debugPrint("scaletext==${ScreenUtil().scaleText}");
  debugPrint("scaletewwxt==${ScreenUtil().textScaleFactor}");
  return Text(
    text,
    textScaler: scaleFactor,
    textAlign: textAlign,
    // overflow: TextOverflow.ellipsis,
    style: getIvyPrestoTextStyle(fontSize, color, font: font, styles: styles, weight: weight, height: height, letterSpacing: letterSpacing),
  );
}

getIvyPrestoTextStyle(double fontSize, Color color, {String font = fontFamily, FontWeight weight = FontWeight.w400, FontStyle styles = FontStyle.normal, double? height, double? letterSpacing}) {
  return TextStyle(height: height, fontFamily: font, fontSize: fontSize, color: color, fontWeight: weight, fontStyle: styles, letterSpacing: letterSpacing);
}

getTransparentSafeArea() {
  return AppBar(toolbarHeight: 0, backgroundColor: Colors.transparent, elevation: 0, systemOverlayStyle: getTransparentLightStatusBar());
}

SystemUiOverlayStyle getTransparentLightStatusBar() {
  return const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  );
}

Widget getDefHorPaddingWidget(Widget child) {
  return Container(padding: EdgeInsets.symmetric(horizontal: getDefaultHorPadding()), width: double.infinity, height: double.infinity, child: child);
}

Widget verSpace(
  double space,
) {
  return SizedBox(
    height: space,
  );
}

Widget horSpace(
  double space,
) {
  return SizedBox(
    width: space,
  );
}

Widget commonContainer() {
  return Container(
    height: 1.h,
    width: double.infinity,
    color: taupeGray,
  );
}

String commonDate(String dateString) {
  String formatDate(String dateString) {
    DateTime dateTime = DateTime.parse(dateString).toLocal();
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  return formatDate(dateString);
}

String commonTime(String dateString) {
  String formatDate(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    return DateFormat('HH:mm a').format(dateTime);
  }

  return formatDate(dateString);
}

// String formatDate(String dateString) {
//   DateTime dateTime = DateTime.parse(dateString)
//       .toLocal(); // Convert to local time if needed
//   return DateFormat('HH:mm a').format(dateTime);
// }
void initializeTimeZone() {
  tz.initializeTimeZones(); // Initialize time zones
}

String formatDate(String dateString) {
  // Ensure you call this method at the start of your app
  initializeTimeZone();

  DateTime dateTime = DateTime.parse(dateString).toLocal(); // Convert to local time if needed

  // Convert to Singapore time zone
  tz.Location singapore = tz.getLocation('Asia/Singapore');
  tz.TZDateTime singaporeTime = tz.TZDateTime.from(dateTime, singapore);

  // Format the time as required
  return DateFormat('HH:mm a').format(singaporeTime);
    // return DateFormat('HH:mm a').format(dateTime);

}


// String formatDate(String dateString) {
//   // Ensure timezone data is initialized once before use
//   tzdata.initializeTimeZones();

//   print("dateString : $dateString");

//   DateTime dateTime = DateTime.parse(dateString).toUtc(); // Incoming UTC time
//   print("Parsed UTC DateTime: $dateTime");

//   // Convert to local time zone using tz
//   tz.TZDateTime localTime = tz.TZDateTime.from(dateTime, tz.local);
//   print("Converted Local TZDateTime: $localTime");

//   // Format in proper 24-hour format
//   return DateFormat('HH:mm').format(localTime); //  Correct: 20:39
// }

// Common method for showing toast notifications
void showCustomToast({
  required String title,
  required String description,
  ToastificationType type = ToastificationType.success,
  Color borderColor = Colors.orange,
  Color backgroundColor = Colors.white,
  Color progressColor = Colors.orange,
  IconData icon = Icons.check_circle_rounded,
  Alignment alignment = Alignment.topLeft,
  Duration autoCloseDuration = const Duration(seconds: 4),
}) {
  toastification.show(
    type: type,
    style: ToastificationStyle.flatColored,
    title: Text(title),
    description: Text(description),
    autoCloseDuration: autoCloseDuration,
    alignment: alignment,
    borderSide: BorderSide(color: borderColor, width: 2),
    foregroundColor: Colors.grey, // Replace with your color variable if needed
    backgroundColor: backgroundColor,
    progressBarTheme: ProgressIndicatorThemeData(
      color: progressColor,
      linearMinHeight: 4.h, // Ensure 'flutter_screenutil' is imported and initialized
    ),
    icon: Icon(icon, color: borderColor),
  );
}

double getTextListWidth(List<String> texts, TextStyle style) {
  double totalWidth = 0.0;
  for (String text in texts) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: ui.TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity);

    totalWidth += textPainter.size.width;
  }
  return totalWidth;
}

String getImagePath(String? image) {
  return image == null
      ? ""
      : image.startsWith('http') == true
          ? image
          : "$imageUri/$image";
}

double getTextWidth(String text, TextStyle style) {
  final TextPainter textPainter = TextPainter(
    text: TextSpan(text: text, style: style),
    maxLines: 1,
    textDirection: ui.TextDirection.ltr,
  )..layout(minWidth: 0, maxWidth: double.infinity);

  return textPainter.size.width;
}

Future<void> launchCustomUrl(String url) async {
  if (await canLaunch(url)) {
    await launch(
      url,
      forceWebView: true,
      enableJavaScript: true,
    );
  } else {
    throw 'Could not launch $url';
  }
}

String formatBidAmount(String bidAmount) {
  double amount = double.tryParse(bidAmount) ?? 0.0;

  NumberFormat formatter = NumberFormat('#,###');

  return '\$${formatter.format(amount)}';
}
