// To parse this JSON data, do
//
//     final getAuctionRegistrationModel = getAuctionRegistrationModelFromJson(jsonString);

import 'dart:convert';

GetAuctionRegistrationModel getAuctionRegistrationModelFromJson(String str) => GetAuctionRegistrationModel.fromJson(json.decode(str));

String getAuctionRegistrationModelToJson(GetAuctionRegistrationModel data) => json.encode(data.toJson());

class GetAuctionRegistrationModel {
  String? message;
  Data? data;

  GetAuctionRegistrationModel({
    this.message,
    this.data,
  });

  factory GetAuctionRegistrationModel.fromJson(Map<String, dynamic> json) => GetAuctionRegistrationModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  String? id;
  String? type;
  String? status;
  dynamic rejectReason;
  dynamic reviewReason;
  String? lockAmount;
  String? auctionId;
  String? userId;
  dynamic companyId;
  DateTime? createdAt;
  DateTime? updatedAt;

  Data({
    this.id,
    this.type,
    this.status,
    this.rejectReason,
    this.reviewReason,
    this.lockAmount,
    this.auctionId,
    this.userId,
    this.companyId,
    this.createdAt,
    this.updatedAt,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        type: json["type"],
        status: json["status"],
        rejectReason: json["rejectReason"],
        reviewReason: json["reviewReason"],
        lockAmount: json["lockAmount"],
        auctionId: json["auctionId"],
        userId: json["userId"],
        companyId: json["companyId"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "status": status,
        "rejectReason": rejectReason,
        "reviewReason": reviewReason,
        "lockAmount": lockAmount,
        "auctionId": auctionId,
        "userId": userId,
        "companyId": companyId,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}
