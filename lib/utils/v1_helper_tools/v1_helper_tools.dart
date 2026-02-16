import '../../api_service/api_call.dart';

class HelperTools{
  static void ApiReq(String url, dynamic data) {
    print("🛰️ [API Request] ➡️ $url\n📝 Payload: $data\n-----------------------------");
  }

  /// 📥 Logs API Response
  static void ApiRes(String url, dynamic response) {
    print("🎁 [API Response] ⬅️ $url\n📄 Response: $response\n=============================");
  }


  static String getFormattedImageUrl(String? image) {
    if (image == null || image.isEmpty) return "";

    return image.startsWith('http')
        ? image
        : "$imageUri/$image";
  }
}