class DashboardCountsModel {
  String? message;
  Data? data;

  DashboardCountsModel({this.message, this.data});

  DashboardCountsModel.fromJson(Map<String, dynamic> json) {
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
  int? fractionCount;
  int? liveAuctionCount;
  int? myVaultCount;
  int? myNftCount;
  int? safetyBoxCount;

  Data({this.fractionCount, this.liveAuctionCount, this.myVaultCount, this.myNftCount, this.safetyBoxCount});

  Data.fromJson(Map<String, dynamic> json) {
    fractionCount = json['fractionCount'];
    liveAuctionCount = json['liveAuctionCount'];
    myVaultCount = json['myVaultCount'];
    myNftCount = json['myNftCount'];
    safetyBoxCount = json['safetyBoxCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fractionCount'] = this.fractionCount;
    data['liveAuctionCount'] = this.liveAuctionCount;
    data['myVaultCount'] = this.myVaultCount;
    data['myNftCount'] = this.myNftCount;
    data['safetyBoxCount'] = this.safetyBoxCount;
    return data;
  }
}
