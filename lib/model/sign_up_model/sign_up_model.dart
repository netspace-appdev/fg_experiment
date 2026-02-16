class SignUpModel {
  String? message;
  Data? data;

  SignUpModel({this.message, this.data});

  SignUpModel.fromJson(Map<String, dynamic> json) {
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
  String? id;
  String? firstName;
  String? lastName;
  String? userName;
  String? email;
  String? countryCode;
  String? phone;
  String? role;
  String? loginType;
  Null walletAddress;
  String? profilePicUrl;
  String? kycStatus;
  bool? isBlocked;
  bool? isWhitelisted;
  String? accessToken;
  String? refreshToken;

  Data({this.id, this.firstName, this.lastName, this.userName, this.email, this.countryCode, this.phone, this.role, this.loginType, this.walletAddress, this.profilePicUrl, this.kycStatus, this.isBlocked, this.isWhitelisted, this.accessToken, this.refreshToken});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    userName = json['userName'];
    email = json['email'];
    countryCode = json['countryCode'];
    phone = json['phone'];
    role = json['role'];
    loginType = json['loginType'];
    walletAddress = json['walletAddress'];
    profilePicUrl = json['profilePicUrl'];
    kycStatus = json['kycStatus'];
    isBlocked = json['isBlocked'];
    isWhitelisted = json['isWhitelisted'];
    accessToken = json['accessToken'];
    refreshToken = json['refreshToken'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['userName'] = this.userName;
    data['email'] = this.email;
    data['countryCode'] = this.countryCode;
    data['phone'] = this.phone;
    data['role'] = this.role;
    data['loginType'] = this.loginType;
    data['walletAddress'] = this.walletAddress;
    data['profilePicUrl'] = this.profilePicUrl;
    data['kycStatus'] = this.kycStatus;
    data['isBlocked'] = this.isBlocked;
    data['isWhitelisted'] = this.isWhitelisted;
    data['accessToken'] = this.accessToken;
    data['refreshToken'] = this.refreshToken;
    return data;
  }
}
