// import 'dart:convert';
//
// BuyNowListDataModel buyNowListDataModelFromJson(String str) =>
//     BuyNowListDataModel.fromJson(json.decode(str));
//
// String buyNowListDataModelToJson(BuyNowListDataModel data) =>
//     json.encode(data.toJson());
//
// class BuyNowListDataModel {
//   String? message;
//   Data? data;
//
//   BuyNowListDataModel({
//     this.message,
//     this.data,
//   });
//
//   factory BuyNowListDataModel.fromJson(Map<String, dynamic> json) =>
//       BuyNowListDataModel(
//         message: json["message"],
//         data: json["data"] == null ? null : Data.fromJson(json["data"]),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "message": message,
//         "data": data?.toJson(),
//       };
// }
//
// class Data {
//   PageMeta? pageMeta;
//   List<AssetList>? assetList;
//   List<SubCategory>? subCategories;
//   ExchangeRates? exchangeRates;
//
//   Data({
//     this.pageMeta,
//     this.assetList,
//     this.subCategories,
//     this.exchangeRates,
//   });
//
//   factory Data.fromJson(Map<String, dynamic> json) => Data(
//         pageMeta: json["pageMeta"] == null
//             ? null
//             : PageMeta.fromJson(json["pageMeta"]),
//         assetList: json["assetList"] == null
//             ? []
//             : List<AssetList>.from(
//                 json["assetList"]!.map((x) => AssetList.fromJson(x))),
//         subCategories: json["subCategories"] == null
//             ? []
//             : List<SubCategory>.from(
//                 json["subCategories"]!.map((x) => SubCategory.fromJson(x))),
//         exchangeRates: json["exchangeRates"] == null
//             ? null
//             : ExchangeRates.fromJson(json["exchangeRates"]),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "pageMeta": pageMeta?.toJson(),
//         "assetList": assetList == null
//             ? []
//             : List<dynamic>.from(assetList!.map((x) => x.toJson())),
//         "subCategories": subCategories == null
//             ? []
//             : List<dynamic>.from(subCategories!.map((x) => x.toJson())),
//         "exchangeRates": exchangeRates?.toJson(),
//       };
// }
//
// class AssetList {
//   String? id;
//   String? type;
//   String? buyType;
//   String? description;
//   String? shortDescription;
//   String? mainAssetUrl;
//   String? mainAssetlpfsUrl;
//   String? mainAssetType;
//   String? royaltyPercentage;
//   int? categoryId;
//   dynamic collectionId;
//   dynamic totalEditionCount;
//   dynamic soldEditionCount;
//   String? primarySalePrice;
//   bool? isShowReservePrice;
//   int? currencyId;
//   int? creatorId;
//   String? ipfsImageHash;
//   dynamic attributes;
//   String? thumbnailUrl;
//   String? name;
//   String? year;
//   String? refNo;
//   String? refName;
//   String? complication;
//   String? fourthLine;
//   DateTime? createdAt;
//   DateTime? updatedAt;
//   dynamic deletedAt;
//   String? lotNumber;
//   String? importType;
//   String? sku;
//   String? lotAssay;
//   String? biography;
//   String? conditionalReportUrl;
//   String? favoriteCount;
//   List<EnquiryDetail>? enquiryDetail;
//
//   AssetList({
//     this.id,
//     this.type,
//     this.buyType,
//     this.description,
//     this.shortDescription,
//     this.mainAssetUrl,
//     this.mainAssetlpfsUrl,
//     this.mainAssetType,
//     this.royaltyPercentage,
//     this.categoryId,
//     this.collectionId,
//     this.totalEditionCount,
//     this.soldEditionCount,
//     this.primarySalePrice,
//     this.isShowReservePrice,
//     this.currencyId,
//     this.creatorId,
//     this.ipfsImageHash,
//     this.attributes,
//     this.thumbnailUrl,
//     this.name,
//     this.year,
//     this.refNo,
//     this.refName,
//     this.complication,
//     this.fourthLine,
//     this.createdAt,
//     this.updatedAt,
//     this.deletedAt,
//     this.lotNumber,
//     this.importType,
//     this.sku,
//     this.lotAssay,
//     this.biography,
//     this.conditionalReportUrl,
//     this.favoriteCount,
//     this.enquiryDetail,
//   });
//
//   factory AssetList.fromJson(Map<String, dynamic> json) => AssetList(
//         id: json["id"],
//         type: json["type"],
//         buyType: json["buyType"],
//         description: json["description"],
//         shortDescription: json["shortDescription"],
//         mainAssetUrl: json["mainAssetUrl"],
//         mainAssetlpfsUrl: json["mainAssetlpfsUrl"],
//         mainAssetType: json["mainAssetType"],
//         royaltyPercentage: json["royaltyPercentage"],
//         categoryId: json["categoryId"],
//         collectionId: json["collectionId"],
//         totalEditionCount: json["totalEditionCount"],
//         soldEditionCount: json["soldEditionCount"],
//         primarySalePrice: json["primarySalePrice"],
//         isShowReservePrice: json["isShowReservePrice"],
//         currencyId: json["currencyId"],
//         creatorId: json["creatorId"],
//         ipfsImageHash: json["ipfsImageHash"],
//         attributes: json["attributes"],
//         thumbnailUrl: json["thumbnailURL"],
//         name: json["name"],
//         year: json["year"],
//         refNo: json["refNo"],
//         refName: json["refName"],
//         complication: json["complication"],
//         fourthLine: json["fourthLine"],
//         createdAt: json["createdAt"] == null
//             ? null
//             : DateTime.parse(json["createdAt"]),
//         updatedAt: json["updatedAt"] == null
//             ? null
//             : DateTime.parse(json["updatedAt"]),
//         deletedAt: json["deletedAt"],
//         lotNumber: json["lotNumber"],
//         importType: json["importType"],
//         sku: json["sku"],
//         lotAssay: json["lotAssay"],
//         biography: json["biography"],
//         conditionalReportUrl: json["conditionalReportUrl"],
//         favoriteCount: json["favoriteCount"],
//         enquiryDetail: json["enquiryDetail"] == null
//             ? []
//             : List<EnquiryDetail>.from(
//                 json["enquiryDetail"]!.map((x) => EnquiryDetail.fromJson(x))),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "type": type,
//         "buyType": buyType,
//         "description": description,
//         "shortDescription": shortDescription,
//         "mainAssetUrl": mainAssetUrl,
//         "mainAssetlpfsUrl": mainAssetlpfsUrl,
//         "mainAssetType": mainAssetType,
//         "royaltyPercentage": royaltyPercentage,
//         "categoryId": categoryId,
//         "collectionId": collectionId,
//         "totalEditionCount": totalEditionCount,
//         "soldEditionCount": soldEditionCount,
//         "primarySalePrice": primarySalePrice,
//         "isShowReservePrice": isShowReservePrice,
//         "currencyId": currencyId,
//         "creatorId": creatorId,
//         "ipfsImageHash": ipfsImageHash,
//         "attributes": attributes,
//         "thumbnailURL": thumbnailUrl,
//         "name": name,
//         "year": year,
//         "refNo": refNo,
//         "refName": refName,
//         "complication": complication,
//         "fourthLine": fourthLine,
//         "createdAt": createdAt?.toIso8601String(),
//         "updatedAt": updatedAt?.toIso8601String(),
//         "deletedAt": deletedAt,
//         "lotNumber": lotNumber,
//         "importType": importType,
//         "sku": sku,
//         "lotAssay": lotAssay,
//         "biography": biography,
//         "conditionalReportUrl": conditionalReportUrl,
//         "favoriteCount": favoriteCount,
//         "enquiryDetail": enquiryDetail == null
//             ? []
//             : List<dynamic>.from(enquiryDetail!.map((x) => x.toJson())),
//       };
// }
//
// class EnquiryDetail {
//   int? id;
//   int? userId;
//   int? assetId;
//   String? status;
//   String? assetName;
//   String? price;
//   String? sku;
//   String? userName;
//   String? name;
//   String? description;
//   AssetEnquirer? assetEnquirer;
//
//   EnquiryDetail({
//     this.id,
//     this.userId,
//     this.assetId,
//     this.status,
//     this.assetName,
//     this.price,
//     this.sku,
//     this.userName,
//     this.name,
//     this.description,
//     this.assetEnquirer,
//   });
//
//   factory EnquiryDetail.fromJson(Map<String, dynamic> json) => EnquiryDetail(
//         id: json["id"],
//         userId: json["userId"],
//         assetId: json["assetId"],
//         status: json["status"],
//         assetName: json["assetName"],
//         price: json["price"],
//         sku: json["sku"],
//         userName: json["userName"],
//         name: json["name"],
//         description: json["description"],
//         assetEnquirer: json["assetEnquirer"] == null
//             ? null
//             : AssetEnquirer.fromJson(json["assetEnquirer"]),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "userId": userId,
//         "assetId": assetId,
//         "status": status,
//         "assetName": assetName,
//         "price": price,
//         "sku": sku,
//         "userName": userName,
//         "name": name,
//         "description": description,
//         "assetEnquirer": assetEnquirer?.toJson(),
//       };
// }
//
// class AssetEnquirer {
//   String? id;
//   String? userName;
//   String? email;
//   String? firstName;
//   String? lastName;
//
//   AssetEnquirer({
//     this.id,
//     this.userName,
//     this.email,
//     this.firstName,
//     this.lastName,
//   });
//
//   factory AssetEnquirer.fromJson(Map<String, dynamic> json) => AssetEnquirer(
//         id: json["id"],
//         userName: json["userName"],
//         email: json["email"],
//         firstName: json["firstName"],
//         lastName: json["lastName"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "userName": userName,
//         "email": email,
//         "firstName": firstName,
//         "lastName": lastName,
//       };
// }
//
// class ExchangeRates {
//   Sgd? sgd;
//
//   ExchangeRates({
//     this.sgd,
//   });
//
//   factory ExchangeRates.fromJson(Map<String, dynamic> json) => ExchangeRates(
//         sgd: json["SGD "] == null ? null : Sgd.fromJson(json["SGD "]),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "SGD ": sgd?.toJson(),
//       };
// }
//
// class Sgd {
//   Sgd();
//
//   factory Sgd.fromJson(Map<String, dynamic> json) => Sgd();
//
//   Map<String, dynamic> toJson() => {};
// }
//
// class PageMeta {
//   int? totalItems;
//   int? page;
//   int? items;
//
//   PageMeta({
//     this.totalItems,
//     this.page,
//     this.items,
//   });
//
//   factory PageMeta.fromJson(Map<String, dynamic> json) => PageMeta(
//         totalItems: json["totalItems"],
//         page: json["page"],
//         items: json["items"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "totalItems": totalItems,
//         "page": page,
//         "items": items,
//       };
// }
//
// class SubCategory {
//   int? id;
//   String? name;
//   String? assetCount;
//
//   SubCategory({
//     this.id,
//     this.name,
//     this.assetCount,
//   });
//
//   factory SubCategory.fromJson(Map<String, dynamic> json) => SubCategory(
//         id: json["id"],
//         name: json["name"],
//         assetCount: json["assetCount"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "name": name,
//         "assetCount": assetCount,
//       };
// }
//
// class EnumValues<T> {
//   Map<String, T> map;
//   late Map<T, String> reverseMap;
//
//   EnumValues(this.map);
//
//   Map<T, String> get reverse {
//     reverseMap = map.map((k, v) => MapEntry(v, k));
//     return reverseMap;
//   }
// }
// To parse this JSON data, do
//
//     final buyNowListDataModel = buyNowListDataModelFromJson(jsonString);

import 'dart:convert';

BuyNowListDataModel buyNowListDataModelFromJson(String str) => BuyNowListDataModel.fromJson(json.decode(str));

String buyNowListDataModelToJson(BuyNowListDataModel data) => json.encode(data.toJson());

class BuyNowListDataModel {
  String? message;
  Data? data;

  BuyNowListDataModel({
    this.message,
    this.data,
  });

  factory BuyNowListDataModel.fromJson(Map<String, dynamic> json) => BuyNowListDataModel(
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
  List<AssetList>? assetList;
  List<SubCategory>? subCategories;
  ExchangeRates? exchangeRates;

  Data({
    this.pageMeta,
    this.assetList,
    this.subCategories,
    this.exchangeRates,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: json["pageMeta"] == null ? null : PageMeta.fromJson(json["pageMeta"]),
        assetList: json["assetList"] == null ? [] : List<AssetList>.from(json["assetList"]!.map((x) => AssetList.fromJson(x))),
        subCategories: json["subCategories"] == null ? [] : List<SubCategory>.from(json["subCategories"]!.map((x) => SubCategory.fromJson(x))),
        exchangeRates: json["exchangeRates"] == null ? null : ExchangeRates.fromJson(json["exchangeRates"]),
      );

  Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "assetList": assetList == null ? [] : List<dynamic>.from(assetList!.map((x) => x.toJson())),
        "subCategories": subCategories == null ? [] : List<dynamic>.from(subCategories!.map((x) => x.toJson())),
        "exchangeRates": exchangeRates?.toJson(),
      };
}

class AssetList {
  String? id;
  String? type;
  String? buyType;
  String? description;
  String? shortDescription;
  String? mainAssetUrl;
  String? mainAssetlpfsUrl;
  String? mainAssetType;
  String? royaltyPercentage;
  int? categoryId;
  dynamic collectionId;
  dynamic totalEditionCount;
  dynamic soldEditionCount;
  String? primarySalePrice;
  bool? isShowReservePrice;
  int? currencyId;
  int? creatorId;
  String? ipfsImageHash;
  dynamic attributes;
  dynamic listingOrder;
  String? thumbnailUrl;
  String? name;
  String? year;
  String? refNo;
  String? refName;
  String? complication;
  String? fourthLine;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;
  String? lotNumber;
  String? importType;
  String? sku;
  String? lotAssay;
  String? biography;
  String? conditionalReportUrl;
  String? favoriteCount;
  bool? isFavorite;
  List<EnquiryDetail>? enquiryDetail;

  AssetList({
    this.id,
    this.type,
    this.buyType,
    this.description,
    this.shortDescription,
    this.mainAssetUrl,
    this.mainAssetlpfsUrl,
    this.mainAssetType,
    this.royaltyPercentage,
    this.categoryId,
    this.collectionId,
    this.totalEditionCount,
    this.soldEditionCount,
    this.primarySalePrice,
    this.isShowReservePrice,
    this.currencyId,
    this.creatorId,
    this.ipfsImageHash,
    this.attributes,
    this.listingOrder,
    this.thumbnailUrl,
    this.name,
    this.year,
    this.refNo,
    this.refName,
    this.complication,
    this.fourthLine,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.lotNumber,
    this.importType,
    this.sku,
    this.lotAssay,
    this.biography,
    this.conditionalReportUrl,
    this.favoriteCount,
    this.isFavorite,
    this.enquiryDetail,
  });

  factory AssetList.fromJson(Map<String, dynamic> json) => AssetList(
        id: json["id"],
        type: json["type"],
        buyType: json["buyType"],
        description: json["description"],
        shortDescription: json["shortDescription"],
        mainAssetUrl: json["mainAssetUrl"],
        mainAssetlpfsUrl: json["mainAssetlpfsUrl"],
        mainAssetType: json["mainAssetType"],
        royaltyPercentage: json["royaltyPercentage"],
        categoryId: json["categoryId"],
        collectionId: json["collectionId"],
        totalEditionCount: json["totalEditionCount"],
        soldEditionCount: json["soldEditionCount"],
        primarySalePrice: json["primarySalePrice"],
        isShowReservePrice: json["isShowReservePrice"],
        currencyId: json["currencyId"],
        creatorId: json["creatorId"],
        ipfsImageHash: json["ipfsImageHash"],
        attributes: json["attributes"],
        listingOrder: json["listingOrder"],
        thumbnailUrl: json["thumbnailURL"],
        name: json["name"],
        year: json["year"],
        refNo: json["refNo"],
        refName: json["refName"],
        complication: json["complication"],
        fourthLine: json["fourthLine"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
        lotNumber: json["lotNumber"],
        importType: json["importType"],
        sku: json["sku"],
        lotAssay: json["lotAssay"],
        biography: json["biography"],
        conditionalReportUrl: json["conditionalReportUrl"],
        favoriteCount: json["favoriteCount"],
        isFavorite: json["isFavorite"],
        enquiryDetail: json["enquiryDetail"] == null ? [] : List<EnquiryDetail>.from(json["enquiryDetail"]!.map((x) => EnquiryDetail.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "buyType": buyType,
        "description": description,
        "shortDescription": shortDescription,
        "mainAssetUrl": mainAssetUrl,
        "mainAssetlpfsUrl": mainAssetlpfsUrl,
        "mainAssetType": mainAssetType,
        "royaltyPercentage": royaltyPercentage,
        "categoryId": categoryId,
        "collectionId": collectionId,
        "totalEditionCount": totalEditionCount,
        "soldEditionCount": soldEditionCount,
        "primarySalePrice": primarySalePrice,
        "isShowReservePrice": isShowReservePrice,
        "currencyId": currencyId,
        "creatorId": creatorId,
        "ipfsImageHash": ipfsImageHash,
        "attributes": attributes,
        "listingOrder": listingOrder,
        "thumbnailURL": thumbnailUrl,
        "name": name,
        "year": year,
        "refNo": refNo,
        "refName": refName,
        "complication": complication,
        "fourthLine": fourthLine,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
        "lotNumber": lotNumber,
        "importType": importType,
        "sku": sku,
        "lotAssay": lotAssay,
        "biography": biography,
        "conditionalReportUrl": conditionalReportUrl,
        "favoriteCount": favoriteCount,
        "isFavorite": isFavorite,
        "enquiryDetail": enquiryDetail == null ? [] : List<dynamic>.from(enquiryDetail!.map((x) => x.toJson())),
      };
}

// enum Biography {
//   MAIL_SCE,
//   THENI_LA_IRUNDHU
// }
//
// final biographyValues = EnumValues({
//   "Mail Sce": Biography.MAIL_SCE,
//   "Theni la irundhu": Biography.THENI_LA_IRUNDHU
// });

class EnquiryDetail {
  int? id;
  int? userId;
  int? assetId;
  String? status;
  String? assetName;
  String? price;
  String? sku;
  String? userName;
  String? name;
  String? description;
  AssetEnquirer? assetEnquirer;

  EnquiryDetail({
    this.id,
    this.userId,
    this.assetId,
    this.status,
    this.assetName,
    this.price,
    this.sku,
    this.userName,
    this.name,
    this.description,
    this.assetEnquirer,
  });

  factory EnquiryDetail.fromJson(Map<String, dynamic> json) => EnquiryDetail(
        id: json["id"],
        userId: json["userId"],
        assetId: json["assetId"],
        status: json["status"],
        assetName: json["assetName"],
        price: json["price"],
        sku: json["sku"],
        userName: json["userName"],
        name: json["name"],
        description: json["description"],
        assetEnquirer: json["assetEnquirer"] == null ? null : AssetEnquirer.fromJson(json["assetEnquirer"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "userId": userId,
        "assetId": assetId,
        "status": status,
        "assetName": assetName,
        "price": price,
        "sku": sku,
        "userName": userName,
        "name": name,
        "description": description,
        "assetEnquirer": assetEnquirer?.toJson(),
      };
}

class AssetEnquirer {
  String? id;
  String? userName;
  String? email;
  String? firstName;
  String? lastName;

  AssetEnquirer({
    this.id,
    this.userName,
    this.email,
    this.firstName,
    this.lastName,
  });

  factory AssetEnquirer.fromJson(Map<String, dynamic> json) => AssetEnquirer(
        id: json["id"],
        userName: json["userName"],
        email: json["email"],
        firstName: json["firstName"],
        lastName: json["lastName"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "userName": userName,
        "email": email,
        "firstName": firstName,
        "lastName": lastName,
      };
}

class ExchangeRates {
  Sgd? sgd;

  ExchangeRates({
    this.sgd,
  });

  factory ExchangeRates.fromJson(Map<String, dynamic> json) => ExchangeRates(
        sgd: json["SGD "] == null ? null : Sgd.fromJson(json["SGD "]),
      );

  Map<String, dynamic> toJson() => {
        "SGD ": sgd?.toJson(),
      };
}

class Sgd {
  Sgd();

  factory Sgd.fromJson(Map<String, dynamic> json) => Sgd();

  Map<String, dynamic> toJson() => {};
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

class SubCategory {
  int? id;
  String? name;
  String? assetCount;

  SubCategory({
    this.id,
    this.name,
    this.assetCount,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) => SubCategory(
        id: json["id"],
        name: json["name"],
        assetCount: json["assetCount"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "assetCount": assetCount,
      };
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
