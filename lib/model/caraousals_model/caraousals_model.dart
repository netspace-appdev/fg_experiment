import 'dart:convert';

CaraousalsModel caraousalsModelFromJson(String str) =>
    CaraousalsModel.fromJson(json.decode(str));

String caraousalsModelToJson(CaraousalsModel data) =>
    json.encode(data.toJson());

class CaraousalsModel {
  String? message;
  List<Datum>? data;

  CaraousalsModel({
    this.message,
    this.data,
  });

  factory CaraousalsModel.fromJson(Map<String, dynamic> json) =>
      CaraousalsModel(
        message: json["message"],
        data: json["data"] == null
            ? null
            : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Datum {
  int id;
  String type;
  String datumFor;
  String auctionRegistrationUrl;
  dynamic redirectionUrl;
  String imageUrl;
  String? imageUrl1;
  DateTime auctionStartDate;
  String? heading;
  String? text;
  DateTime auctionEndDate;
  int caraousalOrder;
  String? buttonText;
  DateTime createdAt;
  DateTime updatedAt;

  Datum({
    required this.id,
    required this.type,
    required this.datumFor,
    required this.auctionRegistrationUrl,
    required this.redirectionUrl,
    required this.imageUrl,
    this.imageUrl1,
    required this.auctionStartDate,
    this.heading,
    this.text,
    required this.auctionEndDate,
    required this.caraousalOrder,
    this.buttonText,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        type: json["type"],
        datumFor: json["for"],
        auctionRegistrationUrl: json["auctionRegistrationUrl"],
        redirectionUrl: json["redirectionUrl"],
        imageUrl: json["imageUrl"],
        imageUrl1: json["imageUrl1"],
        auctionStartDate: DateTime.parse(json["auctionStartDate"]),
        heading: json["heading"],
        text: json["text"],
        auctionEndDate: DateTime.parse(json["auctionEndDate"]),
        caraousalOrder: json["caraousalOrder"],
        buttonText: json["buttonText"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "for": datumFor,
        "auctionRegistrationUrl": auctionRegistrationUrl,
        "redirectionUrl": redirectionUrl,
        "imageUrl": imageUrl,
        "imageUrl1": imageUrl1,
        "auctionStartDate": auctionStartDate.toIso8601String(),
        "heading": heading,
        "text": text,
        "auctionEndDate": auctionEndDate.toIso8601String(),
        "caraousalOrder": caraousalOrder,
        "buttonText": buttonText,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
      };
}
