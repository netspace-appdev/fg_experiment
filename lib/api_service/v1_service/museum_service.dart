import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/constants/constants.dart';
import '../../utils/v1_helper_tools/v1_helper_tools.dart';
import '../api_call.dart';
import 'package:http/http.dart' as http;

import 'get_header.dart';
class MuseumService{

  static String museumCount = "$baseUri/assets/museum-count";



  static Future<Map<String, dynamic>> museumCountApi() async {
    var header = await GetHeader.mainHeader();


    final uri = Uri.parse("$museumCount");

    try {
      final response = await http.get(uri, headers: header);

      HelperTools.ApiReq(uri.toString(), uri.toString());
      HelperTools.ApiRes(uri.toString(), response.body);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch museum category list: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in CategoryService.getCategoryListApi: $e");
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getMuseumApi({
    List<int>? category,
    required String sortBy,
    required String orderBy,
    required String buyType,
    String? minPrice,
    String? maxPrice,
    String? from,
    String? to,
    String? search,
    String? brand,
    required int page,
    required int items,
    required String token,
  }) async {
    try {
      List<int> categoryList = category ?? [];

      final filter = {
        "category": categoryList,
        "subCategory": [],
        "sortBy": "createdAt",
        "orderBy": "desc",
        "type": "museum",
        "brand": brand,
       /* "from": from,
        "to": to,*/
      };

      // final uri = "$baseUri/assets?page=$page&items=$items&filter=${jsonEncode(filter)}&search=$search";
      final uri = "$baseUri/assets?page=$page&items=$items&filter=${jsonEncode(filter)}";
      print("📡 API URI: $uri");

      final response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      HelperTools.ApiReq(uri, filter);
      HelperTools.ApiRes("getMuseumApi", response.body);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch buy now list: ${response.statusCode}');
      }
    } catch (e) {
      print("❌ Error in HomeService.getBuyNowListDataApi: $e");
      rethrow;
    }
  }

}
