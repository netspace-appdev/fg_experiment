class PostEnquiryModel {
  final String? message;
  final EnquiryData? data;

  PostEnquiryModel({
    this.message,
    this.data,
  });

  factory PostEnquiryModel.fromJson(Map<String, dynamic> json) {
    return PostEnquiryModel(
      message: json["message"],
      data: json["data"] != null ? EnquiryData.fromJson(json["data"]) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "message": message,
      "data": data?.toJson(),
    };
  }
}

class EnquiryData {
  final DataValues? dataValues;
  final DataValues? previousDataValues;
  final int? uniqno;
  final bool? isNewRecord;
  final User? user;

  EnquiryData({
    this.dataValues,
    this.previousDataValues,
    this.uniqno,
    this.isNewRecord,
    this.user,
  });

  factory EnquiryData.fromJson(Map<String, dynamic> json) {
    return EnquiryData(
      dataValues: json["dataValues"] != null
          ? DataValues.fromJson(json["dataValues"])
          : null,
      previousDataValues: json["_previousDataValues"] != null
          ? DataValues.fromJson(json["_previousDataValues"])
          : null,
      uniqno: json["uniqno"],
      isNewRecord: json["isNewRecord"],
      user: json["user"] != null ? User.fromJson(json["user"]) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "dataValues": dataValues?.toJson(),
      "_previousDataValues": previousDataValues?.toJson(),
      "uniqno": uniqno,
      "isNewRecord": isNewRecord,
      "user": user?.toJson(),
    };
  }
}

class DataValues {
  final int? id;
  final String? status;
  final String? assetName;
  final String? price;
  final String? userName;
  final String? name;
  final String? description;
  final int? userId;
  final int? assetId;
  final String? updatedAt;
  final String? createdAt;
  final String? sku;

  DataValues({
    this.id,
    this.status,
    this.assetName,
    this.price,
    this.userName,
    this.name,
    this.description,
    this.userId,
    this.assetId,
    this.updatedAt,
    this.createdAt,
    this.sku,
  });

  factory DataValues.fromJson(Map<String, dynamic> json) {
    return DataValues(
      id: json["id"],
      status: json["status"],
      assetName: json["assetName"],
      price: json["price"],
      userName: json["userName"],
      name: json["name"],
      description: json["description"],
      userId: json["userId"],
      assetId: json["assetId"],
      updatedAt: json["updatedAt"],
      createdAt: json["createdAt"],
      sku: json["sku"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "status": status,
      "assetName": assetName,
      "price": price,
      "userName": userName,
      "name": name,
      "description": description,
      "userId": userId,
      "assetId": assetId,
      "updatedAt": updatedAt,
      "createdAt": createdAt,
      "sku": sku,
    };
  }
}

class User {
  final String? id;
  final String? firstName;
  final String? lastName;

  User({
    this.id,
    this.firstName,
    this.lastName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json["id"],
      firstName: json["firstName"],
      lastName: json["lastName"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "firstName": firstName,
      "lastName": lastName,
    };
  }
}
