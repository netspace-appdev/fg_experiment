import 'dart:convert';

CompanyModel companyModelFromJson(String str) => CompanyModel.fromJson(json.decode(str));

String companyModelToJson(CompanyModel data) => json.encode(data.toJson());

class CompanyModel {
  String? message;
  Data? data;

  CompanyModel({
    this.message,
    this.data,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) => CompanyModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  bool? isWhitelisted;
  String? id;
  String? name;
  String? email;
  String? registrationNumber;
  String? address;
  String? ubo;
  int? year;
  String? kybStatus;
  String? userId;
  DateTime? updatedAt;
  DateTime? createdAt;
  dynamic maxBidAmount;

  Data({
    this.isWhitelisted,
    this.id,
    this.name,
    this.email,
    this.registrationNumber,
    this.address,
    this.ubo,
    this.year,
    this.kybStatus,
    this.userId,
    this.updatedAt,
    this.createdAt,
    this.maxBidAmount,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        isWhitelisted: json["isWhitelisted"],
        id: json["id"],
        name: json["name"],
        email: json["email"],
        registrationNumber: json["registrationNumber"],
        address: json["address"],
        ubo: json["ubo"],
        year: json["year"],
        kybStatus: json["kybStatus"],
        userId: json["userId"],
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        maxBidAmount: json["maxBidAmount"],
      );

  Map<String, dynamic> toJson() => {
        "isWhitelisted": isWhitelisted,
        "id": id,
        "name": name,
        "email": email,
        "registrationNumber": registrationNumber,
        "address": address,
        "ubo": ubo,
        "year": year,
        "kybStatus": kybStatus,
        "userId": userId,
        "updatedAt": updatedAt?.toIso8601String(),
        "createdAt": createdAt?.toIso8601String(),
        "maxBidAmount": maxBidAmount,
      };
}
