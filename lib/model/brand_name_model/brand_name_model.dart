import 'dart:convert';

BrandNameModel brandNameModelFromJson(String str) => BrandNameModel.fromJson(json.decode(str));

String brandNameModelToJson(BrandNameModel data) => json.encode(data.toJson());

class BrandNameModel {
  String? message;
  Data? data;

  BrandNameModel({
    this.message,
    this.data,
  });

  factory BrandNameModel.fromJson(Map<String, dynamic> json) => BrandNameModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  PageMeta? pageMeta;
  List<String>? brands;

  Data({
    this.pageMeta,
    this.brands,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: json["pageMeta"] == null ? null : PageMeta.fromJson(json["pageMeta"]),
        brands: json["brands"] == null ? [] : List<String>.from(json["brands"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "brands": brands == null ? [] : List<dynamic>.from(brands!.map((x) => x)),
      };
}

class PageMeta {
  int? totalItems;

  PageMeta({
    this.totalItems,
  });

  factory PageMeta.fromJson(Map<String, dynamic> json) => PageMeta(
        totalItems: json["totalItems"],
      );

  Map<String, dynamic> toJson() => {
        "totalItems": totalItems,
      };
}
