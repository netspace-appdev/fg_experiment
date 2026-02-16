class GetAuctionByAuctionIdModel {
  String? message;
  Data? data;

  GetAuctionByAuctionIdModel({this.message, this.data});

  GetAuctionByAuctionIdModel.fromJson(Map<String, dynamic> json) {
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
  List<Auctions>? auctions;

  Data({this.pageMeta, this.auctions});

  Data.fromJson(Map<String, dynamic> json) {
    pageMeta = json['pageMeta'] != null ? new PageMeta.fromJson(json['pageMeta']) : null;
    if (json['auctions'] != null) {
      auctions = <Auctions>[];
      json['auctions'].forEach((v) {
        auctions!.add(new Auctions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.pageMeta != null) {
      data['pageMeta'] = this.pageMeta!.toJson();
    }
    if (this.auctions != null) {
      data['auctions'] = this.auctions!.map((v) => v.toJson()).toList();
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

class Auctions {
  String? id;
  String? editionId;
  String? startTime;
  String? endTime;
  String? status;
  Null highestBidder;
  String? bidAmount;
  Null currency;
  String? type;
  Null contractualDescriptionUrl;
  Null nonContractualDescriptionUrl;
  bool? isHighlight;
  String? minPrice;
  String? maxPrice;
  String? scheduledEndTime;
  String? currentBidId;
  int? phase;
  String? auctionID;
  String? sku;
  String? lotNumber;
  String? lotAssay;
  String? biography;
  String? conditionalReportUrl;
  int? dynamicPhaseCount;
  Null startBidPrice;
  String? reservePrice;
  String? createdAt;
  String? updatedAt;
  Null deletedAt;
  AssetEdition? assetEdition;
  CurrentBidData? currentBidData;

  Auctions({this.id, this.editionId, this.startTime, this.endTime, this.status, this.highestBidder, this.bidAmount, this.currency, this.type, this.contractualDescriptionUrl, this.nonContractualDescriptionUrl, this.isHighlight, this.minPrice, this.maxPrice, this.scheduledEndTime, this.currentBidId, this.phase, this.auctionID, this.sku, this.lotNumber, this.lotAssay, this.biography, this.conditionalReportUrl, this.dynamicPhaseCount, this.startBidPrice, this.reservePrice, this.createdAt, this.updatedAt, this.deletedAt, this.assetEdition, this.currentBidData});

  Auctions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    editionId = json['editionId'];
    startTime = json['startTime'];
    endTime = json['endTime'];
    status = json['status'];
    highestBidder = json['highestBidder'];
    bidAmount = json['bidAmount'];
    currency = json['currency'];
    type = json['type'];
    contractualDescriptionUrl = json['contractualDescriptionUrl'];
    nonContractualDescriptionUrl = json['nonContractualDescriptionUrl'];
    isHighlight = json['isHighlight'];
    minPrice = json['minPrice'];
    maxPrice = json['maxPrice'];
    scheduledEndTime = json['scheduledEndTime'];
    currentBidId = json['currentBidId'];
    phase = json['phase'];
    auctionID = json['auctionID'];
    sku = json['sku'];
    lotNumber = json['lotNumber'];
    lotAssay = json['lotAssay'];
    biography = json['biography'];
    conditionalReportUrl = json['conditionalReportUrl'];
    dynamicPhaseCount = json['dynamicPhaseCount'];
    startBidPrice = json['startBidPrice'];
    reservePrice = json['reservePrice'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
    assetEdition = json['assetEdition'] != null ? new AssetEdition.fromJson(json['assetEdition']) : null;
    currentBidData = json['currentBidData'] != null ? new CurrentBidData.fromJson(json['currentBidData']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['editionId'] = this.editionId;
    data['startTime'] = this.startTime;
    data['endTime'] = this.endTime;
    data['status'] = this.status;
    data['highestBidder'] = this.highestBidder;
    data['bidAmount'] = this.bidAmount;
    data['currency'] = this.currency;
    data['type'] = this.type;
    data['contractualDescriptionUrl'] = this.contractualDescriptionUrl;
    data['nonContractualDescriptionUrl'] = this.nonContractualDescriptionUrl;
    data['isHighlight'] = this.isHighlight;
    data['minPrice'] = this.minPrice;
    data['maxPrice'] = this.maxPrice;
    data['scheduledEndTime'] = this.scheduledEndTime;
    data['currentBidId'] = this.currentBidId;
    data['phase'] = this.phase;
    data['auctionID'] = this.auctionID;
    data['sku'] = this.sku;
    data['lotNumber'] = this.lotNumber;
    data['lotAssay'] = this.lotAssay;
    data['biography'] = this.biography;
    data['conditionalReportUrl'] = this.conditionalReportUrl;
    data['dynamicPhaseCount'] = this.dynamicPhaseCount;
    data['startBidPrice'] = this.startBidPrice;
    data['reservePrice'] = this.reservePrice;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    if (this.assetEdition != null) {
      data['assetEdition'] = this.assetEdition!.toJson();
    }
    if (this.currentBidData != null) {
      data['currentBidData'] = this.currentBidData!.toJson();
    }
    return data;
  }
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
  String? listDate;
  String? createdAt;
  String? updatedAt;
  Null deletedAt;
  AssetsData? assetsData;
  AssetCreator? userAssetEdition;

  AssetEdition({this.id, this.assetId, this.isParent, this.edition, this.viewCount, this.forSell, this.ownerId, this.resellPrice, this.isResell, this.saleType, this.isBanner, this.isActive, this.isHomepageAsset, this.isFeaturedAsset, this.status, this.listDate, this.createdAt, this.updatedAt, this.deletedAt, this.assetsData, this.userAssetEdition});

  AssetEdition.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    assetId = json['assetId'];
    isParent = json['isParent'];
    edition = json['edition'];
    viewCount = json['viewCount'];
    forSell = json['forSell'];
    ownerId = json['ownerId'];
    resellPrice = json['resellPrice'];
    isResell = json['isResell'];
    saleType = json['saleType'];
    isBanner = json['isBanner'];
    isActive = json['isActive'];
    isHomepageAsset = json['isHomepageAsset'];
    isFeaturedAsset = json['isFeaturedAsset'];
    status = json['status'];
    listDate = json['listDate'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
    assetsData = json['assetsData'] != null ? new AssetsData.fromJson(json['assetsData']) : null;
    userAssetEdition = json['userAssetEdition'] != null ? new AssetCreator.fromJson(json['userAssetEdition']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['assetId'] = this.assetId;
    data['isParent'] = this.isParent;
    data['edition'] = this.edition;
    data['viewCount'] = this.viewCount;
    data['forSell'] = this.forSell;
    data['ownerId'] = this.ownerId;
    data['resellPrice'] = this.resellPrice;
    data['isResell'] = this.isResell;
    data['saleType'] = this.saleType;
    data['isBanner'] = this.isBanner;
    data['isActive'] = this.isActive;
    data['isHomepageAsset'] = this.isHomepageAsset;
    data['isFeaturedAsset'] = this.isFeaturedAsset;
    data['status'] = this.status;
    data['listDate'] = this.listDate;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    if (this.assetsData != null) {
      data['assetsData'] = this.assetsData!.toJson();
    }
    if (this.userAssetEdition != null) {
      data['userAssetEdition'] = this.userAssetEdition!.toJson();
    }
    return data;
  }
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
  Null collectionId;
  int? totalEditionCount;
  Null soldEditionCount;
  String? primarySalePrice;
  bool? isShowReservePrice;
  int? currencyId;
  int? creatorId;
  String? ipfsImageHash;
  Null attributes;
  String? year;
  String? refNo;
  String? refName;
  String? fourthLine;
  String? saleType;
  Null assetHeight;
  Null assetWidth;
  Null assetWeight;
  String? thumbnailURL;
  String? importType;
  bool? isDraft;
  Null buyType;
  String? createdAt;
  String? updatedAt;
  Null deletedAt;
  String? favoriteCount;
  SeoData? seoData;
  AssetCreator? assetCreator;
  CategoryData? categoryData;

  AssetsData({this.id, this.name, this.type, this.description, this.shortDescription, this.mainAssetUrl, this.mainAssetlpfsUrl, this.mainAssetType, this.royaltyPercentage, this.categoryId, this.collectionId, this.totalEditionCount, this.soldEditionCount, this.primarySalePrice, this.isShowReservePrice, this.currencyId, this.creatorId, this.ipfsImageHash, this.attributes, this.year, this.refNo, this.refName, this.fourthLine, this.saleType, this.assetHeight, this.assetWidth, this.assetWeight, this.thumbnailURL, this.importType, this.isDraft, this.buyType, this.createdAt, this.updatedAt, this.deletedAt, this.favoriteCount, this.seoData, this.assetCreator, this.categoryData});

  AssetsData.fromJson(Map<String, dynamic> json) {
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
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
    favoriteCount = json['favoriteCount'];
    seoData = json['seoData'] != null ? new SeoData.fromJson(json['seoData']) : null;
    assetCreator = json['assetCreator'] != null ? new AssetCreator.fromJson(json['assetCreator']) : null;
    categoryData = json['categoryData'] != null ? new CategoryData.fromJson(json['categoryData']) : null;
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
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    data['favoriteCount'] = this.favoriteCount;
    if (this.seoData != null) {
      data['seoData'] = this.seoData!.toJson();
    }
    if (this.assetCreator != null) {
      data['assetCreator'] = this.assetCreator!.toJson();
    }
    if (this.categoryData != null) {
      data['categoryData'] = this.categoryData!.toJson();
    }
    return data;
  }
}

class SeoData {
  int? id;
  String? title;
  String? metaData;
  String? description;
  String? routePath;
  String? keyWords;

  SeoData({this.id, this.title, this.metaData, this.description, this.routePath, this.keyWords});

  SeoData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    metaData = json['metaData'];
    description = json['description'];
    routePath = json['routePath'];
    keyWords = json['keyWords'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['metaData'] = this.metaData;
    data['description'] = this.description;
    data['routePath'] = this.routePath;
    data['keyWords'] = this.keyWords;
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
  Null countryCode;
  String? role;
  String? loginType;
  String? profilePicUrl;
  Null walletAddress;
  bool? emailVerified;
  bool? isBlocked;
  bool? isWhitelisted;
  Null description;
  Null socialLinks;
  Null bannerImage;
  bool? isActive;
  bool? is2Fa;
  bool? isScan;
  String? secretKey;
  String? kycStatus;
  Null maxBidAmount;
  String? createdAt;
  String? updatedAt;
  Null deletedAt;

  AssetCreator({this.id, this.firstName, this.lastName, this.userName, this.email, this.phone, this.countryCode, this.role, this.loginType, this.profilePicUrl, this.walletAddress, this.emailVerified, this.isBlocked, this.isWhitelisted, this.description, this.socialLinks, this.bannerImage, this.isActive, this.is2Fa, this.isScan, this.secretKey, this.kycStatus, this.maxBidAmount, this.createdAt, this.updatedAt, this.deletedAt});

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
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    return data;
  }
}

class CategoryData {
  int? id;
  String? name;
  Null description;
  String? slug;
  Null imageUrl;
  Null bannerImageUrl;
  String? type;

  CategoryData({this.id, this.name, this.description, this.slug, this.imageUrl, this.bannerImageUrl, this.type});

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

class CurrentBidData {
  String? id;
  String? bidType;
  String? bidAmount;
  String? upperLimit;
  bool? isActive;
  String? auctionId;
  String? userId;
  String? createdAt;
  String? updatedAt;

  CurrentBidData({this.id, this.bidType, this.bidAmount, this.upperLimit, this.isActive, this.auctionId, this.userId, this.createdAt, this.updatedAt});

  CurrentBidData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    bidType = json['bidType'];
    bidAmount = json['bidAmount'];
    upperLimit = json['upperLimit'];
    isActive = json['isActive'];
    auctionId = json['auctionId'];
    userId = json['userId'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['bidType'] = this.bidType;
    data['bidAmount'] = this.bidAmount;
    data['upperLimit'] = this.upperLimit;
    data['isActive'] = this.isActive;
    data['auctionId'] = this.auctionId;
    data['userId'] = this.userId;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
