import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/constants/constants.dart';
import '../../utils/v1_helper_tools/v1_helper_tools.dart';
import '../api_call.dart';
import 'package:http/http.dart' as http;

import 'get_header.dart';
class BuyService{

  static String assetsUrl = "$baseUri"
      "/assets";
  static String categoryUrl = "$baseUri/category";
  static String userEnquiry = "$baseUri/user/enquiry/asset/";
  static String favorite = "$baseUri/favorite";
  static String getInTouch = "$baseUri/user/getInTouch";
  static String buyAssets = "$baseUri/assets";

  static Future<Map<String, dynamic>> getBuyNowListDataApi({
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
      dynamic resolvedMinPrice = (minPrice == '' || minPrice == null) ? 0 : minPrice;
      dynamic resolvedMaxPrice = (maxPrice == '' || maxPrice == null) ? 0 : maxPrice;

      final filter = {
        "category": categoryList,
        "subCategory": [],
        "sortBy": sortBy,
        "orderBy": orderBy,
        "type": "buy",
        "saleType": "fixed",
        "buyType": buyType,
        "minPrice": resolvedMinPrice,
        "maxPrice": resolvedMaxPrice,
        "from": from,
        "to": to,
        "brand": brand
      };

      final uri = "$assetsUrl?page=$page&items=$items&filter=${jsonEncode(filter)}&search=$search";
      print("📡 API URI: $uri");

      final response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      HelperTools.ApiReq(uri, filter);
      HelperTools.ApiRes(uri, response.body);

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

  static Future<Map<String, dynamic>> getCategoryListApi({
    required int page,
    required int items,
    required String type,
  }) async {
    var header = await GetHeader.mainHeader();

    final filterParam = jsonEncode({"type": type});
    final uri = Uri.parse("$categoryUrl?page=$page&items=$items&filter=$filterParam");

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

  static Future<Map<String, dynamic>> postEnquiryApi({
    required String assetId,
    required String assetName,
    required String price,
    required String userName,
    required String name,
    required String description,
    required String sku,
  }) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();

    var header=await GetHeader.mainHeader();
    final url = Uri.parse(userEnquiry+"$assetId");
    var body = {
      "assetName": assetName,
      "price":price,
      "userName": userName,
      "name": name,
      "description": description,
    };
    if (sku.isNotEmpty) {
      body["sku"] = sku;
    }

    try {
      final response = await http.post(
        url,
        headers: header,
        body: body,
      );

      HelperTools.ApiReq(userEnquiry+"$assetId", url);
      HelperTools.ApiRes(userEnquiry+"$assetId", response.body);

      print("header==>${header}");

      final data = json.decode(response.body);
      return {
        "statusCode": response.statusCode,
        "data": data,
      };
    } catch (e) {
      printMyLog("Error in postEnquiry: $e");
      return {
        "statusCode": 500,
        "data": {"error": {"message": "Something went wrong!"}},
      };
    }
  }

  static Future<Map<String, dynamic>> favoriteApi(String assetId) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      var header = await GetHeader.mainHeader(); // same way you fetch headers

      final url = Uri.parse("$baseUri/favorite");
      var body = {"assetId": assetId};

      final response = await http.post(
        url,
        headers: header,
        body: body,
      );

      HelperTools.ApiReq("$baseUri/favorite", body);
      HelperTools.ApiRes("$baseUri/favorite", response.body);

      final data = json.decode(response.body);
      return {
        "statusCode": response.statusCode,
        "data": data,
      };
    } catch (e) {
      printMyLog("Error in postFavoriteApi: $e");
      return {
        "statusCode": 500,
        "data": {"error": {"message": "Something went wrong!"}},
      };
    }
  }

 static Future<Map<String, dynamic>> getInTouchApi({
    required String name,
    required String email,
    required String description,
  }) async {
    var header = await GetHeader.mainHeader();
    final response = await http.post(
      Uri.parse(getInTouch),
      headers: header,
      body: {
        "name": name,
        "email": email,
        "description": description,
      },
    );

    final data = json.decode(response.body);

    return {
      "statusCode": response.statusCode,
      "data": data,
    };
  }


  static Future<Map<String, dynamic>> getBuyNowDetailApi({
    required String id,
  }) async {


    final String url = "$buyAssets/$id";
    print("url==>${url}");
   // var header=await GetHeader.mainHeader();
    try {
      final response = await http.get(
        Uri.parse(url),
     //   headers: header,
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

  static Future<Map<String, dynamic>> getUserMuseumAssetsIdsApi({
    List<int>? category,
    String? sortBy,
    String? orderBy,
    String? minPrice,
    String? maxPrice,
    String? from,
    String? to,
    String? brand,
    String? buyType,
  }) async {
   // var header = await GetHeader.mainHeader(); // Assuming this gives Authorization header



    var uri = "$baseUri/assets/ids?filter=${jsonEncode(
      {
        "category": category ?? [],
        "subCategory": [],
        "sortBy": sortBy,
        "orderBy": orderBy,
        "minPrice": minPrice,
        "maxPrice": maxPrice,
        "from": from,
        "to": to,
        "brand": brand,
        "buyType": '',
      },
    )}";
    print("uri in getUserMuseumAssetsIdsApi==>${uri}");
    try {
      // final response = await http.get(uri, headers: header);


      final response = await http.get( Uri.parse(uri),);

      HelperTools.ApiReq(uri.toString(), uri.toString());
      HelperTools.ApiRes(uri.toString(), response.body);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Failed to fetch museum assets ids: ${response.statusCode}");
      }
    } catch (e) {
      print("Error in BuyService.getUserMuseumAssetsIdsApi: $e");
      rethrow;
    }
  }

}