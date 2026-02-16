class SubCategoriesModel {
  String? message;
  Data? data;

  SubCategoriesModel({this.message, this.data});

  SubCategoriesModel.fromJson(Map<String, dynamic> json) {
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
  List<SubCategoryList>? subCategoryList;

  Data({this.pageMeta, this.subCategoryList});

  Data.fromJson(Map<String, dynamic> json) {
    pageMeta = json['pageMeta'] != null ? new PageMeta.fromJson(json['pageMeta']) : null;
    if (json['subCategoryList'] != null) {
      subCategoryList = <SubCategoryList>[];
      json['subCategoryList'].forEach((v) {
        subCategoryList!.add(new SubCategoryList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.pageMeta != null) {
      data['pageMeta'] = this.pageMeta!.toJson();
    }
    if (this.subCategoryList != null) {
      data['subCategoryList'] = this.subCategoryList!.map((v) => v.toJson()).toList();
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

class SubCategoryList {
  int? id;
  String? name;
  String? assetCount;
  String? imageUrl;
  String? bannerImageUrl;
  String? createdAt;
  String? updatedAt;

  SubCategoryList({this.id, this.name, this.assetCount, this.imageUrl, this.bannerImageUrl, this.createdAt, this.updatedAt});

  SubCategoryList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    assetCount = json['assetCount'];
    imageUrl = json['imageUrl'];
    bannerImageUrl = json['bannerImageUrl'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['assetCount'] = this.assetCount;
    data['imageUrl'] = this.imageUrl;
    data['bannerImageUrl'] = this.bannerImageUrl;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
