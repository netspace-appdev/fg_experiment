class FeaturedHomeAssetsHighlightModel {
  String? message;
  Data? data;

  FeaturedHomeAssetsHighlightModel({this.message, this.data});

  FeaturedHomeAssetsHighlightModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  PageMeta? pageMeta;
  List<HighlightAssetList>? highlightAssetList;

  Data({this.pageMeta, this.highlightAssetList});

  Data.fromJson(Map<String, dynamic> json) {
    pageMeta = json['pageMeta'] != null
        ? new PageMeta.fromJson(json['pageMeta'])
        : null;
    if (json['highlightAssetList'] != null) {
      highlightAssetList = <HighlightAssetList>[];
      json['highlightAssetList'].forEach((v) {
        highlightAssetList!.add(new HighlightAssetList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.pageMeta != null) {
      data['pageMeta'] = this.pageMeta!.toJson();
    }
    if (this.highlightAssetList != null) {
      data['highlightAssetList'] =
          this.highlightAssetList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PageMeta {
  int? totalItems;
  int? page;
  int? items;

  PageMeta({this.totalItems, this.page, this.items});

  PageMeta.fromJson(Map<String, dynamic> json) {
    totalItems = json['totalItems'];
    page = json['page'];
    items = json['items'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['totalItems'] = this.totalItems;
    data['page'] = this.page;
    data['items'] = this.items;
    return data;
  }
}

class HighlightAssetList {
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
  int? collectionId;
  int? totalEditionCount;
  int? soldEditionCount;
  String? primarySalePrice;
  bool? isShowReservePrice;
  int? currencyId;
  int? creatorId;
  String? ipfsImageHash;
  String? attributes;
  String? year;
  String? refNo;
  String? refName;
  String? fourthLine;
  String? saleType;
  num? assetHeight;
  num? assetWidth;
  num? assetWeight;
  String? thumbnailURL;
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
  String? consignorId;
  int? listingOrder;
  int? visitCount;
  bool? isHighlight;
  int? servicingFee;
  int? unsoldLotFee;
  int? estimationFee;
  bool? inventory;
  String? salesDescription;
  String? shippingDescription;
  bool? bonded;
  String? bondId;
  int? importPermitId;
  String? imageAltTag;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  AssetCreator? assetCreator;
  CategoryData? categoryData;

  HighlightAssetList(
      {this.id,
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
        this.thumbnailURL,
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
        this.visitCount,
        this.isHighlight,
        this.servicingFee,
        this.unsoldLotFee,
        this.estimationFee,
        this.inventory,
        this.salesDescription,
        this.shippingDescription,
        this.bonded,
        this.bondId,
        this.importPermitId,
        this.imageAltTag,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.assetCreator,
        this.categoryData});

  HighlightAssetList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    type = json['type'];
    description = json['description'];
    shortDescription = json['shortDescription'];
    mainAssetUrl = json['mainAssetUrl'];
    mainAssetlpfsUrl = json['mainAssetlpfsUrl'];
    mainAssetType = json['mainAssetType'];
    royaltyPercentage = json['royaltyPercentage'];
    categoryId = json['categoryId'];
    collectionId = json['collectionId'];
    totalEditionCount = json['totalEditionCount'];
    soldEditionCount = json['soldEditionCount'];
    primarySalePrice = json['primarySalePrice'];
    isShowReservePrice = json['isShowReservePrice'];
    currencyId = json['currencyId'];
    creatorId = json['creatorId'];
    ipfsImageHash = json['ipfsImageHash'];
    attributes = json['attributes'];
    year = json['year'];
    refNo = json['refNo'];
    refName = json['refName'];
    fourthLine = json['fourthLine'];
    saleType = json['saleType'];
    assetHeight = json['assetHeight'];
    assetWidth = json['assetWidth'];
    assetWeight = json['assetWeight'];
    thumbnailURL = json['thumbnailURL'];
    importType = json['importType'];
    isDraft = json['isDraft'];
    buyType = json['buyType'];
    complication = json['complication'];
    lotNumber = json['lotNumber'];
    sku = json['sku'];
    lotAssay = json['lotAssay'];
    biography = json['biography'];
    conditionalReportUrl = json['conditionalReportUrl'];
    sold = json['sold'];
    consignorId = json['consignorId'];
    listingOrder = json['listingOrder'];
    visitCount = json['visitCount'];
    isHighlight = json['isHighlight'];
    servicingFee = json['servicingFee'];
    unsoldLotFee = json['unsoldLotFee'];
    estimationFee = json['estimationFee'];
    inventory = json['inventory'];
    salesDescription = json['salesDescription'];
    shippingDescription = json['shippingDescription'];
    bonded = json['bonded'];
    bondId = json['bondId'];
    importPermitId = json['importPermitId'];
    imageAltTag = json['imageAltTag'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
    assetCreator = json['assetCreator'] != null
        ? new AssetCreator.fromJson(json['assetCreator'])
        : null;
    categoryData = json['categoryData'] != null
        ? new CategoryData.fromJson(json['categoryData'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['type'] = this.type;
    data['description'] = this.description;
    data['shortDescription'] = this.shortDescription;
    data['mainAssetUrl'] = this.mainAssetUrl;
    data['mainAssetlpfsUrl'] = this.mainAssetlpfsUrl;
    data['mainAssetType'] = this.mainAssetType;
    data['royaltyPercentage'] = this.royaltyPercentage;
    data['categoryId'] = this.categoryId;
    data['collectionId'] = this.collectionId;
    data['totalEditionCount'] = this.totalEditionCount;
    data['soldEditionCount'] = this.soldEditionCount;
    data['primarySalePrice'] = this.primarySalePrice;
    data['isShowReservePrice'] = this.isShowReservePrice;
    data['currencyId'] = this.currencyId;
    data['creatorId'] = this.creatorId;
    data['ipfsImageHash'] = this.ipfsImageHash;
    data['attributes'] = this.attributes;
    data['year'] = this.year;
    data['refNo'] = this.refNo;
    data['refName'] = this.refName;
    data['fourthLine'] = this.fourthLine;
    data['saleType'] = this.saleType;
    data['assetHeight'] = this.assetHeight;
    data['assetWidth'] = this.assetWidth;
    data['assetWeight'] = this.assetWeight;
    data['thumbnailURL'] = this.thumbnailURL;
    data['importType'] = this.importType;
    data['isDraft'] = this.isDraft;
    data['buyType'] = this.buyType;
    data['complication'] = this.complication;
    data['lotNumber'] = this.lotNumber;
    data['sku'] = this.sku;
    data['lotAssay'] = this.lotAssay;
    data['biography'] = this.biography;
    data['conditionalReportUrl'] = this.conditionalReportUrl;
    data['sold'] = this.sold;
    data['consignorId'] = this.consignorId;
    data['listingOrder'] = this.listingOrder;
    data['visitCount'] = this.visitCount;
    data['isHighlight'] = this.isHighlight;
    data['servicingFee'] = this.servicingFee;
    data['unsoldLotFee'] = this.unsoldLotFee;
    data['estimationFee'] = this.estimationFee;
    data['inventory'] = this.inventory;
    data['salesDescription'] = this.salesDescription;
    data['shippingDescription'] = this.shippingDescription;
    data['bonded'] = this.bonded;
    data['bondId'] = this.bondId;
    data['importPermitId'] = this.importPermitId;
    data['imageAltTag'] = this.imageAltTag;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    if (this.assetCreator != null) {
      data['assetCreator'] = this.assetCreator!.toJson();
    }
    if (this.categoryData != null) {
      data['categoryData'] = this.categoryData!.toJson();
    }
    return data;
  }
}

class AssetCreator {
  String? id;
  String? firstName;
  String? lastName;
  String? userName;
  String? email;
  String? phone;
  dynamic? countryCode;
  String? role;
  String? loginType;
  String? profilePicUrl;
  dynamic? walletAddress;
  bool? emailVerified;
  bool? isBlocked;
  bool? isWhitelisted;
  dynamic? description;
  dynamic? socialLinks;
  dynamic? bannerImage;
  bool? isActive;
  bool? is2Fa;
  bool? isScan;
  String? secretKey;
  String? kycStatus;
  dynamic? maxBidAmount;
  Null? type;
  Null? sumSubDocLink;
  String? createdAt;
  String? updatedAt;
  Null? deletedAt;

  AssetCreator(
      {this.id,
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
        this.type,
        this.sumSubDocLink,
        this.createdAt,
        this.updatedAt,
        this.deletedAt});

  AssetCreator.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    userName = json['userName'];
    email = json['email'];
    phone = json['phone'];
    countryCode = json['countryCode'];
    role = json['role'];
    loginType = json['loginType'];
    profilePicUrl = json['profilePicUrl'];
    walletAddress = json['walletAddress'];
    emailVerified = json['emailVerified'];
    isBlocked = json['isBlocked'];
    isWhitelisted = json['isWhitelisted'];
    description = json['description'];
    socialLinks = json['socialLinks'];
    bannerImage = json['bannerImage'];
    isActive = json['isActive'];
    is2Fa = json['is2Fa'];
    isScan = json['isScan'];
    secretKey = json['secretKey'];
    kycStatus = json['kycStatus'];
    maxBidAmount = json['maxBidAmount'];
    type = json['type'];
    sumSubDocLink = json['sumSubDocLink'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['userName'] = this.userName;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['countryCode'] = this.countryCode;
    data['role'] = this.role;
    data['loginType'] = this.loginType;
    data['profilePicUrl'] = this.profilePicUrl;
    data['walletAddress'] = this.walletAddress;
    data['emailVerified'] = this.emailVerified;
    data['isBlocked'] = this.isBlocked;
    data['isWhitelisted'] = this.isWhitelisted;
    data['description'] = this.description;
    data['socialLinks'] = this.socialLinks;
    data['bannerImage'] = this.bannerImage;
    data['isActive'] = this.isActive;
    data['is2Fa'] = this.is2Fa;
    data['isScan'] = this.isScan;
    data['secretKey'] = this.secretKey;
    data['kycStatus'] = this.kycStatus;
    data['maxBidAmount'] = this.maxBidAmount;
    data['type'] = this.type;
    data['sumSubDocLink'] = this.sumSubDocLink;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    return data;
  }
}

class CategoryData {
  int? id;
  String? name;
  Null? description;
  String? slug;
  Null? imageUrl;
  Null? bannerImageUrl;
  String? type;

  CategoryData(
      {this.id,
        this.name,
        this.description,
        this.slug,
        this.imageUrl,
        this.bannerImageUrl,
        this.type});

  CategoryData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    slug = json['slug'];
    imageUrl = json['imageUrl'];
    bannerImageUrl = json['bannerImageUrl'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    data['slug'] = this.slug;
    data['imageUrl'] = this.imageUrl;
    data['bannerImageUrl'] = this.bannerImageUrl;
    data['type'] = this.type;
    return data;
  }
}
