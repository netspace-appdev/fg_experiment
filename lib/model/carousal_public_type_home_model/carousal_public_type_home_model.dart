import 'dart:convert';

CarouselPublicTypeHomeModel carouselPublicTypeHomeModelFromJson(String str) => CarouselPublicTypeHomeModel.fromJson(json.decode(str));

String carouselPublicTypeHomeModelToJson(CarouselPublicTypeHomeModel data) => json.encode(data.toJson());

class CarouselPublicTypeHomeModel {
  String? message;
  List<Datum>? data;

  CarouselPublicTypeHomeModel({
    this.message,
    this.data,
  });

  factory CarouselPublicTypeHomeModel.fromJson(Map<String, dynamic> json) => CarouselPublicTypeHomeModel(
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
  String? type;
  String? auctionRegistrationUrl;
  String? imageUrl;
  dynamic auctionStartDate;
  dynamic auctionEndDate;
  DateTime? createdAt;
  DateTime? updatedAt;

  Datum({
    this.id,
    this.type,
    this.auctionRegistrationUrl,
    this.imageUrl,
    this.auctionStartDate,
    this.auctionEndDate,
    this.createdAt,
    this.updatedAt,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        type: json["type"],
        auctionRegistrationUrl: json["auctionRegistrationUrl"],
        imageUrl: json["imageUrl"],
        auctionStartDate: json["auctionStartDate"],
        auctionEndDate: json["auctionEndDate"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "auctionRegistrationUrl": auctionRegistrationUrl,
        "imageUrl": imageUrl,
        "auctionStartDate": auctionStartDate,
        "auctionEndDate": auctionEndDate,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}
