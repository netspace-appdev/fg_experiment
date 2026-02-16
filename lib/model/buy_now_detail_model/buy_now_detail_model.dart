// import 'dart:convert';
//
// BuyNowDetailModel buyNowDetailModelFromJson(String str) =>
//     BuyNowDetailModel.fromJson(json.decode(str));
//
// String buyNowDetailModelToJson(BuyNowDetailModel data) =>
//     json.encode(data.toJson());
//
// class BuyNowDetailModel {
//   String? message;
//   Data? data;
//
//   BuyNowDetailModel({
//     this.message,
//     this.data,
//   });
//
//   factory BuyNowDetailModel.fromJson(Map<String, dynamic> json) =>
//       BuyNowDetailModel(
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
//   String? id;
//   dynamic complication;
//   String? name;
//   String? description;
//   dynamic shortDescription;
//   String? mainAssetUrl;
//   String? mainAssetlpfsUrl;
//   String? mainAssetType;
//   int? categoryId;
//   String? primarySalePrice;
//   bool? isShowReservePrice;
//   int? currencyId;
//   String? royaltyPercentage;
//   dynamic ipfsImageHash;
//   dynamic attributes;
//   String? type;
//   String? year;
//   String? refNo;
//   String? refName;
//   dynamic fourthLine;
//   String? saleType;
//   dynamic assetHeight;
//   dynamic assetWidth;
//   dynamic assetWeight;
//   String? thumbnailUrl;
//   String? buyType;
//   String? lotNumber;
//   dynamic sku;
//   dynamic lotAssay;
//   dynamic biography;
//   dynamic conditionalReportUrl;
//   String? favoriteCount;
//   bool? isDraft;
//   List<dynamic>? assetSubCategories;
//   CategoryData? categoryData;
//   CurrencyData? currencyData;
//   List<AssetMediaFileDatum>? assetMediaFileData;
//   List<dynamic>? editions;
//   SeoData? seoData;
//   List<EnquiryDetail>? enquiryDetail;
//   List<dynamic>? caseMaterials;
//   List<CaseSize>? caseSizes;
//
//   Data({
//     this.id,
//     this.complication,
//     this.name,
//     this.description,
//     this.shortDescription,
//     this.mainAssetUrl,
//     this.mainAssetlpfsUrl,
//     this.mainAssetType,
//     this.categoryId,
//     this.primarySalePrice,
//     this.isShowReservePrice,
//     this.currencyId,
//     this.royaltyPercentage,
//     this.ipfsImageHash,
//     this.attributes,
//     this.type,
//     this.year,
//     this.refNo,
//     this.refName,
//     this.fourthLine,
//     this.saleType,
//     this.assetHeight,
//     this.assetWidth,
//     this.assetWeight,
//     this.thumbnailUrl,
//     this.buyType,
//     this.lotNumber,
//     this.sku,
//     this.lotAssay,
//     this.biography,
//     this.conditionalReportUrl,
//     this.favoriteCount,
//     this.isDraft,
//     this.assetSubCategories,
//     this.categoryData,
//     this.currencyData,
//     this.assetMediaFileData,
//     this.editions,
//     this.seoData,
//     this.enquiryDetail,
//     this.caseMaterials,
//     this.caseSizes,
//   });
//
//   factory Data.fromJson(Map<String, dynamic> json) => Data(
//         id: json["id"],
//         complication: json["complication"],
//         name: json["name"],
//         description: json["description"],
//         shortDescription: json["shortDescription"],
//         mainAssetUrl: json["mainAssetUrl"],
//         mainAssetlpfsUrl: json["mainAssetlpfsUrl"],
//         mainAssetType: json["mainAssetType"],
//         categoryId: json["categoryId"],
//         primarySalePrice: json["primarySalePrice"],
//         isShowReservePrice: json["isShowReservePrice"],
//         currencyId: json["currencyId"],
//         royaltyPercentage: json["royaltyPercentage"],
//         ipfsImageHash: json["ipfsImageHash"],
//         attributes: json["attributes"],
//         type: json["type"],
//         year: json["year"],
//         refNo: json["refNo"],
//         refName: json["refName"],
//         fourthLine: json["fourthLine"],
//         saleType: json["saleType"],
//         assetHeight: json["assetHeight"],
//         assetWidth: json["assetWidth"],
//         assetWeight: json["assetWeight"],
//         thumbnailUrl: json["thumbnailURL"],
//         buyType: json["buyType"],
//         lotNumber: json["lotNumber"],
//         sku: json["sku"],
//         lotAssay: json["lotAssay"],
//         biography: json["biography"],
//         conditionalReportUrl: json["conditionalReportUrl"],
//         favoriteCount: json["favoriteCount"],
//         isDraft: json["isDraft"],
//         assetSubCategories: json["AssetSubCategories"] == null
//             ? []
//             : List<dynamic>.from(json["AssetSubCategories"]!.map((x) => x)),
//         categoryData: json["categoryData"] == null
//             ? null
//             : CategoryData.fromJson(json["categoryData"]),
//         currencyData: json["currencyData"] == null
//             ? null
//             : CurrencyData.fromJson(json["currencyData"]),
//         assetMediaFileData: json["assetMediaFileData"] == null
//             ? []
//             : List<AssetMediaFileDatum>.from(json["assetMediaFileData"]!
//                 .map((x) => AssetMediaFileDatum.fromJson(x))),
//         editions: json["editions"] == null
//             ? []
//             : List<dynamic>.from(json["editions"]!.map((x) => x)),
//         seoData:
//             json["seoData"] == null ? null : SeoData.fromJson(json["seoData"]),
//         enquiryDetail: json["enquiryDetail"] == null
//             ? []
//             : List<EnquiryDetail>.from(
//                 json["enquiryDetail"]!.map((x) => EnquiryDetail.fromJson(x))),
//         caseMaterials: json["caseMaterials"] == null
//             ? []
//             : List<dynamic>.from(json["caseMaterials"]!.map((x) => x)),
//         caseSizes: json["caseSizes"] == null
//             ? []
//             : List<CaseSize>.from(
//                 json["caseSizes"]!.map((x) => CaseSize.fromJson(x))),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "complication": complication,
//         "name": name,
//         "description": description,
//         "shortDescription": shortDescription,
//         "mainAssetUrl": mainAssetUrl,
//         "mainAssetlpfsUrl": mainAssetlpfsUrl,
//         "mainAssetType": mainAssetType,
//         "categoryId": categoryId,
//         "primarySalePrice": primarySalePrice,
//         "isShowReservePrice": isShowReservePrice,
//         "currencyId": currencyId,
//         "royaltyPercentage": royaltyPercentage,
//         "ipfsImageHash": ipfsImageHash,
//         "attributes": attributes,
//         "type": type,
//         "year": year,
//         "refNo": refNo,
//         "refName": refName,
//         "fourthLine": fourthLine,
//         "saleType": saleType,
//         "assetHeight": assetHeight,
//         "assetWidth": assetWidth,
//         "assetWeight": assetWeight,
//         "thumbnailURL": thumbnailUrl,
//         "buyType": buyType,
//         "lotNumber": lotNumber,
//         "sku": sku,
//         "lotAssay": lotAssay,
//         "biography": biography,
//         "conditionalReportUrl": conditionalReportUrl,
//         "favoriteCount": favoriteCount,
//         "isDraft": isDraft,
//         "AssetSubCategories": assetSubCategories == null
//             ? []
//             : List<dynamic>.from(assetSubCategories!.map((x) => x)),
//         "categoryData": categoryData?.toJson(),
//         "currencyData": currencyData?.toJson(),
//         "assetMediaFileData": assetMediaFileData == null
//             ? []
//             : List<dynamic>.from(assetMediaFileData!.map((x) => x.toJson())),
//         "editions":
//             editions == null ? [] : List<dynamic>.from(editions!.map((x) => x)),
//         "seoData": seoData?.toJson(),
//         "enquiryDetail": enquiryDetail == null
//             ? []
//             : List<dynamic>.from(enquiryDetail!.map((x) => x.toJson())),
//         "caseMaterials": caseMaterials == null
//             ? []
//             : List<dynamic>.from(caseMaterials!.map((x) => x)),
//         "caseSizes": caseSizes == null
//             ? []
//             : List<dynamic>.from(caseSizes!.map((x) => x.toJson())),
//       };
// }
//
// class AssetMediaFileDatum {
//   String? id;
//   String? assetId;
//   String? filePath;
//   String? fileType;
//   bool? isMainAssetFile;
//   DateTime? createdAt;
//   DateTime? updatedAt;
//   dynamic deletedAt;
//
//   AssetMediaFileDatum({
//     this.id,
//     this.assetId,
//     this.filePath,
//     this.fileType,
//     this.isMainAssetFile,
//     this.createdAt,
//     this.updatedAt,
//     this.deletedAt,
//   });
//
//   factory AssetMediaFileDatum.fromJson(Map<String, dynamic> json) =>
//       AssetMediaFileDatum(
//         id: json["id"],
//         assetId: json["assetId"],
//         filePath: json["filePath"],
//         fileType: json["fileType"],
//         isMainAssetFile: json["isMainAssetFile"],
//         createdAt: json["createdAt"] == null
//             ? null
//             : DateTime.parse(json["createdAt"]),
//         updatedAt: json["updatedAt"] == null
//             ? null
//             : DateTime.parse(json["updatedAt"]),
//         deletedAt: json["deletedAt"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "assetId": assetId,
//         "filePath": filePath,
//         "fileType": fileType,
//         "isMainAssetFile": isMainAssetFile,
//         "createdAt": createdAt?.toIso8601String(),
//         "updatedAt": updatedAt?.toIso8601String(),
//         "deletedAt": deletedAt,
//       };
// }
//
// class CaseSize {
//   int? id;
//   dynamic caseSizeValue;
//
//   CaseSize({
//     this.id,
//     this.caseSizeValue,
//   });
//
//   factory CaseSize.fromJson(Map<String, dynamic> json) => CaseSize(
//         id: json["id"],
//         caseSizeValue: json["caseSizeValue"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "caseSizeValue": caseSizeValue,
//       };
// }
//
// class CategoryData {
//   int? id;
//   String? name;
//   dynamic description;
//   String? slug;
//   dynamic imageUrl;
//   dynamic bannerImageUrl;
//   String? type;
//
//   CategoryData({
//     this.id,
//     this.name,
//     this.description,
//     this.slug,
//     this.imageUrl,
//     this.bannerImageUrl,
//     this.type,
//   });
//
//   factory CategoryData.fromJson(Map<String, dynamic> json) => CategoryData(
//         id: json["id"],
//         name: json["name"],
//         description: json["description"],
//         slug: json["slug"],
//         imageUrl: json["imageUrl"],
//         bannerImageUrl: json["bannerImageUrl"],
//         type: json["type"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "name": name,
//         "description": description,
//         "slug": slug,
//         "imageUrl": imageUrl,
//         "bannerImageUrl": bannerImageUrl,
//         "type": type,
//       };
// }
//
// class CurrencyData {
//   int? id;
//   String? name;
//   String? currencyCode;
//   String? currencyType;
//
//   CurrencyData({
//     this.id,
//     this.name,
//     this.currencyCode,
//     this.currencyType,
//   });
//
//   factory CurrencyData.fromJson(Map<String, dynamic> json) => CurrencyData(
//         id: json["id"],
//         name: json["name"],
//         currencyCode: json["currencyCode"],
//         currencyType: json["currencyType"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "name": name,
//         "currencyCode": currencyCode,
//         "currencyType": currencyType,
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
//   dynamic sku;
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
// class SeoData {
//   int? id;
//   String? title;
//   dynamic metaData;
//   String? description;
//   String? routePath;
//   String? keyWords;
//
//   SeoData({
//     this.id,
//     this.title,
//     this.metaData,
//     this.description,
//     this.routePath,
//     this.keyWords,
//   });
//
//   factory SeoData.fromJson(Map<String, dynamic> json) => SeoData(
//         id: json["id"],
//         title: json["title"],
//         metaData: json["metaData"],
//         description: json["description"],
//         routePath: json["routePath"],
//         keyWords: json["keyWords"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "title": title,
//         "metaData": metaData,
//         "description": description,
//         "routePath": routePath,
//         "keyWords": keyWords,
//       };
// }
// To parse this JSON data, do
//
//     final buyNowDetailModel = buyNowDetailModelFromJson(jsonString);

import 'dart:convert';

BuyNowDetailModel buyNowDetailModelFromJson(String str) => BuyNowDetailModel.fromJson(json.decode(str));

String buyNowDetailModelToJson(BuyNowDetailModel data) => json.encode(data.toJson());

class BuyNowDetailModel {
  String? message;
  Data? data;

  BuyNowDetailModel({
    this.message,
    this.data,
  });

  factory BuyNowDetailModel.fromJson(Map<String, dynamic> json) => BuyNowDetailModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  String? id;
  dynamic complication;
  String? name;
  String? description;
  String? shortDescription;
  String? mainAssetUrl;
  String? mainAssetlpfsUrl;
  String? mainAssetType;
  int? categoryId;
  String? primarySalePrice;
  bool? isShowReservePrice;
  int? currencyId;
  String? royaltyPercentage;
  dynamic ipfsImageHash;
  dynamic attributes;
  String? type;
  String? year;
  String? refNo;
  String? refName;
  String? fourthLine;
  String? saleType;
  dynamic assetHeight;
  dynamic assetWidth;
  dynamic assetWeight;
  String? thumbnailUrl;
  String? buyType;
  String? lotNumber;
  String? sku;
  String? lotAssay;
  String? biography;
  String? conditionalReportUrl;
  String? consignorId;
  String? favoriteCount;
  bool? isDraft;
  bool? isFavorite;
  bool? inCart;
  List<dynamic>? assetSubCategories;
  CategoryData? categoryData;
  CurrencyData? currencyData;
  List<AssetMediaFileDatum>? assetMediaFileData;
  List<dynamic>? editions;
  SeoData? seoData;
  List<EnquiryDetail>? enquiryDetail;
  List<dynamic>? caseMaterials;
  List<CaseSize>? caseSizes;

  Data({
    this.id,
    this.complication,
    this.name,
    this.description,
    this.shortDescription,
    this.mainAssetUrl,
    this.mainAssetlpfsUrl,
    this.mainAssetType,
    this.categoryId,
    this.primarySalePrice,
    this.isShowReservePrice,
    this.currencyId,
    this.royaltyPercentage,
    this.ipfsImageHash,
    this.attributes,
    this.type,
    this.year,
    this.refNo,
    this.refName,
    this.fourthLine,
    this.saleType,
    this.assetHeight,
    this.assetWidth,
    this.assetWeight,
    this.thumbnailUrl,
    this.buyType,
    this.lotNumber,
    this.sku,
    this.lotAssay,
    this.biography,
    this.conditionalReportUrl,
    this.consignorId,
    this.favoriteCount,
    this.isDraft,
    this.isFavorite,
    this.inCart,
    this.assetSubCategories,
    this.categoryData,
    this.currencyData,
    this.assetMediaFileData,
    this.editions,
    this.seoData,
    this.enquiryDetail,
    this.caseMaterials,
    this.caseSizes,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        complication: json["complication"],
        name: json["name"],
        description: json["description"],
        shortDescription: json["shortDescription"],
        mainAssetUrl: json["mainAssetUrl"],
        mainAssetlpfsUrl: json["mainAssetlpfsUrl"],
        mainAssetType: json["mainAssetType"],
        categoryId: json["categoryId"],
        primarySalePrice: json["primarySalePrice"],
        isShowReservePrice: json["isShowReservePrice"],
        currencyId: json["currencyId"],
        royaltyPercentage: json["royaltyPercentage"],
        ipfsImageHash: json["ipfsImageHash"],
        attributes: json["attributes"],
        type: json["type"],
        year: json["year"],
        refNo: json["refNo"],
        refName: json["refName"],
        fourthLine: json["fourthLine"],
        saleType: json["saleType"],
        assetHeight: json["assetHeight"],
        assetWidth: json["assetWidth"],
        assetWeight: json["assetWeight"],
        thumbnailUrl: json["thumbnailURL"],
        buyType: json["buyType"],
        lotNumber: json["lotNumber"],
        sku: json["sku"],
        lotAssay: json["lotAssay"],
        biography: json["biography"],
        conditionalReportUrl: json["conditionalReportUrl"],
        consignorId: json["consignorId"],
        favoriteCount: json["favoriteCount"],
        isDraft: json["isDraft"],
        isFavorite: json["isFavorite"],
        inCart: json["inCart"],
        assetSubCategories: json["AssetSubCategories"] == null ? [] : List<dynamic>.from(json["AssetSubCategories"]!.map((x) => x)),
        categoryData: json["categoryData"] == null ? null : CategoryData.fromJson(json["categoryData"]),
        currencyData: json["currencyData"] == null ? null : CurrencyData.fromJson(json["currencyData"]),
        assetMediaFileData: json["assetMediaFileData"] == null ? [] : List<AssetMediaFileDatum>.from(json["assetMediaFileData"]!.map((x) => AssetMediaFileDatum.fromJson(x))),
        editions: json["editions"] == null ? [] : List<dynamic>.from(json["editions"]!.map((x) => x)),
        seoData: json["seoData"] == null ? null : SeoData.fromJson(json["seoData"]),
        enquiryDetail: json["enquiryDetail"] == null ? [] : List<EnquiryDetail>.from(json["enquiryDetail"]!.map((x) => EnquiryDetail.fromJson(x))),
        caseMaterials: json["caseMaterials"] == null ? [] : List<dynamic>.from(json["caseMaterials"]!.map((x) => x)),
        caseSizes: json["caseSizes"] == null ? [] : List<CaseSize>.from(json["caseSizes"]!.map((x) => CaseSize.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "complication": complication,
        "name": name,
        "description": description,
        "shortDescription": shortDescription,
        "mainAssetUrl": mainAssetUrl,
        "mainAssetlpfsUrl": mainAssetlpfsUrl,
        "mainAssetType": mainAssetType,
        "categoryId": categoryId,
        "primarySalePrice": primarySalePrice,
        "isShowReservePrice": isShowReservePrice,
        "currencyId": currencyId,
        "royaltyPercentage": royaltyPercentage,
        "ipfsImageHash": ipfsImageHash,
        "attributes": attributes,
        "type": type,
        "year": year,
        "refNo": refNo,
        "refName": refName,
        "fourthLine": fourthLine,
        "saleType": saleType,
        "assetHeight": assetHeight,
        "assetWidth": assetWidth,
        "assetWeight": assetWeight,
        "thumbnailURL": thumbnailUrl,
        "buyType": buyType,
        "lotNumber": lotNumber,
        "sku": sku,
        "lotAssay": lotAssay,
        "biography": biography,
        "conditionalReportUrl": conditionalReportUrl,
        "consignorId": consignorId,
        "favoriteCount": favoriteCount,
        "isDraft": isDraft,
        "isFavorite": isFavorite,
        "inCart": inCart,
        "AssetSubCategories": assetSubCategories == null ? [] : List<dynamic>.from(assetSubCategories!.map((x) => x)),
        "categoryData": categoryData?.toJson(),
        "currencyData": currencyData?.toJson(),
        "assetMediaFileData": assetMediaFileData == null ? [] : List<dynamic>.from(assetMediaFileData!.map((x) => x.toJson())),
        "editions": editions == null ? [] : List<dynamic>.from(editions!.map((x) => x)),
        "seoData": seoData?.toJson(),
        "enquiryDetail": enquiryDetail == null ? [] : List<dynamic>.from(enquiryDetail!.map((x) => x.toJson())),
        "caseMaterials": caseMaterials == null ? [] : List<dynamic>.from(caseMaterials!.map((x) => x)),
        "caseSizes": caseSizes == null ? [] : List<dynamic>.from(caseSizes!.map((x) => x.toJson())),
      };
}

class AssetMediaFileDatum {
  String? id;
  String? assetId;
  String? filePath;
  String? fileType;
  bool? isMainAssetFile;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;

  AssetMediaFileDatum({
    this.id,
    this.assetId,
    this.filePath,
    this.fileType,
    this.isMainAssetFile,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory AssetMediaFileDatum.fromJson(Map<String, dynamic> json) => AssetMediaFileDatum(
        id: json["id"],
        assetId: json["assetId"],
        filePath: json["filePath"],
        fileType: json["fileType"],
        isMainAssetFile: json["isMainAssetFile"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "assetId": assetId,
        "filePath": filePath,
        "fileType": fileType,
        "isMainAssetFile": isMainAssetFile,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
      };
}

class CaseSize {
  int? id;
  dynamic caseSizeValue;

  CaseSize({
    this.id,
    this.caseSizeValue,
  });

  factory CaseSize.fromJson(Map<String, dynamic> json) => CaseSize(
        id: json["id"],
        caseSizeValue: json["caseSizeValue"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "caseSizeValue": caseSizeValue,
      };
}

class CategoryData {
  int? id;
  String? name;
  dynamic description;
  String? slug;
  dynamic imageUrl;
  dynamic bannerImageUrl;
  String? type;

  CategoryData({
    this.id,
    this.name,
    this.description,
    this.slug,
    this.imageUrl,
    this.bannerImageUrl,
    this.type,
  });

  factory CategoryData.fromJson(Map<String, dynamic> json) => CategoryData(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        slug: json["slug"],
        imageUrl: json["imageUrl"],
        bannerImageUrl: json["bannerImageUrl"],
        type: json["type"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "slug": slug,
        "imageUrl": imageUrl,
        "bannerImageUrl": bannerImageUrl,
        "type": type,
      };
}

class CurrencyData {
  int? id;
  String? name;
  String? currencyCode;
  String? currencyType;

  CurrencyData({
    this.id,
    this.name,
    this.currencyCode,
    this.currencyType,
  });

  factory CurrencyData.fromJson(Map<String, dynamic> json) => CurrencyData(
        id: json["id"],
        name: json["name"],
        currencyCode: json["currencyCode"],
        currencyType: json["currencyType"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "currencyCode": currencyCode,
        "currencyType": currencyType,
      };
}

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

class SeoData {
  int? id;
  String? title;
  dynamic metaData;
  String? description;
  String? routePath;
  String? keyWords;

  SeoData({
    this.id,
    this.title,
    this.metaData,
    this.description,
    this.routePath,
    this.keyWords,
  });

  factory SeoData.fromJson(Map<String, dynamic> json) => SeoData(
        id: json["id"],
        title: json["title"],
        metaData: json["metaData"],
        description: json["description"],
        routePath: json["routePath"],
        keyWords: json["keyWords"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "metaData": metaData,
        "description": description,
        "routePath": routePath,
        "keyWords": keyWords,
      };
}
