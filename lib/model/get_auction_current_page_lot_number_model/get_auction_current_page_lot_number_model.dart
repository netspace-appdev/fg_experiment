class GetAuctionCurrentPageLotNumberModel {
  String? message;
  Data? data;

  GetAuctionCurrentPageLotNumberModel({this.message, this.data});

  GetAuctionCurrentPageLotNumberModel.fromJson(Map<String, dynamic> json) {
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

  Data({this.pageMeta});

  Data.fromJson(Map<String, dynamic> json) {
    pageMeta = json['pageMeta'] != null ? new PageMeta.fromJson(json['pageMeta']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.pageMeta != null) {
      data['pageMeta'] = this.pageMeta!.toJson();
    }
    return data;
  }
}

class PageMeta {
  bool? next;
  bool? previous;
  int? position;

  PageMeta({this.next, this.previous, this.position});

  PageMeta.fromJson(Map<String, dynamic> json) {
    next = json['next'];
    previous = json['previous'];
    position = json['position'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['next'] = this.next;
    data['previous'] = this.previous;
    data['position'] = this.position;
    return data;
  }
}
