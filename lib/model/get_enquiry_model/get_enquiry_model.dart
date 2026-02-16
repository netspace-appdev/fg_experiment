import 'dart:convert';

GetEnquiryModel getEnquiryModelFromJson(String str) => GetEnquiryModel.fromJson(json.decode(str));

String getEnquiryModelToJson(GetEnquiryModel data) => json.encode(data.toJson());

class GetEnquiryModel {
  String? message;
  Data? data;

  GetEnquiryModel({
    this.message,
    this.data,
  });

  factory GetEnquiryModel.fromJson(Map<String, dynamic> json) => GetEnquiryModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  DataValues? dataValues;
  DataValues? previousDataValues;
  int? uniqno;
  List<dynamic>? changed;
  Options? options;
  bool? isNewRecord;
  User? user;
  List<Address>? address;

  Data({
    this.dataValues,
    this.previousDataValues,
    this.uniqno,
    this.changed,
    this.options,
    this.isNewRecord,
    this.user,
    this.address,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        dataValues: json["dataValues"] == null ? null : DataValues.fromJson(json["dataValues"]),
        previousDataValues: json["_previousDataValues"] == null ? null : DataValues.fromJson(json["_previousDataValues"]),
        uniqno: json["uniqno"],
        changed: json["_changed"] == null ? [] : List<dynamic>.from(json["_changed"]!.map((x) => x)),
        options: json["_options"] == null ? null : Options.fromJson(json["_options"]),
        isNewRecord: json["isNewRecord"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        address: json["address"] == null ? [] : List<Address>.from(json["address"]!.map((x) => Address.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "dataValues": dataValues?.toJson(),
        "_previousDataValues": previousDataValues?.toJson(),
        "uniqno": uniqno,
        "_changed": changed == null ? [] : List<dynamic>.from(changed!.map((x) => x)),
        "_options": options?.toJson(),
        "isNewRecord": isNewRecord,
        "user": user?.toJson(),
        "address": address == null ? [] : List<dynamic>.from(address!.map((x) => x.toJson())),
      };
}

class Address {
  int? id;
  String? userId;
  String? addressType;
  String? buildingName;
  String? addressLine2;
  String? country;

  Address({
    this.id,
    this.userId,
    this.addressType,
    this.buildingName,
    this.addressLine2,
    this.country,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json["id"],
        userId: json["userId"],
        addressType: json["addressType"],
        buildingName: json["buildingName"],
        addressLine2: json["addressLine2"],
        country: json["country"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "userId": userId,
        "addressType": addressType,
        "buildingName": buildingName,
        "addressLine2": addressLine2,
        "country": country,
      };
}

class DataValues {
  int? userId;
  int? assetId;
  int? id;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;

  DataValues({
    this.userId,
    this.assetId,
    this.id,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory DataValues.fromJson(Map<String, dynamic> json) => DataValues(
        userId: json["userId"],
        assetId: json["assetId"],
        id: json["id"],
        status: json["status"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "assetId": assetId,
        "id": id,
        "status": status,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}

class Options {
  bool? isNewRecord;
  dynamic schema;
  String? schemaDelimiter;

  Options({
    this.isNewRecord,
    this.schema,
    this.schemaDelimiter,
  });

  factory Options.fromJson(Map<String, dynamic> json) => Options(
        isNewRecord: json["isNewRecord"],
        schema: json["_schema"],
        schemaDelimiter: json["_schemaDelimiter"],
      );

  Map<String, dynamic> toJson() => {
        "isNewRecord": isNewRecord,
        "_schema": schema,
        "_schemaDelimiter": schemaDelimiter,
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
  String? password;
  dynamic isActive;
  bool? is2Fa;
  bool? isScan;
  dynamic secretKey;
  String? kycStatus;
  String? maxBidAmount;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;
  List<Address>? addresses;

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
    this.password,
    this.isActive,
    this.is2Fa,
    this.isScan,
    this.secretKey,
    this.kycStatus,
    this.maxBidAmount,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.addresses,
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
        password: json["password"],
        isActive: json["isActive"],
        is2Fa: json["is2Fa"],
        isScan: json["isScan"],
        secretKey: json["secretKey"],
        kycStatus: json["kycStatus"],
        maxBidAmount: json["maxBidAmount"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
        addresses: json["addresses"] == null ? [] : List<Address>.from(json["addresses"]!.map((x) => Address.fromJson(x))),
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
        "password": password,
        "isActive": isActive,
        "is2Fa": is2Fa,
        "isScan": isScan,
        "secretKey": secretKey,
        "kycStatus": kycStatus,
        "maxBidAmount": maxBidAmount,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
        "addresses": addresses == null ? [] : List<dynamic>.from(addresses!.map((x) => x.toJson())),
      };
}
