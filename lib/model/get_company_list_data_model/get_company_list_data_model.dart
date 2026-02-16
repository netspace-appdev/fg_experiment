import 'dart:convert';

GetCompanyListDataModel getCompanyListDataModelFromJson(String str) => GetCompanyListDataModel.fromJson(json.decode(str));

String getCompanyListDataModelToJson(GetCompanyListDataModel data) => json.encode(data.toJson());

class GetCompanyListDataModel {
  String? message;
  Data? data;

  GetCompanyListDataModel({
    this.message,
    this.data,
  });

  factory GetCompanyListDataModel.fromJson(Map<String, dynamic> json) => GetCompanyListDataModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  PageMeta? pageMeta;
  List<Company>? companies;

  Data({
    this.pageMeta,
    this.companies,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: json["pageMeta"] == null ? null : PageMeta.fromJson(json["pageMeta"]),
        companies: json["companies"] == null ? [] : List<Company>.from(json["companies"]!.map((x) => Company.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "companies": companies == null ? [] : List<dynamic>.from(companies!.map((x) => x.toJson())),
      };
}

class Company {
  String? id;
  String? name;
  String? email;
  String? registrationNumber;
  String? address;
  String? ubo;
  int? year;
  bool? isWhitelisted;
  dynamic maxBidAmount;
  String? kybStatus;
  String? userId;
  DateTime? createdAt;
  DateTime? updatedAt;

  Company({
    this.id,
    this.name,
    this.email,
    this.registrationNumber,
    this.address,
    this.ubo,
    this.year,
    this.isWhitelisted,
    this.maxBidAmount,
    this.kybStatus,
    this.userId,
    this.createdAt,
    this.updatedAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
        id: json["id"],
        name: json["name"],
        email: json["email"],
        registrationNumber: json["registrationNumber"],
        address: json["address"],
        ubo: json["ubo"],
        year: json["year"],
        isWhitelisted: json["isWhitelisted"],
        maxBidAmount: json["maxBidAmount"],
        kybStatus: json["kybStatus"],
        userId: json["userId"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "email": email,
        "registrationNumber": registrationNumber,
        "address": address,
        "ubo": ubo,
        "year": year,
        "isWhitelisted": isWhitelisted,
        "maxBidAmount": maxBidAmount,
        "kybStatus": kybStatus,
        "userId": userId,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}

class PageMeta {
  int? totalItems;
  int? page;
  int? items;

  PageMeta({
    this.totalItems,
    this.page,
    this.items,
  });

  factory PageMeta.fromJson(Map<String, dynamic> json) => PageMeta(
        totalItems: json["totalItems"],
        page: json["page"],
        items: json["items"],
      );

  Map<String, dynamic> toJson() => {
        "totalItems": totalItems,
        "page": page,
        "items": items,
      };
}
