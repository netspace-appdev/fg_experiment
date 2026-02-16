// To parse this JSON data, do
//
//     final auctionCatalogueIdModel = auctionCatalogueIdModelFromJson(jsonString);

import 'dart:convert';

AuctionCatalogueIdModel auctionCatalogueIdModelFromJson(String str) => AuctionCatalogueIdModel.fromJson(json.decode(str));

String auctionCatalogueIdModelToJson(AuctionCatalogueIdModel data) => json.encode(data.toJson());

class AuctionCatalogueIdModel {
  String? message;
  Data? data;

  AuctionCatalogueIdModel({
    this.message,
    this.data,
  });

  factory AuctionCatalogueIdModel.fromJson(Map<String, dynamic> json) => AuctionCatalogueIdModel(
        message: json["message"],
        data: Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  PageMeta? pageMeta;
  List<ListElement>? list;

  Data({
    this.pageMeta,
    this.list,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: PageMeta.fromJson(json["pageMeta"]),
        list: List<ListElement>.from(json["list"].map((x) => ListElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "list": List<dynamic>.from(list!.map((x) => x.toJson())),
      };
}

class ListElement {
  int? id;
  String? title;
  String? totalSale;
  String? auctionId;
  String? imageUrl;
  DateTime? auctionStartDate;
  DateTime? auctionEndDate;
  String? description;
  String? location;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? clickable;

  ListElement({
    this.id,
    this.title,
    this.totalSale,
    this.auctionId,
    this.imageUrl,
    this.auctionStartDate,
    this.auctionEndDate,
    this.description,
    this.location,
    this.createdAt,
    this.updatedAt,
    this.clickable,
  });

  factory ListElement.fromJson(Map<String, dynamic> json) => ListElement(
        id: json["id"],
        title: json["title"],
        totalSale: json["totalSale"],
        auctionId: json["auctionId"],
        imageUrl: json["imageUrl"],
        auctionStartDate: json["auctionStartDate"] == null ? null : DateTime.parse(json["auctionStartDate"]),
        auctionEndDate: json["auctionEndDate"] == null ? null : DateTime.parse(json["auctionEndDate"]),
        description: json["description"],
        location: json["location"],
        // createdAt: DateTime.parse(json["createdAt"]),
        // updatedAt: DateTime.parse(json["updatedAt"]),
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        clickable: json["clickable"],
      );

  get length => null;

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "totalSale": totalSale,
        "auctionId": auctionId,
        "imageUrl": imageUrl,
        "auctionStartDate": auctionStartDate?.toIso8601String(),
        "auctionEndDate": auctionEndDate?.toIso8601String(),
        "description": description,
        "location": location,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "clickable": clickable,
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
