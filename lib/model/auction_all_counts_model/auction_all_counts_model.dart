class AuctionAllCountsModel {
  String? message;
  Data? data;

  AuctionAllCountsModel({this.message, this.data});

  AuctionAllCountsModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? pastCount;
  int? liveCount;
  int? upcomingCount;

  Data({this.pastCount, this.liveCount, this.upcomingCount});

  Data.fromJson(Map<String, dynamic> json) {
    pastCount = json['pastCount'] ?? '';
    liveCount = json['liveCount'] ?? '';
    upcomingCount = json['upcomingCount'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['pastCount'] = this.pastCount;
    data['liveCount'] = this.liveCount;
    data['upcomingCount'] = this.upcomingCount;
    return data;
  }
}
