import 'dart:convert';

GetAllFavoriteModel getAllFavoriteModelFromJson(String str) => GetAllFavoriteModel.fromJson(json.decode(str));

String getAllFavoriteModelToJson(GetAllFavoriteModel data) => json.encode(data.toJson());

class GetAllFavoriteModel {
  String? message;
  Data? data;

  GetAllFavoriteModel({
    this.message,
    this.data,
  });

  factory GetAllFavoriteModel.fromJson(Map<String, dynamic> json) => GetAllFavoriteModel(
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
  List<FavoriteList>? favoriteList;
  ExchangeRates? exchangeRates;

  Data({
    this.pageMeta,
    this.favoriteList,
    this.exchangeRates,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: json["pageMeta"] == null ? null : PageMeta.fromJson(json["pageMeta"]),
        favoriteList: json["favoriteList"] == null ? [] : List<FavoriteList>.from(json["favoriteList"]!.map((x) => FavoriteList.fromJson(x))),
        exchangeRates: json["exchangeRates"] == null ? null : ExchangeRates.fromJson(json["exchangeRates"]),
      );

  Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "favoriteList": favoriteList == null ? [] : List<dynamic>.from(favoriteList!.map((x) => x.toJson())),
        "exchangeRates": exchangeRates?.toJson(),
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

class FavoriteList {
  String? id;
  String? assetId;
  String? userId;
  DateTime? createdAt;
  Asset? asset;
  User? user;

  FavoriteList({
    this.id,
    this.assetId,
    this.userId,
    this.createdAt,
    this.asset,
    this.user,
  });

  factory FavoriteList.fromJson(Map<String, dynamic> json) => FavoriteList(
        id: json["id"],
        assetId: json["assetId"],
        userId: json["userId"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        asset: json["asset"] == null ? null : Asset.fromJson(json["asset"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "assetId": assetId,
        "userId": userId,
        "createdAt": createdAt?.toIso8601String(),
        "asset": asset?.toJson(),
        "user": user?.toJson(),
      };
}

class Asset {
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
  String? buyType;
  dynamic complication;
  String? lotNumber;
  String? sku;
  String? lotAssay;
  String? biography;
  String? conditionalReportUrl;
  bool? sold;
  String? consignorId;
  int? listingOrder;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;
  User? assetCreator;
  Auction? auction;

  Asset({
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
    this.assetCreator,
    this.auction,
  });

  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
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
        assetCreator: json["assetCreator"] == null ? null : User.fromJson(json["assetCreator"]),
        auction: json["auction"] == null ? null : Auction.fromJson(json["auction"]),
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
        "assetCreator": assetCreator?.toJson(),
        "auction": auction?.toJson(),
      };
}

class User {
  String? id;
  String? firstName;
  String? lastName;
  String? userName;
  String? email;
  String? phone;
  String? countryCode;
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

  User({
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

  factory User.fromJson(Map<String, dynamic> json) => User(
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

class Auction {
  String? id;
  String? editionId;
  DateTime? startTime;
  DateTime? endTime;
  String? status;
  dynamic highestBidder;
  String? bidAmount;
  dynamic currency;
  String? type;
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
  String? sku;
  String? lotNumber;
  String? lotAssay;
  String? biography;
  String? conditionalReportUrl;
  int? dynamicPhaseCount;
  dynamic startBidPrice;
  String? reservePrice;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;
  CurrentBidData? currentBidData;

  Auction({
    this.id,
    this.editionId,
    this.startTime,
    this.endTime,
    this.status,
    this.highestBidder,
    this.bidAmount,
    this.currency,
    this.type,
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
    this.sku,
    this.lotNumber,
    this.lotAssay,
    this.biography,
    this.conditionalReportUrl,
    this.dynamicPhaseCount,
    this.startBidPrice,
    this.reservePrice,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.currentBidData,
  });

  factory Auction.fromJson(Map<String, dynamic> json) => Auction(
        id: json["id"],
        editionId: json["editionId"],
        startTime: json["startTime"] == null ? null : DateTime.parse(json["startTime"]),
        endTime: json["endTime"] == null ? null : DateTime.parse(json["endTime"]),
        status: json["status"],
        highestBidder: json["highestBidder"],
        bidAmount: json["bidAmount"],
        currency: json["currency"],
        type: json["type"],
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
        sku: json["sku"],
        lotNumber: json["lotNumber"],
        lotAssay: json["lotAssay"],
        biography: json["biography"],
        conditionalReportUrl: json["conditionalReportUrl"],
        dynamicPhaseCount: json["dynamicPhaseCount"],
        startBidPrice: json["startBidPrice"],
        reservePrice: json["reservePrice"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
        currentBidData: json["currentBidData"] == null ? null : CurrentBidData.fromJson(json["currentBidData"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "editionId": editionId,
        "startTime": startTime?.toIso8601String(),
        "endTime": endTime?.toIso8601String(),
        "status": status,
        "highestBidder": highestBidder,
        "bidAmount": bidAmount,
        "currency": currency,
        "type": type,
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
        "sku": sku,
        "lotNumber": lotNumber,
        "lotAssay": lotAssay,
        "biography": biography,
        "conditionalReportUrl": conditionalReportUrl,
        "dynamicPhaseCount": dynamicPhaseCount,
        "startBidPrice": startBidPrice,
        "reservePrice": reservePrice,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
        "currentBidData": currentBidData?.toJson(),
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

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
