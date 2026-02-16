class AuctionModel {
  String? message;
  List<Data>? data;

  AuctionModel({this.message, this.data});

  // AuctionModel.fromJson(Map<String, dynamic> json) {
  //   message = json['message'];
  //   if (json['data'] != null) {
  //     data = <Data>[];
  //     json['data'].forEach((v) {
  //       data!.add(new Data.fromJson(v));
  //     });
  //   }
  // }
  AuctionModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });

      // Sort the data list after parsing
      sortDataList();
    }
  }
  bool isNumeric(String? str) {
    if (str == null) {
      return false;
    }
    return int.tryParse(str) != null;
  }

  // Sorting function to ensure integers appear before strings
  // void sortDataList() {
  //   data?.sort((a, b) {
  //     bool aIsNumeric = isNumeric(a.lotNumber);
  //     bool bIsNumeric = isNumeric(b.lotNumber);
  //
  //     // If both are numeric, sort numerically
  //     if (aIsNumeric && bIsNumeric) {
  //       return int.parse(a.lotNumber!).compareTo(int.parse(b.lotNumber!));
  //     }
  //
  //     // If only `a` is numeric, it should come before `b`
  //     if (aIsNumeric) return -1;
  //
  //     // If only `b` is numeric, it should come before `a`
  //     if (bIsNumeric) return 1;
  //
  //     // If both are alphabetic, sort lexicographically
  //     return a.lotNumber!.compareTo(b.lotNumber!);
  //   });
  // }

  void sortDataList() {
    data?.sort((a, b) {
      bool aIsNumeric = isNumeric(a.lotNumber);
      bool bIsNumeric = isNumeric(b.lotNumber);

      // If both are alphabetic, sort lexicographically
      if (!aIsNumeric && !bIsNumeric) {
        return a.lotNumber!.compareTo(b.lotNumber!);
      }

      // If only `a` is alphabetic, it should come before `b`
      if (!aIsNumeric) return -1;

      // If only `b` is alphabetic, it should come before `a`
      if (!bIsNumeric) return 1;

      // If both are numeric, sort numerically
      return int.parse(a.lotNumber!).compareTo(int.parse(b.lotNumber!));
    });
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

String cleanValue(String value) {
  // Remove leading and trailing spaces, then replace multiple spaces with a single space
  return value.trim().replaceAll(RegExp(r'\s+'), ' ');
}

class Data {
  String? id;
  String? lotNumber;
  String? auctionID;
  AssetEdition? assetEdition;

  Data({this.id, this.lotNumber, this.auctionID, this.assetEdition});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    // lotNumber = json['lotNumber'];
    lotNumber = cleanValue(json['lotNumber'] ?? '');
    auctionID = json['auctionID'];
    assetEdition = json['assetEdition'] != null ? new AssetEdition.fromJson(json['assetEdition']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['lotNumber'] = this.lotNumber;
    data['auctionID'] = this.auctionID;
    if (this.assetEdition != null) {
      data['assetEdition'] = this.assetEdition!.toJson();
    }
    return data;
  }
}

class AssetEdition {
  int? id;
  String? assetId;
  AssetsData? assetsData;

  AssetEdition({this.id, this.assetId, this.assetsData});

  AssetEdition.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    assetId = json['assetId'];
    assetsData = json['assetsData'] != null ? new AssetsData.fromJson(json['assetsData']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['assetId'] = this.assetId;
    if (this.assetsData != null) {
      data['assetsData'] = this.assetsData!.toJson();
    }
    return data;
  }
}

class AssetsData {
  String? id;
  SeoData? seoData;

  AssetsData({this.id, this.seoData});

  AssetsData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    seoData = json['seoData'] != null ? new SeoData.fromJson(json['seoData']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    if (this.seoData != null) {
      data['seoData'] = this.seoData!.toJson();
    }
    return data;
  }
}

class SeoData {
  int? id;
  String? routePath;

  SeoData({this.id, this.routePath});

  SeoData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    routePath = json['routePath'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['routePath'] = this.routePath;
    return data;
  }
}
