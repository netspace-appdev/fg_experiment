class EventsDetailsModel {
  String? message;
  Data? data;

  EventsDetailsModel({this.message, this.data});

  EventsDetailsModel.fromJson(Map<String, dynamic> json) {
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
  int? id;
  String? title;
  String? hostname;
  String? image;
  String? startDate;
  String? endDate;
  String? description;
  String? location;
  String? rsvpUrl;
  String? footerNote;
  String? additionalInfo;
  String? prize;
  int? totalTickets;
  int? availableTickets;
  String? createdAt;
  String? updatedAt;
  Null deletedAt;

  Data({this.id, this.title, this.hostname, this.image, this.startDate, this.endDate, this.description, this.location, this.rsvpUrl, this.footerNote, this.additionalInfo, this.prize, this.totalTickets, this.availableTickets, this.createdAt, this.updatedAt, this.deletedAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    hostname = json['hostname'];
    image = json['image'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    description = json['description'];
    location = json['location'];
    rsvpUrl = json['rsvpUrl'];
    footerNote = json['footerNote'];
    additionalInfo = json['additionalInfo'];
    prize = json['prize'];
    totalTickets = json['totalTickets'];
    availableTickets = json['availableTickets'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['hostname'] = this.hostname;
    data['image'] = this.image;
    data['startDate'] = this.startDate;
    data['endDate'] = this.endDate;
    data['description'] = this.description;
    data['location'] = this.location;
    data['rsvpUrl'] = this.rsvpUrl;
    data['footerNote'] = this.footerNote;
    data['additionalInfo'] = this.additionalInfo;
    data['prize'] = this.prize;
    data['totalTickets'] = this.totalTickets;
    data['availableTickets'] = this.availableTickets;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    return data;
  }
}
