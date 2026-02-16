import 'dart:convert';

KycAccessTokenModel kycAccessTokenModelFromJson(String str) => KycAccessTokenModel.fromJson(json.decode(str));

String kycAccessTokenModelToJson(KycAccessTokenModel data) => json.encode(data.toJson());

class KycAccessTokenModel {
  String? message;
  Data? data;

  KycAccessTokenModel({
    this.message,
    this.data,
  });

  factory KycAccessTokenModel.fromJson(Map<String, dynamic> json) => KycAccessTokenModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  String? token;
  String? userId;

  Data({
    this.token,
    this.userId,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        token: json["token"],
        userId: json["userId"],
      );

  Map<String, dynamic> toJson() => {
        "token": token,
        "userId": userId,
      };
}
