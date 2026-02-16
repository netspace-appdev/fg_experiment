import 'dart:convert';

UpDateUserAddressModel upDateUserAddressModelFromJson(String str) => UpDateUserAddressModel.fromJson(json.decode(str));

String upDateUserAddressModelToJson(UpDateUserAddressModel data) => json.encode(data.toJson());

class UpDateUserAddressModel {
  String? message;
  Data? data;

  UpDateUserAddressModel({
    this.message,
    this.data,
  });

  factory UpDateUserAddressModel.fromJson(Map<String, dynamic> json) => UpDateUserAddressModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  int? id;
  String? addressType;
  String? buildingName;
  String? addressLine2;
  String? country;

  Data({
    this.id,
    this.addressType,
    this.buildingName,
    this.addressLine2,
    this.country,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        addressType: json["addressType"],
        buildingName: json["buildingName"],
        addressLine2: json["addressLine2"],
        country: json["country"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "addressType": addressType,
        "buildingName": buildingName,
        "addressLine2": addressLine2,
        "country": country,
      };
}
