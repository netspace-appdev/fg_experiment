import 'dart:convert';

BrandCountModel brandCountModelFromJson(String str) => BrandCountModel.fromJson(json.decode(str));

String brandCountModelToJson(BrandCountModel data) => json.encode(data.toJson());

class BrandCountModel {
  String? message;
  Data? data;

  BrandCountModel({
    this.message,
    this.data,
  });

  factory BrandCountModel.fromJson(Map<String, dynamic> json) => BrandCountModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  List<Count>? allAssetCount;
  List<Count>? auctionCount;
  List<Count>? buyNowCount;
  List<Count>? privateSellCount;

  Data({
    this.allAssetCount,
    this.auctionCount,
    this.buyNowCount,
    this.privateSellCount,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        allAssetCount: json["allAssetCount"] == null ? [] : List<Count>.from(json["allAssetCount"]!.map((x) => Count.fromJson(x))),
        auctionCount: json["auctionCount"] == null ? [] : List<Count>.from(json["auctionCount"]!.map((x) => Count.fromJson(x))),
        buyNowCount: json["buyNowCount"] == null ? [] : List<Count>.from(json["buyNowCount"]!.map((x) => Count.fromJson(x))),
        privateSellCount: json["privateSellCount"] == null ? [] : List<Count>.from(json["privateSellCount"]!.map((x) => Count.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "allAssetCount": allAssetCount == null ? [] : List<dynamic>.from(allAssetCount!.map((x) => x.toJson())),
        "auctionCount": auctionCount == null ? [] : List<dynamic>.from(auctionCount!.map((x) => x.toJson())),
        "buyNowCount": buyNowCount == null ? [] : List<dynamic>.from(buyNowCount!.map((x) => x.toJson())),
        "privateSellCount": privateSellCount == null ? [] : List<dynamic>.from(privateSellCount!.map((x) => x.toJson())),
      };
}

class Count {
  String? type;
  int? count;

  Count({
    this.type,
    this.count,
  });

  factory Count.fromJson(Map<String, dynamic> json) => Count(
        type: json["type"],
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "count": count,
      };
}
