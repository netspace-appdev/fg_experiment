import 'dart:convert';

RegistrationModel registrationModelFromJson(String str) => RegistrationModel.fromJson(json.decode(str));

String registrationModelToJson(RegistrationModel data) => json.encode(data.toJson());

class RegistrationModel {
  String? message;
  Data? data;

  RegistrationModel({
    this.message,
    this.data,
  });

  factory RegistrationModel.fromJson(Map<String, dynamic> json) => RegistrationModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  String? status;
  String? id;
  String? lockAmount;
  String? type;
  String? userId;
  String? auctionId;
  dynamic companyId;
  DateTime? updatedAt;
  DateTime? createdAt;
  dynamic rejectReason;
  dynamic reviewReason;

  Data({
    this.status,
    this.id,
    this.lockAmount,
    this.type,
    this.userId,
    this.auctionId,
    this.companyId,
    this.updatedAt,
    this.createdAt,
    this.rejectReason,
    this.reviewReason,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        status: json["status"],
        id: json["id"],
        lockAmount: json["lockAmount"],
        type: json["type"],
        userId: json["userId"],
        auctionId: json["auctionId"],
        companyId: json["companyId"],
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        rejectReason: json["rejectReason"],
        reviewReason: json["reviewReason"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "id": id,
        "lockAmount": lockAmount,
        "type": type,
        "userId": userId,
        "auctionId": auctionId,
        "companyId": companyId,
        "updatedAt": updatedAt?.toIso8601String(),
        "createdAt": createdAt?.toIso8601String(),
        "rejectReason": rejectReason,
        "reviewReason": reviewReason,
      };
}
