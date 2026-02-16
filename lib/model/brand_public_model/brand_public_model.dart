import 'dart:convert';

BrandPublicModel brandPublicModelFromJson(String str) => BrandPublicModel.fromJson(json.decode(str));

String brandPublicModelToJson(BrandPublicModel data) => json.encode(data.toJson());

class BrandPublicModel {
  String? message;
  Data? data;

  BrandPublicModel({
    this.message,
    this.data,
  });

  factory BrandPublicModel.fromJson(Map<String, dynamic> json) => BrandPublicModel(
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
  List<Brand>? brands;

  Data({
    this.pageMeta,
    this.brands,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: json["pageMeta"] == null ? null : PageMeta.fromJson(json["pageMeta"]),
        brands: json["brands"] == null ? [] : List<Brand>.from(json["brands"]!.map((x) => Brand.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "brands": brands == null ? [] : List<dynamic>.from(brands!.map((x) => x.toJson())),
      };
}

class Brand {
  int? id;
  String? brandName;
  String? collection;
  String? imageUrl;
  DateTime? createdAt;
  DateTime? updatedAt;

  Brand({
    this.id,
    this.brandName,
    this.collection,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
        id: json["id"],
        brandName: json["brandName"],
        collection: json["collection"],
        imageUrl: json["imageUrl"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "brandName": brandName,
        "collection": collection,
        "imageUrl": imageUrl,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}

class PageMeta {
  int? totalItems;
  int? page;
  int? items;

  PageMeta({
    this.totalItems,
    this.page,
    this.items,
  });

  factory PageMeta.fromJson(Map<String, dynamic> json) => PageMeta(
        totalItems: json["totalItems"],
        page: json["page"],
        items: json["items"],
      );

  Map<String, dynamic> toJson() => {
        "totalItems": totalItems,
        "page": page,
        "items": items,
      };
}
