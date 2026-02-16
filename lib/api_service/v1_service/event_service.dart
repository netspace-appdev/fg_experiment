import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/constants/constants.dart';
import '../../utils/v1_helper_tools/v1_helper_tools.dart';
import '../api_call.dart';
import 'package:http/http.dart' as http;

import 'get_header.dart';
class EventService{

  static String event = "$baseUri/event";
  static String subscriber = "$baseUri/subscriber";

 /* static Future<Map<String, dynamic>> subscribeApi({required String email}) async {
    var header = await GetHeader.mainHeader();

    final filterParam = jsonEncode({"type": email});
    final uri = Uri.parse(subscriber);
    try {
      final response = await http.post(
        uri,
        headers: header,
        body: {"email": email},
      );

      HelperTools.ApiReq(uri.toString(), email);
      HelperTools.ApiRes(uri.toString(), response.body);

      print("response.statusCode==>${response.statusCode}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch category list: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in CategoryService.getCategoryListApi: $e");
      rethrow;
    }
  }*/

  static Future<Map<String, dynamic>> subscribeApi({
    required String email
  }) async {


    var header=await GetHeader.mainHeader();
    final url = Uri.parse(subscriber);

    try {
      final response = await http.post(
        url,
        headers: header,
        body: {"email": email},
      );

      HelperTools.ApiReq(url.toString(), email);
      HelperTools.ApiRes(url.toString(), response.body);

      print("header==>${header}");

      final data = json.decode(response.body);
      return {
        "statusCode": response.statusCode,
        "data": data,
      };
    } catch (e) {
      printMyLog("Error in subscribeApi: $e");
      return {
        "statusCode": 500,
        "data": {"error": {"message": "Something went wrong!"}},
      };
    }
  }

  static Future<Map<String, dynamic>> getEventsListCall({required String type}) async {
    var header = await GetHeader.mainHeader();

    final filterParam = jsonEncode({"type": type});
    final uri = Uri.parse("$event?page=1&items=100&type=$type");
    try {
      final response = await http.get(uri, headers: header);

      HelperTools.ApiReq(uri.toString(), uri.toString());
      HelperTools.ApiRes(uri.toString(), response.body);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch category list: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in CategoryService.getCategoryListApi: $e");
      rethrow;
    }
  }
}