import 'dart:convert';

GetUserMuseumAssetsIdsModel getUserMuseumAssetsIdsModelFromJson(String str) => GetUserMuseumAssetsIdsModel.fromJson(json.decode(str));

String getUserMuseumAssetsIdsModelToJson(GetUserMuseumAssetsIdsModel data) => json.encode(data.toJson());

class GetUserMuseumAssetsIdsModel {
  String? message;
  Data? data;

  GetUserMuseumAssetsIdsModel({
    this.message,
    this.data,
  });

  factory GetUserMuseumAssetsIdsModel.fromJson(Map<String, dynamic> json) => GetUserMuseumAssetsIdsModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  List<String>? assetIdList;

  Data({
    this.assetIdList,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        assetIdList: json["assetIdList"] == null ? [] : List<String>.from(json["assetIdList"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "assetIdList": assetIdList == null ? [] : List<dynamic>.from(assetIdList!.map((x) => x)),
      };
}
