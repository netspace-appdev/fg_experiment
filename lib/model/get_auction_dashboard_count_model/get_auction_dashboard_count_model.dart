// To parse this JSON data, do
//
//     final getAuctionDashboardCountModel = getAuctionDashboardCountModelFromJson(jsonString);

import 'dart:convert';

GetAuctionDashboardCountModel getAuctionDashboardCountModelFromJson(String str) => GetAuctionDashboardCountModel.fromJson(json.decode(str));

String getAuctionDashboardCountModelToJson(GetAuctionDashboardCountModel data) => json.encode(data.toJson());

class GetAuctionDashboardCountModel {
  String? message;
  Data? data;

  GetAuctionDashboardCountModel({
    this.message,
    this.data,
  });

  factory GetAuctionDashboardCountModel.fromJson(Map<String, dynamic> json) => GetAuctionDashboardCountModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  int? allAuctions;
  int? pastAuctions;
  int? liveAuctions;
  int? wonAuctions;

  Data({
    this.allAuctions,
    this.pastAuctions,
    this.liveAuctions,
    this.wonAuctions,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        allAuctions: json["allAuctions"],
        pastAuctions: json["pastAuctions"],
        liveAuctions: json["liveAuctions"],
        wonAuctions: json["wonAuctions"],
      );

  Map<String, dynamic> toJson() => {
        "allAuctions": allAuctions,
        "pastAuctions": pastAuctions,
        "liveAuctions": liveAuctions,
        "wonAuctions": wonAuctions,
      };
}
