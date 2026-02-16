import 'dart:convert';

SellModel sellModelFromJson(String str) => SellModel.fromJson(json.decode(str));

String sellModelToJson(SellModel data) => json.encode(data.toJson());

class SellModel {
  String? message;
  List<Datum>? data;

  SellModel({
    this.message,
    this.data,
  });

  factory SellModel.fromJson(Map<String, dynamic> json) => SellModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Datum {
  String? status;
  int? id;
  String? name;
  List<String>? supportAssetUrl;
  String? price;
  String? refNo;
  String? model;
  String? watchCondition;
  String? comments;
  bool? isOriginalPapers;
  bool? isOriginalBox;
  bool? extact;
  bool? others;
  String? description;
  String? mainAssetUrl;
  String? fullName;
  String? email;
  String? address;
  String? phone;
  String? companyName;
  int? creatorId;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic width;
  dynamic length;
  dynamic weight;
  dynamic otherPackage;
  dynamic deletedAt;

  Datum({
    this.status,
    this.id,
    this.name,
    this.supportAssetUrl,
    this.price,
    this.refNo,
    this.model,
    this.watchCondition,
    this.comments,
    this.isOriginalPapers,
    this.isOriginalBox,
    this.extact,
    this.others,
    this.description,
    this.mainAssetUrl,
    this.fullName,
    this.email,
    this.address,
    this.phone,
    this.companyName,
    this.creatorId,
    this.createdAt,
    this.updatedAt,
    this.width,
    this.length,
    this.weight,
    this.otherPackage,
    this.deletedAt,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        status: json["status"],
        id: json["id"],
        name: json["name"],
        supportAssetUrl: json["supportAssetUrl"] == null ? [] : List<String>.from(json["supportAssetUrl"]!.map((x) => x)),
        price: json["price"],
        refNo: json["refNo"],
        model: json["model"],
        watchCondition: json["watchCondition"],
        comments: json["comments"],
        isOriginalPapers: json["isOriginalPapers"],
        isOriginalBox: json["isOriginalBox"],
        extact: json["extact"],
        others: json["others"],
        description: json["description"],
        mainAssetUrl: json["mainAssetUrl"],
        fullName: json["fullName"],
        email: json["email"],
        address: json["address"],
        phone: json["phone"],
        companyName: json["companyName"],
        creatorId: json["creatorId"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        width: json["width"],
        length: json["length"],
        weight: json["weight"],
        otherPackage: json["otherPackage"],
        deletedAt: json["deletedAt"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "id": id,
        "name": name,
        "supportAssetUrl": supportAssetUrl == null ? [] : List<dynamic>.from(supportAssetUrl!.map((x) => x)),
        "price": price,
        "refNo": refNo,
        "model": model,
        "watchCondition": watchCondition,
        "comments": comments,
        "isOriginalPapers": isOriginalPapers,
        "isOriginalBox": isOriginalBox,
        "extact": extact,
        "others": others,
        "description": description,
        "mainAssetUrl": mainAssetUrl,
        "fullName": fullName,
        "email": email,
        "address": address,
        "phone": phone,
        "companyName": companyName,
        "creatorId": creatorId,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "width": width,
        "length": length,
        "weight": weight,
        "otherPackage": otherPackage,
        "deletedAt": deletedAt,
      };
}
