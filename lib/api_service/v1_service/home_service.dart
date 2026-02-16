import 'dart:convert';

import '../../utils/v1_helper_tools/v1_helper_tools.dart';
import '../api_call.dart';
import 'package:http/http.dart' as http;

import 'get_header.dart';
class HomeService{
  static String auction = baseUri + '/auction';
  static String caraousalData = baseUri + '/caraousal/public?type=home';
  static String brandPublic = baseUri + '/brand/public';
  static String subscriber = baseUri + '/subscriber';

  static Future<Map<String, dynamic>> getHomeCaraousalsDataApi() async {

    var header=await GetHeader.mainHeader();
    try {
      final response = await http.get(
        Uri.parse(caraousalData),
        headers: header,
      );
      HelperTools.ApiReq(caraousalData, caraousalData);
      HelperTools.ApiRes(caraousalData, response.body);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch lot details: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in AuctionService.getLotNumberUserDetailApi: $e");
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> brandPublicListDataApi() async {

    var header=await GetHeader.mainHeader();
    try {
      final response = await http.get(
        Uri.parse(brandPublic+"?page=1&items=10"),
        headers: header,
      );
      HelperTools.ApiReq("${brandPublic+"?page=1&items=10"}", brandPublic);
      HelperTools.ApiRes("${brandPublic+"?page=1&items=10"}", response.body);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch lot details: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in AuctionService.brandPublicListDataApi: $e");
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> subscribeApi({
    required email
}) async {

    var header=await GetHeader.mainHeader();
    try {
      final response = await http.post(
        Uri.parse(subscriber),
        headers: header,
          body: {
            "email": email,
          }
      );
      HelperTools.ApiReq("${subscriber}", brandPublic);
      HelperTools.ApiRes("${subscriber}", response.body);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch lot details: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in AuctionService.brandPublicListDataApi: $e");
      rethrow;
    }
  }
}