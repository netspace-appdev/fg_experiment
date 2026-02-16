import 'dart:convert';

CreateBidsModel createBidsModelFromJson(String str) => CreateBidsModel.fromJson(json.decode(str));

String createBidsModelToJson(CreateBidsModel data) => json.encode(data.toJson());

class CreateBidsModel {
  String? message;
  Data? data;

  CreateBidsModel({
    this.message,
    this.data,
  });

  factory CreateBidsModel.fromJson(Map<String, dynamic> json) => CreateBidsModel(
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
  String? bidType;
  String? bidAmount;
  String? upperLimit;
  bool? isActive;
  String? auctionId;
  String? userId;
  DateTime? createdAt;
  DateTime? updatedAt;
  AuctionData? auctionData;

  Data({
    this.id,
    this.bidType,
    this.bidAmount,
    this.upperLimit,
    this.isActive,
    this.auctionId,
    this.userId,
    this.createdAt,
    this.updatedAt,
    this.auctionData,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        bidType: json["bidType"],
        bidAmount: json["bidAmount"],
        upperLimit: json["upperLimit"],
        isActive: json["isActive"],
        auctionId: json["auctionId"],
        userId: json["userId"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        auctionData: json["auctionData"] == null ? null : AuctionData.fromJson(json["auctionData"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "bidType": bidType,
        "bidAmount": bidAmount,
        "upperLimit": upperLimit,
        "isActive": isActive,
        "auctionId": auctionId,
        "userId": userId,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "auctionData": auctionData?.toJson(),
      };
}

class AuctionData {
  String? id;
  String? editionId;
  DateTime? startTime;
  DateTime? endTime;
  String? status;
  dynamic highestBidder;
  String? bidAmount;
  dynamic currency;
  String? type;
  dynamic contractualDescriptionUrl;
  dynamic nonContractualDescriptionUrl;
  bool? isHighlight;
  String? minPrice;
  String? maxPrice;
  DateTime? scheduledEndTime;
  String? currentBidId;
  int? phase;
  String? auctionId;
  String? sku;
  String? lotNumber;
  String? lotAssay;
  String? biography;
  String? conditionalReportUrl;
  int? dynamicPhaseCount;
  dynamic startBidPrice;
  String? reservePrice;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;

  AuctionData({
    this.id,
    this.editionId,
    this.startTime,
    this.endTime,
    this.status,
    this.highestBidder,
    this.bidAmount,
    this.currency,
    this.type,
    this.contractualDescriptionUrl,
    this.nonContractualDescriptionUrl,
    this.isHighlight,
    this.minPrice,
    this.maxPrice,
    this.scheduledEndTime,
    this.currentBidId,
    this.phase,
    this.auctionId,
    this.sku,
    this.lotNumber,
    this.lotAssay,
    this.biography,
    this.conditionalReportUrl,
    this.dynamicPhaseCount,
    this.startBidPrice,
    this.reservePrice,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory AuctionData.fromJson(Map<String, dynamic> json) => AuctionData(
        id: json["id"],
        editionId: json["editionId"],
        startTime: json["startTime"] == null ? null : DateTime.parse(json["startTime"]),
        endTime: json["endTime"] == null ? null : DateTime.parse(json["endTime"]),
        status: json["status"],
        highestBidder: json["highestBidder"],
        bidAmount: json["bidAmount"],
        currency: json["currency"],
        type: json["type"],
        contractualDescriptionUrl: json["contractualDescriptionUrl"],
        nonContractualDescriptionUrl: json["nonContractualDescriptionUrl"],
        isHighlight: json["isHighlight"],
        minPrice: json["minPrice"],
        maxPrice: json["maxPrice"],
        scheduledEndTime: json["scheduledEndTime"] == null ? null : DateTime.parse(json["scheduledEndTime"]),
        currentBidId: json["currentBidId"],
        phase: json["phase"],
        auctionId: json["auctionID"],
        sku: json["sku"],
        lotNumber: json["lotNumber"],
        lotAssay: json["lotAssay"],
        biography: json["biography"],
        conditionalReportUrl: json["conditionalReportUrl"],
        dynamicPhaseCount: json["dynamicPhaseCount"],
        startBidPrice: json["startBidPrice"],
        reservePrice: json["reservePrice"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "editionId": editionId,
        "startTime": startTime?.toIso8601String(),
        "endTime": endTime?.toIso8601String(),
        "status": status,
        "highestBidder": highestBidder,
        "bidAmount": bidAmount,
        "currency": currency,
        "type": type,
        "contractualDescriptionUrl": contractualDescriptionUrl,
        "nonContractualDescriptionUrl": nonContractualDescriptionUrl,
        "isHighlight": isHighlight,
        "minPrice": minPrice,
        "maxPrice": maxPrice,
        "scheduledEndTime": scheduledEndTime?.toIso8601String(),
        "currentBidId": currentBidId,
        "phase": phase,
        "auctionID": auctionId,
        "sku": sku,
        "lotNumber": lotNumber,
        "lotAssay": lotAssay,
        "biography": biography,
        "conditionalReportUrl": conditionalReportUrl,
        "dynamicPhaseCount": dynamicPhaseCount,
        "startBidPrice": startBidPrice,
        "reservePrice": reservePrice,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
      };
}
