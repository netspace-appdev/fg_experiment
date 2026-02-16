import 'dart:convert';

GetAuctionLotNumbersEternaliconsModel getAuctionLotNumbersEternaliconsModelFromJson(String str) => GetAuctionLotNumbersEternaliconsModel.fromJson(json.decode(str));

String getAuctionLotNumbersEternaliconsModelToJson(GetAuctionLotNumbersEternaliconsModel data) => json.encode(data.toJson());

class GetAuctionLotNumbersEternaliconsModel {
  String? message;
  Data? data;

  GetAuctionLotNumbersEternaliconsModel({
    this.message,
    this.data,
  });

  factory GetAuctionLotNumbersEternaliconsModel.fromJson(Map<String, dynamic> json) => GetAuctionLotNumbersEternaliconsModel(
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
