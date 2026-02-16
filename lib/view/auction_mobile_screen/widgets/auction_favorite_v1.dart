import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AuctionFavoriteV1 extends StatefulWidget {
  final String assetId;
  final int index;

  const AuctionFavoriteV1({super.key, required this.assetId, required this.index });

  @override
  State<AuctionFavoriteV1> createState() => _AuctionFavoriteV1State();
}

class _AuctionFavoriteV1State extends State<AuctionFavoriteV1> {
  RxBool favoriteData = false.obs;
  RxBool isApiCallInProgress = false.obs;

  @override
  void initState() {
    super.initState();
    _loadFavoriteState();
  }

  Future<void> _loadFavoriteState() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool isFavorite = preferences.getBool('favorite_${widget.assetId}') ?? false;
    favoriteData.value = isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    print('Building AuctionFavoriteV1 for assetId: ${widget.assetId}'); // Debug statement to check widget creation
    return Obx(() {
      print('Favorite status for assetId ${widget.assetId}: ${favoriteData.value}'); // Debug status
      return InkWell(
        onTap: () async {
          if (isApiCallInProgress.value) return;
          isApiCallInProgress.value = true;

          SharedPreferences preferences = await SharedPreferences.getInstance();
          String? token = preferences.getString("token");
          String userID = preferences.getString("UserID") ?? '';
          if (token == null || userID.isEmpty) {
            isApiCallInProgress.value = false;
            Get.toNamed('/login');
          } else {
            await _toggleFavoriteApi(widget.assetId);
            isApiCallInProgress.value = false;
          }
        },
        child: favoriteData.value
            ? const Icon(Icons.bookmark)
            : Icon(
                Icons.bookmark_border,
                color: Colors.black,
              ),
      );
    });
  }

  Future<void> _toggleFavoriteApi(String assetId) async {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return const Center(
              child: CircularProgressIndicator(
            color: Color(0xff4285F4),
            strokeWidth: 1.5,
          ));
        });
    SharedPreferences preferences = await SharedPreferences.getInstance();
    var response = await http.post(Uri.parse("https://your.api/endpoint/favorite"),
        headers: {
          "Accept": "application/json",
          'Authorization': 'Bearer ${preferences.getString("token")}',
        },
        body: {
          "assetId": assetId
        });

    Navigator.of(context).pop();

    if (response.statusCode == 200) {
      // Parse the response body
      final data = json.decode(response.body);
      bool newFavoriteStatus = data['data']['isFavorite'] == true;
      favoriteData.value = newFavoriteStatus;
      preferences.setBool('favorite_${widget.assetId}', newFavoriteStatus);

      Get.snackbar('Success', 'Favorite status updated');
    } else {
      Get.snackbar('Error', 'Failed to update favorite status');
    }
  }
}
