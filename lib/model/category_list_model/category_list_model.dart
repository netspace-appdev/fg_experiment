import 'dart:convert';

CategoryListModel categoryListModelFromJson(String str) => CategoryListModel.fromJson(json.decode(str));

String categoryListModelToJson(CategoryListModel data) => json.encode(data.toJson());

class CategoryListModel {
  String? message;
  Data? data;

  CategoryListModel({
    this.message,
    this.data,
  });

  factory CategoryListModel.fromJson(Map<String, dynamic> json) => CategoryListModel(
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
  List<CategoryList>? categoryList;

  Data({
    this.pageMeta,
    this.categoryList,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: json["pageMeta"] == null ? null : PageMeta.fromJson(json["pageMeta"]),
        categoryList: json["categoryList"] == null ? [] : List<CategoryList>.from(json["categoryList"]!.map((x) => CategoryList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "categoryList": categoryList == null ? [] : List<dynamic>.from(categoryList!.map((x) => x.toJson())),
      };
}

class CategoryList {
  int? id;
  String? name;
  String? slug;
  dynamic bannerImageUrl;
  dynamic imageUrl;
  dynamic description;
  bool? isActive;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? type;
  String? assetCount;
  List<dynamic>? subCategories;

  CategoryList({
    this.id,
    this.name,
    this.slug,
    this.bannerImageUrl,
    this.imageUrl,
    this.description,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.type,
    this.assetCount,
    this.subCategories,
  });

  factory CategoryList.fromJson(Map<String, dynamic> json) => CategoryList(
        id: json["id"],
        name: json["name"],
        slug: json["slug"],
        bannerImageUrl: json["bannerImageUrl"],
        imageUrl: json["imageUrl"],
        description: json["description"],
        isActive: json["isActive"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        type: json["type"],
        assetCount: json["assetCount"],
        subCategories: json["subCategories"] == null ? [] : List<dynamic>.from(json["subCategories"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "slug": slug,
        "bannerImageUrl": bannerImageUrl,
        "imageUrl": imageUrl,
        "description": description,
        "isActive": isActive,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "type": type,
        "assetCount": assetCount,
        "subCategories": subCategories == null ? [] : List<dynamic>.from(subCategories!.map((x) => x)),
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
