import 'dart:convert';

EventsListModel eventsListModelFromJson(String str) => EventsListModel.fromJson(json.decode(str));

String eventsListModelToJson(EventsListModel data) => json.encode(data.toJson());

class EventsListModel {
  String? message;
  Data? data;

  EventsListModel({
    this.message,
    this.data,
  });

  factory EventsListModel.fromJson(Map<String, dynamic> json) => EventsListModel(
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
  List<ListElement>? list;

  Data({
    this.pageMeta,
    this.list,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pageMeta: json["pageMeta"] == null ? null : PageMeta.fromJson(json["pageMeta"]),
        list: json["list"] == null ? [] : List<ListElement>.from(json["list"]!.map((x) => ListElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "pageMeta": pageMeta?.toJson(),
        "list": list == null ? [] : List<dynamic>.from(list!.map((x) => x.toJson())),
      };
}

class ListElement {
  int? id;
  String? title;
  String? hostname;
  String? image;
  DateTime? startDate;
  DateTime? endDate;
  String? description;
  String? location;
  String? rsvpUrl;
  String? footerNote;
  String? additionalInfo;
  String? prize;
  int? totalTickets;
  int? availableTickets;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;
  String? type;

  ListElement({
    this.id,
    this.title,
    this.hostname,
    this.image,
    this.startDate,
    this.endDate,
    this.description,
    this.location,
    this.rsvpUrl,
    this.footerNote,
    this.additionalInfo,
    this.prize,
    this.totalTickets,
    this.availableTickets,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.type,
  });

  factory ListElement.fromJson(Map<String, dynamic> json) => ListElement(
        id: json["id"],
        title: json["title"],
        hostname: json["hostname"],
        image: json["image"],
        startDate: json["startDate"] == null ? null : DateTime.parse(json["startDate"]),
        endDate: json["endDate"] == null ? null : DateTime.parse(json["endDate"]),
        description: json["description"],
        location: json["location"],
        rsvpUrl: json["rsvpUrl"],
        footerNote: json["footerNote"],
        additionalInfo: json["additionalInfo"],
        prize: json["prize"],
        totalTickets: json["totalTickets"],
        availableTickets: json["availableTickets"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        deletedAt: json["deletedAt"],
        type: json["type"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "hostname": hostname,
        "image": image,
        "startDate": startDate?.toIso8601String(),
        "endDate": endDate?.toIso8601String(),
        "description": description,
        "location": location,
        "rsvpUrl": rsvpUrl,
        "footerNote": footerNote,
        "additionalInfo": additionalInfo,
        "prize": prize,
        "totalTickets": totalTickets,
        "availableTickets": availableTickets,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "deletedAt": deletedAt,
        "type": type,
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
