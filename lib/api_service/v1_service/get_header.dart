import 'package:shared_preferences/shared_preferences.dart';

class GetHeader{

  static Future<Map<String, String>> mainHeader() async {
    //String? token = StorageService.get(StorageService.TOKEN);

    SharedPreferences preferences = await SharedPreferences.getInstance();
    var token=preferences.getString("token");
    if (token == null) {
      throw Exception("No token found. Please login again.");
    }

    return {
      'Authorization': 'Bearer $token',
    };
  }

}