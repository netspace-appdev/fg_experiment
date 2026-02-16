// To parse this JSON data, do
//
//     final viewCollectionModel = viewCollectionModelFromJson(jsonString);

import 'dart:convert';

ViewCollectionModel viewCollectionModelFromJson(String str) => ViewCollectionModel.fromJson(json.decode(str));

String viewCollectionModelToJson(ViewCollectionModel data) => json.encode(data.toJson());

class ViewCollectionModel {
  String? message;
  Data? data;

  ViewCollectionModel({
    this.message,
    this.data,
  });

  factory ViewCollectionModel.fromJson(Map<String, dynamic> json) => ViewCollectionModel(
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

  Data({
    this.pageMeta,
    this.assetList,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: json["pageMeta"] == null ? null : PageMeta.fromJson(json["pageMeta"]),
        assetList: json["assetList"] == null ? [] : List<AssetList>.from(json["assetList"]!.map((x) => AssetList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "assetList": assetList == null ? [] : List<dynamic>.from(assetList!.map((x) => x.toJson())),
      };
}

class AssetList {
  String? id;
  String? name;
  String? type;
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
  dynamic primarySalePrice;
  bool? isShowReservePrice;
  int? currencyId;
  int? creatorId;
  String? ipfsImageHash;
  dynamic attributes;
  String? year;
  String? refNo;
  String? refName;
  dynamic fourthLine;
  String? saleType;
  dynamic assetHeight;
  dynamic assetWidth;
  dynamic assetWeight;
  String? thumbnailUrl;
  String? importType;
  bool? isDraft;
  String? buyType;
  String? complication;
  String? lotNumber;
  String? sku;
  String? lotAssay;
  String? biography;
  String? conditionalReportUrl;
  bool? sold;
  dynamic consignorId;
  dynamic listingOrder;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;
  String? favoriteCount;
  bool? issold;
  bool? isFavorite;
  List<EnquiryDetail>? enquiryDetail;
  String? editionId;
  DateTime? startTime;
  DateTime? endTime;
  String? status;
  dynamic highestBidder;
  String? bidAmount;
  dynamic currency;
  dynamic contractualDescriptionUrl;
  dynamic nonContractualDescriptionUrl;
  bool? isHighlight;
  dynamic highlightOrder;
  String? minPrice;
  String? maxPrice;
  DateTime? scheduledEndTime;
  String? currentBidId;
  int? phase;
  String? auctionId;
  int? dynamicPhaseCount;
  dynamic startBidPrice;
  String? reservePrice;
  AssetEdition? assetEdition;
  CurrentBidData? currentBidData;

  AssetList({
    this.id,
    this.name,
    this.type,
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
    this.year,
    this.refNo,
    this.refName,
    this.fourthLine,
    this.saleType,
    this.assetHeight,
    this.assetWidth,
    this.assetWeight,
    this.thumbnailUrl,
    this.importType,
    this.isDraft,
    this.buyType,
    this.complication,
    this.lotNumber,
    this.sku,
    this.lotAssay,
    this.biography,
    this.conditionalReportUrl,
    this.sold,
    this.consignorId,
    this.listingOrder,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.favoriteCount,
    this.issold,
    this.isFavorite,
    this.enquiryDetail,
    this.editionId,
    this.startTime,
    this.endTime,
    this.status,
    this.highestBidder,
    this.bidAmount,
    this.currency,
    this.contractualDescriptionUrl,
    this.nonContractualDescriptionUrl,
    this.isHighlight,
    this.highlightOrder,
    this.minPrice,
    this.maxPrice,
    this.scheduledEndTime,
    this.currentBidId,
    this.phase,
    this.auctionId,
    this.dynamicPhaseCount,
    this.startBidPrice,
    this.reservePrice,
    this.assetEdition,
    this.currentBidData,
  });

  factory AssetList.fromJson(Map<String, dynamic> json) => AssetList(
        id: json["id"],
        name: json["name"],
        type: json["type"],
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
        year: json["year"],
        refNo: json["refNo"],
        refName: json["refName"],
        fourthLine: json["fourthLine"],
        saleType: json["saleType"],
        assetHeight: json["assetHeight"],
        assetWidth: json["assetWidth"],
        assetWeight: json["assetWeight"],
        thumbnailUrl: json["thumbnailURL"],
        importType: json["importType"],
        isDraft: json["isDraft"],
        buyType: json["buyType"],
        complication: json["complication"],
        lotNumber: json["lotNumber"],
        sku: json["sku"],
        lotAssay: json["lotAssay"],
        biography: json["biography"],
        conditionalReportUrl: json["conditionalReportUrl"],
        sold: json["sold"],
        consignorId: json["consignorId"],
        listingOrder: json["listingOrder"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
        favoriteCount: json["favoriteCount"],
        issold: json["issold"],
        isFavorite: json["isFavorite"],
        enquiryDetail: json["enquiryDetail"] == null ? [] : List<EnquiryDetail>.from(json["enquiryDetail"]!.map((x) => EnquiryDetail.fromJson(x))),
        editionId: json["editionId"],
        startTime: json["startTime"] == null ? null : DateTime.parse(json["startTime"]),
        endTime: json["endTime"] == null ? null : DateTime.parse(json["endTime"]),
        status: json["status"],
        highestBidder: json["highestBidder"],
        bidAmount: json["bidAmount"],
        currency: json["currency"],
        contractualDescriptionUrl: json["contractualDescriptionUrl"],
        nonContractualDescriptionUrl: json["nonContractualDescriptionUrl"],
        isHighlight: json["isHighlight"],
        highlightOrder: json["highlightOrder"],
        minPrice: json["minPrice"],
        maxPrice: json["maxPrice"],
        scheduledEndTime: json["scheduledEndTime"] == null ? null : DateTime.parse(json["scheduledEndTime"]),
        currentBidId: json["currentBidId"],
        phase: json["phase"],
        auctionId: json["auctionID"],
        dynamicPhaseCount: json["dynamicPhaseCount"],
        startBidPrice: json["startBidPrice"],
        reservePrice: json["reservePrice"],
        assetEdition: json["assetEdition"] == null ? null : AssetEdition.fromJson(json["assetEdition"]),
        currentBidData: json["currentBidData"] == null ? null : CurrentBidData.fromJson(json["currentBidData"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "type": type,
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
        "year": year,
        "refNo": refNo,
        "refName": refName,
        "fourthLine": fourthLine,
        "saleType": saleType,
        "assetHeight": assetHeight,
        "assetWidth": assetWidth,
        "assetWeight": assetWeight,
        "thumbnailURL": thumbnailUrl,
        "importType": importType,
        "isDraft": isDraft,
        "buyType": buyType,
        "complication": complication,
        "lotNumber": lotNumber,
        "sku": sku,
        "lotAssay": lotAssay,
        "biography": biography,
        "conditionalReportUrl": conditionalReportUrl,
        "sold": sold,
        "consignorId": consignorId,
        "listingOrder": listingOrder,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
        "favoriteCount": favoriteCount,
        "issold": issold,
        "isFavorite": isFavorite,
        "enquiryDetail": enquiryDetail == null ? [] : List<dynamic>.from(enquiryDetail!.map((x) => x.toJson())),
        "editionId": editionId,
        "startTime": startTime?.toIso8601String(),
        "endTime": endTime?.toIso8601String(),
        "status": status,
        "highestBidder": highestBidder,
        "bidAmount": bidAmount,
        "currency": currency,
        "contractualDescriptionUrl": contractualDescriptionUrl,
        "nonContractualDescriptionUrl": nonContractualDescriptionUrl,
        "isHighlight": isHighlight,
        "highlightOrder": highlightOrder,
        "minPrice": minPrice,
        "maxPrice": maxPrice,
        "scheduledEndTime": scheduledEndTime?.toIso8601String(),
        "currentBidId": currentBidId,
        "phase": phase,
        "auctionID": auctionId,
        "dynamicPhaseCount": dynamicPhaseCount,
        "startBidPrice": startBidPrice,
        "reservePrice": reservePrice,
        "assetEdition": assetEdition?.toJson(),
        "currentBidData": currentBidData?.toJson(),
      };
}

class AssetEdition {
  int? id;
  String? assetId;
  bool? isParent;
  int? edition;
  int? viewCount;
  bool? forSell;
  String? ownerId;
  String? resellPrice;
  bool? isResell;
  String? saleType;
  bool? isBanner;
  bool? isActive;
  bool? isHomepageAsset;
  bool? isFeaturedAsset;
  String? status;
  DateTime? listDate;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;
  AssetsData? assetsData;
  UserAssetEdition? userAssetEdition;

  AssetEdition({
    this.id,
    this.assetId,
    this.isParent,
    this.edition,
    this.viewCount,
    this.forSell,
    this.ownerId,
    this.resellPrice,
    this.isResell,
    this.saleType,
    this.isBanner,
    this.isActive,
    this.isHomepageAsset,
    this.isFeaturedAsset,
    this.status,
    this.listDate,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.assetsData,
    this.userAssetEdition,
  });

  factory AssetEdition.fromJson(Map<String, dynamic> json) => AssetEdition(
        id: json["id"],
        assetId: json["assetId"],
        isParent: json["isParent"],
        edition: json["edition"],
        viewCount: json["viewCount"],
        forSell: json["forSell"],
        ownerId: json["ownerId"],
        resellPrice: json["resellPrice"],
        isResell: json["isResell"],
        saleType: json["saleType"],
        isBanner: json["isBanner"],
        isActive: json["isActive"],
        isHomepageAsset: json["isHomepageAsset"],
        isFeaturedAsset: json["isFeaturedAsset"],
        status: json["status"],
        listDate: json["listDate"] == null ? null : DateTime.parse(json["listDate"]),
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
        assetsData: json["assetsData"] == null ? null : AssetsData.fromJson(json["assetsData"]),
        userAssetEdition: json["userAssetEdition"] == null ? null : UserAssetEdition.fromJson(json["userAssetEdition"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "assetId": assetId,
        "isParent": isParent,
        "edition": edition,
        "viewCount": viewCount,
        "forSell": forSell,
        "ownerId": ownerId,
        "resellPrice": resellPrice,
        "isResell": isResell,
        "saleType": saleType,
        "isBanner": isBanner,
        "isActive": isActive,
        "isHomepageAsset": isHomepageAsset,
        "isFeaturedAsset": isFeaturedAsset,
        "status": status,
        "listDate": listDate?.toIso8601String(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
        "assetsData": assetsData?.toJson(),
        "userAssetEdition": userAssetEdition?.toJson(),
      };
}

class AssetsData {
  String? id;
  String? name;
  String? type;
  String? description;
  String? shortDescription;
  String? mainAssetUrl;
  String? mainAssetlpfsUrl;
  String? mainAssetType;
  String? royaltyPercentage;
  int? categoryId;
  dynamic collectionId;
  int? totalEditionCount;
  dynamic soldEditionCount;
  String? primarySalePrice;
  bool? isShowReservePrice;
  int? currencyId;
  int? creatorId;
  String? ipfsImageHash;
  dynamic attributes;
  String? year;
  String? refNo;
  String? refName;
  String? fourthLine;
  String? saleType;
  String? assetHeight;
  String? assetWidth;
  String? assetWeight;
  String? thumbnailUrl;
  String? importType;
  bool? isDraft;
  dynamic buyType;
  String? complication;
  String? lotNumber;
  dynamic sku;
  String? lotAssay;
  String? biography;
  String? conditionalReportUrl;
  bool? sold;
  dynamic consignorId;
  dynamic listingOrder;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;
  String? favoriteCount;
  bool? issold;
  bool? isFavorite;
  SeoData? seoData;
  UserAssetEdition? assetCreator;
  CategoryData? categoryData;

  AssetsData({
    this.id,
    this.name,
    this.type,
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
    this.year,
    this.refNo,
    this.refName,
    this.fourthLine,
    this.saleType,
    this.assetHeight,
    this.assetWidth,
    this.assetWeight,
    this.thumbnailUrl,
    this.importType,
    this.isDraft,
    this.buyType,
    this.complication,
    this.lotNumber,
    this.sku,
    this.lotAssay,
    this.biography,
    this.conditionalReportUrl,
    this.sold,
    this.consignorId,
    this.listingOrder,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.favoriteCount,
    this.issold,
    this.isFavorite,
    this.seoData,
    this.assetCreator,
    this.categoryData,
  });

  factory AssetsData.fromJson(Map<String, dynamic> json) => AssetsData(
        id: json["id"],
        name: json["name"],
        type: json["type"],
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
        year: json["year"],
        refNo: json["refNo"],
        refName: json["refName"],
        fourthLine: json["fourthLine"],
        saleType: json["saleType"],
        assetHeight: json["assetHeight"],
        assetWidth: json["assetWidth"],
        assetWeight: json["assetWeight"],
        thumbnailUrl: json["thumbnailURL"],
        importType: json["importType"],
        isDraft: json["isDraft"],
        buyType: json["buyType"],
        complication: json["complication"],
        lotNumber: json["lotNumber"],
        sku: json["sku"],
        lotAssay: json["lotAssay"],
        biography: json["biography"],
        conditionalReportUrl: json["conditionalReportUrl"],
        sold: json["sold"],
        consignorId: json["consignorId"],
        listingOrder: json["listingOrder"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
        favoriteCount: json["favoriteCount"],
        issold: json["issold"],
        isFavorite: json["isFavorite"],
        seoData: json["seoData"] == null ? null : SeoData.fromJson(json["seoData"]),
        assetCreator: json["assetCreator"] == null ? null : UserAssetEdition.fromJson(json["assetCreator"]),
        categoryData: json["categoryData"] == null ? null : CategoryData.fromJson(json["categoryData"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "type": type,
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
        "year": year,
        "refNo": refNo,
        "refName": refName,
        "fourthLine": fourthLine,
        "saleType": saleType,
        "assetHeight": assetHeight,
        "assetWidth": assetWidth,
        "assetWeight": assetWeight,
        "thumbnailURL": thumbnailUrl,
        "importType": importType,
        "isDraft": isDraft,
        "buyType": buyType,
        "complication": complication,
        "lotNumber": lotNumber,
        "sku": sku,
        "lotAssay": lotAssay,
        "biography": biography,
        "conditionalReportUrl": conditionalReportUrl,
        "sold": sold,
        "consignorId": consignorId,
        "listingOrder": listingOrder,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
        "favoriteCount": favoriteCount,
        "issold": issold,
        "isFavorite": isFavorite,
        "seoData": seoData?.toJson(),
        "assetCreator": assetCreator?.toJson(),
        "categoryData": categoryData?.toJson(),
      };
}

class UserAssetEdition {
  String? id;
  String? firstName;
  String? lastName;
  String? userName;
  String? email;
  String? phone;
  dynamic countryCode;
  String? role;
  String? loginType;
  String? profilePicUrl;
  dynamic walletAddress;
  bool? emailVerified;
  bool? isBlocked;
  bool? isWhitelisted;
  dynamic description;
  dynamic socialLinks;
  dynamic bannerImage;
  bool? isActive;
  bool? is2Fa;
  bool? isScan;
  String? secretKey;
  String? kycStatus;
  dynamic maxBidAmount;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;

  UserAssetEdition({
    this.id,
    this.firstName,
    this.lastName,
    this.userName,
    this.email,
    this.phone,
    this.countryCode,
    this.role,
    this.loginType,
    this.profilePicUrl,
    this.walletAddress,
    this.emailVerified,
    this.isBlocked,
    this.isWhitelisted,
    this.description,
    this.socialLinks,
    this.bannerImage,
    this.isActive,
    this.is2Fa,
    this.isScan,
    this.secretKey,
    this.kycStatus,
    this.maxBidAmount,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory UserAssetEdition.fromJson(Map<String, dynamic> json) => UserAssetEdition(
        id: json["id"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        userName: json["userName"],
        email: json["email"],
        phone: json["phone"],
        countryCode: json["countryCode"],
        role: json["role"],
        loginType: json["loginType"],
        profilePicUrl: json["profilePicUrl"],
        walletAddress: json["walletAddress"],
        emailVerified: json["emailVerified"],
        isBlocked: json["isBlocked"],
        isWhitelisted: json["isWhitelisted"],
        description: json["description"],
        socialLinks: json["socialLinks"],
        bannerImage: json["bannerImage"],
        isActive: json["isActive"],
        is2Fa: json["is2Fa"],
        isScan: json["isScan"],
        secretKey: json["secretKey"],
        kycStatus: json["kycStatus"],
        maxBidAmount: json["maxBidAmount"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "firstName": firstName,
        "lastName": lastName,
        "userName": userName,
        "email": email,
        "phone": phone,
        "countryCode": countryCode,
        "role": role,
        "loginType": loginType,
        "profilePicUrl": profilePicUrl,
        "walletAddress": walletAddress,
        "emailVerified": emailVerified,
        "isBlocked": isBlocked,
        "isWhitelisted": isWhitelisted,
        "description": description,
        "socialLinks": socialLinks,
        "bannerImage": bannerImage,
        "isActive": isActive,
        "is2Fa": is2Fa,
        "isScan": isScan,
        "secretKey": secretKey,
        "kycStatus": kycStatus,
        "maxBidAmount": maxBidAmount,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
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

class SeoData {
  int? id;
  String? title;
  String? metaData;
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

class CurrentBidData {
  String? id;
  String? bidType;
  String? bidAmount;
  String? upperLimit;
  bool? isActive;
  String? auctionId;
  String? userId;
  DateTime? createdAt;
  DateTime? updatedAt;

  CurrentBidData({
    this.id,
    this.bidType,
    this.bidAmount,
    this.upperLimit,
    this.isActive,
    this.auctionId,
    this.userId,
    this.createdAt,
    this.updatedAt,
  });

  factory CurrentBidData.fromJson(Map<String, dynamic> json) => CurrentBidData(
        id: json["id"],
        bidType: json["bidType"],
        bidAmount: json["bidAmount"],
        upperLimit: json["upperLimit"],
        isActive: json["isActive"],
        auctionId: json["auctionId"],
        userId: json["userId"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "bidType": bidType,
        "bidAmount": bidAmount,
        "upperLimit": upperLimit,
        "isActive": isActive,
        "auctionId": auctionId,
        "userId": userId,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}

class EnquiryDetail {
  int? id;
  int? userId;
  int? assetId;
  String? status;
  String? assetName;
  String? price;
  dynamic sku;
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

class PageMeta {
  int? page;
  int? items;

  PageMeta({
    this.page,
    this.items,
  });

  factory PageMeta.fromJson(Map<String, dynamic> json) => PageMeta(
        page: json["page"],
        items: json["items"],
      );

  Map<String, dynamic> toJson() => {
        "page": page,
        "items": items,
      };
}
