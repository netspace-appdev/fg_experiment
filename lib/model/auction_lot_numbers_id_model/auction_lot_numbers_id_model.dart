import 'dart:convert';

AuctionLotNumbersIdModel auctionLotNumbersIdModelFromJson(String str) => AuctionLotNumbersIdModel.fromJson(json.decode(str));

String auctionLotNumbersIdModelToJson(AuctionLotNumbersIdModel data) => json.encode(data.toJson());

class AuctionLotNumbersIdModel {
  String? message;
  Data? data;

  AuctionLotNumbersIdModel({
    this.message,
    this.data,
  });

  factory AuctionLotNumbersIdModel.fromJson(Map<String, dynamic> json) => AuctionLotNumbersIdModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  String? auctionId;
  List<String>? lotNumbers;

  Data({
    this.auctionId,
    this.lotNumbers,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        auctionId: json["auctionId"],
        lotNumbers: json["lotNumbers"] == null ? [] : List<String>.from(json["lotNumbers"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "auctionId": auctionId,
        "lotNumbers": lotNumbers == null ? [] : List<dynamic>.from(lotNumbers!.map((x) => x)),
      };
}
