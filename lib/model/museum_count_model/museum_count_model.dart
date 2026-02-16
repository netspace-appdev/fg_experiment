import 'dart:convert';

MuseumCountModel museumCountModelFromJson(String str) => MuseumCountModel.fromJson(json.decode(str));

String museumCountModelToJson(MuseumCountModel data) => json.encode(data.toJson());

class MuseumCountModel {
  String? message;
  List<Datum>? data;

  MuseumCountModel({
    this.message,
    this.data,
  });

  MuseumCountModel copyWith({
    String? message,
    List<Datum>? data,
  }) =>
      MuseumCountModel(
        message: message ?? this.message,
        data: data ?? this.data,
      );

  factory MuseumCountModel.fromJson(Map<String, dynamic> json) => MuseumCountModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Datum {
  int? categoryId;
  String? categoryName;
  dynamic assetCount;

  Datum({
    this.categoryId,
    this.categoryName,
    this.assetCount,
  });

  Datum copyWith({
    int? categoryId,
    String? categoryName,
    dynamic assetCount,
  }) =>
      Datum(
        categoryId: categoryId ?? this.categoryId,
        categoryName: categoryName ?? this.categoryName,
        assetCount: assetCount ?? this.assetCount,
      );

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        categoryId: json["categoryId"],
        categoryName: json["categoryName"],
        assetCount: json["assetCount"],
      );

  Map<String, dynamic> toJson() => {
        "categoryId": categoryId,
        "categoryName": categoryName,
        "assetCount": assetCount,
      };
}
