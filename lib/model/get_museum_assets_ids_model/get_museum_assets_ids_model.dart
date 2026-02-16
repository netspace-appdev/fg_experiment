import 'dart:convert';

GetMuseumAssetsIdsModel getMuseumAssetsIdsModelFromJson(String str) => GetMuseumAssetsIdsModel.fromJson(json.decode(str));

String getMuseumAssetsIdsModelToJson(GetMuseumAssetsIdsModel data) => json.encode(data.toJson());

class GetMuseumAssetsIdsModel {
  String? message;
  Data? data;

  GetMuseumAssetsIdsModel({
    this.message,
    this.data,
  });

  factory GetMuseumAssetsIdsModel.fromJson(Map<String, dynamic> json) => GetMuseumAssetsIdsModel(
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
