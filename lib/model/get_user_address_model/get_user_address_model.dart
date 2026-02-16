import 'dart:convert';

GetUserAddressModel getUserAddressModelFromJson(String str) => GetUserAddressModel.fromJson(json.decode(str));

String getUserAddressModelToJson(GetUserAddressModel data) => json.encode(data.toJson());

class GetUserAddressModel {
  String? message;
  List<Datum>? data;

  GetUserAddressModel({
    this.message,
    this.data,
  });

  factory GetUserAddressModel.fromJson(Map<String, dynamic> json) => GetUserAddressModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Datum {
  int? id;
  String? userId;
  String? addressType;
  String? buildingName;
  String? addressLine2;
  String? country;
  DateTime? createdAt;
  DateTime? updatedAt;

  Datum({
    this.id,
    this.userId,
    this.addressType,
    this.buildingName,
    this.addressLine2,
    this.country,
    this.createdAt,
    this.updatedAt,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        userId: json["userId"],
        addressType: json["addressType"],
        buildingName: json["buildingName"],
        addressLine2: json["addressLine2"],
        country: json["country"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "userId": userId,
        "addressType": addressType,
        "buildingName": buildingName,
        "addressLine2": addressLine2,
        "country": country,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}
