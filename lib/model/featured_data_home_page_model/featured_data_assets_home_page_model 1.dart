// To parse this JSON data, do
//
//     final featuredDataAssetsHomePageModel = featuredDataAssetsHomePageModelFromJson(jsonString);

import 'dart:convert';

FeaturedDataAssetsHomePageModel featuredDataAssetsHomePageModelFromJson(String str) => FeaturedDataAssetsHomePageModel.fromJson(json.decode(str));

String featuredDataAssetsHomePageModelToJson(FeaturedDataAssetsHomePageModel data) => json.encode(data.toJson());

class FeaturedDataAssetsHomePageModel {
    String? message;
    Data? data;

    FeaturedDataAssetsHomePageModel({
         this.message,
         this.data,
    });

    factory FeaturedDataAssetsHomePageModel.fromJson(Map<String, dynamic> json) => FeaturedDataAssetsHomePageModel(
        message: json["message"],
        data: json["data"] == null ? null :  Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    PageMeta? pageMeta;
    List<HighlightAssetList>? highlightAssetList;

    Data({
         this.pageMeta,
         this.highlightAssetList,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: PageMeta.fromJson(json["pageMeta"]),
        highlightAssetList: json["highlightAssetList"] == null
            ? []
            : List<HighlightAssetList>.from(json["highlightAssetList"].map((x) => HighlightAssetList.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "highlightAssetList": highlightAssetList == null ? [] :  List<dynamic>.from(highlightAssetList!.map((x) => x.toJson())),
    };
}

class HighlightAssetList {
    String? id;
    String? name;
    Type? type;
    String? description;
    String? shortDescription;
    String? mainAssetUrl;
    String? mainAssetlpfsUrl;
    MainAssetType? mainAssetType;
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
    SaleType? saleType;
    dynamic assetHeight;
    dynamic assetWidth;
    dynamic assetWeight;
    String? thumbnailUrl;
    ImportType? importType;
    bool? isDraft;
    BuyType? buyType;
    dynamic complication;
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
    dynamic salesDescription;
    dynamic shippingDescription;
    bool? bonded;
    String? bondId;
    dynamic importPermitId;
    String? imageAltTag;
    DateTime? createdAt;
    DateTime? updatedAt;
    dynamic deletedAt;
    AssetCreator? assetCreator;
    CategoryData? categoryData;

    HighlightAssetList({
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
         this.categoryData,
    });

    factory HighlightAssetList.fromJson(Map<String, dynamic> json) => HighlightAssetList(
        id: json["id"],
        name: json["name"],
        type: typeValues.map[json["type"]]!,
        description: json["description"],
        shortDescription: json["shortDescription"],
        mainAssetUrl: json["mainAssetUrl"],
        mainAssetlpfsUrl: json["mainAssetlpfsUrl"],
        mainAssetType: mainAssetTypeValues.map[json["mainAssetType"]]!,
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
        saleType: saleTypeValues.map[json["saleType"]]!,
        assetHeight: json["assetHeight"],
        assetWidth: json["assetWidth"],
        assetWeight: json["assetWeight"],
        thumbnailUrl: json["thumbnailURL"],
        importType: importTypeValues.map[json["importType"]]!,
        isDraft: json["isDraft"],
        buyType: buyTypeValues.map[json["buyType"]]!,
        complication: json["complication"],
        lotNumber: json["lotNumber"],
        sku: json["sku"],
        lotAssay: json["lotAssay"],
        biography: json["biography"],
        conditionalReportUrl: json["conditionalReportUrl"],
        sold: json["sold"],
        consignorId: json["consignorId"],
        listingOrder: json["listingOrder"],
        visitCount: json["visitCount"],
        isHighlight: json["isHighlight"],
        servicingFee: json["servicingFee"],
        unsoldLotFee: json["unsoldLotFee"],
        estimationFee: json["estimationFee"],
        inventory: json["inventory"],
        salesDescription: json["salesDescription"],
        shippingDescription: json["shippingDescription"],
        bonded: json["bonded"],
        bondId: json["bondId"],
        importPermitId: json["importPermitId"],
        imageAltTag: json["imageAltTag"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
        assetCreator: json["assetCreator"] == null ? null : AssetCreator.fromJson(json["assetCreator"]),
        categoryData:  json["categoryData"] == null ? null : CategoryData.fromJson(json["categoryData"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "type": typeValues.reverse[type],
        "description": description,
        "shortDescription": shortDescription,
        "mainAssetUrl": mainAssetUrl,
        "mainAssetlpfsUrl": mainAssetlpfsUrl,
        "mainAssetType": mainAssetTypeValues.reverse[mainAssetType],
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
        "saleType": saleTypeValues.reverse[saleType],
        "assetHeight": assetHeight,
        "assetWidth": assetWidth,
        "assetWeight": assetWeight,
        "thumbnailURL": thumbnailUrl,
        "importType": importTypeValues.reverse[importType],
        "isDraft": isDraft,
        "buyType": buyTypeValues.reverse[buyType],
        "complication": complication,
        "lotNumber": lotNumber,
        "sku": sku,
        "lotAssay": lotAssay,
        "biography": biography,
        "conditionalReportUrl": conditionalReportUrl,
        "sold": sold,
        "consignorId": consignorId,
        "listingOrder": listingOrder,
        "visitCount": visitCount,
        "isHighlight": isHighlight,
        "servicingFee": servicingFee,
        "unsoldLotFee": unsoldLotFee,
        "estimationFee": estimationFee,
        "inventory": inventory,
        "salesDescription": salesDescription,
        "shippingDescription": shippingDescription,
        "bonded": bonded,
        "bondId": bondId,
        "importPermitId": importPermitId,
        "imageAltTag": imageAltTag,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
        "assetCreator": assetCreator?.toJson(),
        "categoryData": categoryData?.toJson(),
    };
}

class AssetCreator {
    String? id;
    FirstName? firstName;
    LastName? lastName;
    UserName? userName;
    Email? email;
    String? phone;
    dynamic? countryCode;
    Role? role;
    LoginType? loginType;
    ProfilePicUrl? profilePicUrl;
    dynamic? walletAddress;
    bool? emailVerified;
    bool? isBlocked;
    bool? isWhitelisted;
    dynamic description;
    dynamic socialLinks;
    dynamic bannerImage;
    bool? isActive;
    bool? is2Fa;
    bool? isScan;
    SecretKey? secretKey;
    KycStatus? kycStatus;
    dynamic maxBidAmount;
    dynamic type;
    dynamic sumSubDocLink;
    DateTime? createdAt;
    DateTime? updatedAt;
    dynamic deletedAt;

    AssetCreator({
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
         this.type,
         this.sumSubDocLink,
         this.createdAt,
         this.updatedAt,
         this.deletedAt,
    });

    factory AssetCreator.fromJson(Map<String, dynamic> json) => AssetCreator(
        id: json["id"],
        firstName: firstNameValues.map[json["firstName"]]!,
        lastName: lastNameValues.map[json["lastName"]]!,
        userName: userNameValues.map[json["userName"]]!,
        email: emailValues.map[json["email"]]!,
        phone: json["phone"],
        countryCode: json["countryCode"],
        role: roleValues.map[json["role"]]!,
        loginType: loginTypeValues.map[json["loginType"]]!,
        profilePicUrl: profilePicUrlValues.map[json["profilePicUrl"]]!,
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
        secretKey: secretKeyValues.map[json["secretKey"]]!,
        kycStatus: kycStatusValues.map[json["kycStatus"]]!,
        maxBidAmount: json["maxBidAmount"],
        type: json["type"],
        sumSubDocLink: json["sumSubDocLink"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "firstName": firstNameValues.reverse[firstName],
        "lastName": lastNameValues.reverse[lastName],
        "userName": userNameValues.reverse[userName],
        "email": emailValues.reverse[email],
        "phone": phone,
        "countryCode": countryCode,
        "role": roleValues.reverse[role],
        "loginType": loginTypeValues.reverse[loginType],
        "profilePicUrl": profilePicUrlValues.reverse[profilePicUrl],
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
        "secretKey": secretKeyValues.reverse[secretKey],
        "kycStatus": kycStatusValues.reverse[kycStatus],
        "maxBidAmount": maxBidAmount,
        "type": type,
        "sumSubDocLink": sumSubDocLink,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
    };
}

enum Email {
    INFO_SHAERYLDATATECH_COM
}

final emailValues = EnumValues({
    "info@shaeryldatatech.com": Email.INFO_SHAERYLDATATECH_COM
});

enum FirstName {
    SUPER
}

final firstNameValues = EnumValues({
    "Super": FirstName.SUPER
});

enum KycStatus {
    PENDING
}

final kycStatusValues = EnumValues({
    "Pending": KycStatus.PENDING
});

enum LastName {
    ADMIN
}

final lastNameValues = EnumValues({
    "Admin": LastName.ADMIN
});

enum LoginType {
    NORMAL
}

final loginTypeValues = EnumValues({
    "NORMAL": LoginType.NORMAL
});

enum ProfilePicUrl {
    PROFILE_C87_F57_FF_19824873_BF3_D_0851_A08_C3_FE4_JPG
}

final profilePicUrlValues = EnumValues({
    "profile/c87f57ff-1982-4873-bf3d-0851a08c3fe4.jpg": ProfilePicUrl.PROFILE_C87_F57_FF_19824873_BF3_D_0851_A08_C3_FE4_JPG
});

enum Role {
    ADMIN
}

final roleValues = EnumValues({
    "admin": Role.ADMIN
});

enum SecretKey {
    K5_W_VU_0_F9_UFZ1_Z_8_Z3_BIN_O99_T_N_TV_Q
}

final secretKeyValues = EnumValues({
    "K5WVu:0F9ufz1z*(8!z3BinO99tN)TvQ": SecretKey.K5_W_VU_0_F9_UFZ1_Z_8_Z3_BIN_O99_T_N_TV_Q
});

enum UserName {
    SUPE
}

final userNameValues = EnumValues({
    "supe": UserName.SUPE
});

enum BuyType {
    BUY_NOW,
    PRIVATE_SELL
}

final buyTypeValues = EnumValues({
    "buy now": BuyType.BUY_NOW,
    "private sell": BuyType.PRIVATE_SELL
});

class CategoryData {
    int? id;
    Name? name;
    dynamic description;
    String? slug;
    dynamic imageUrl;
    dynamic bannerImageUrl;
    Type? type;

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
        name: nameValues.map[json["name"]]!,
        description: json["description"],
        slug: json["slug"],
        imageUrl: json["imageUrl"],
        bannerImageUrl: json["bannerImageUrl"],
        type: typeValues.map[json["type"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": nameValues.reverse[name],
        "description": description,
        "slug": slug,
        "imageUrl": imageUrl,
        "bannerImageUrl": bannerImageUrl,
        "type": typeValues.reverse[type],
    };
}

enum Name {
    INDEPENDENTS,
    MODERN,
    POCKET_WATCHES
}

final nameValues = EnumValues({
    "Independents": Name.INDEPENDENTS,
    "Modern": Name.MODERN,
    "Pocket Watches": Name.POCKET_WATCHES
});

enum Type {
    BUY,
    MUSEUM
}

final typeValues = EnumValues({
    "buy": Type.BUY,
    "museum": Type.MUSEUM
});

enum ImportType {
    MANUALLY
}

final importTypeValues = EnumValues({
    "manually": ImportType.MANUALLY
});

enum MainAssetType {
    IMAGES
}

final mainAssetTypeValues = EnumValues({
    "images": MainAssetType.IMAGES
});

enum SaleType {
    FIXED
}

final saleTypeValues = EnumValues({
    "fixed": SaleType.FIXED
});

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
