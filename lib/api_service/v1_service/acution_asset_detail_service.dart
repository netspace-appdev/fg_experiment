import 'dart:convert';

import '../../utils/v1_helper_tools/v1_helper_tools.dart';
import '../api_call.dart';
import 'package:http/http.dart' as http;

import 'get_header.dart';
class AuctionAssetDetailService{
  static String auction = baseUri + '/auction';

  static Future<Map<String, dynamic>> getLotNumberUserDetailApi({
    required String currentLotNumber,
    required String auctionId,
  }) async {


    final String url = "$auction/$auctionId/$currentLotNumber";
    var header=await GetHeader.mainHeader();
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: header,
      );
      HelperTools.ApiReq("AuctionAssetDetailService", url);
      HelperTools.ApiRes("AuctionAssetDetailService", response.body);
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
}