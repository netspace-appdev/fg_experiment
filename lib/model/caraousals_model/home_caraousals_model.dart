// import 'dart:convert';

// HomeCaraousalsModel homeCaraousalsModelFromJson(String str) => HomeCaraousalsModel.fromJson(json.decode(str));

// String homeCaraousalsModelToJson(HomeCaraousalsModel data) => json.encode(data.toJson());

// class HomeCaraousalsModel {
//     String? message;
//     List<Datum>? data;

//     HomeCaraousalsModel({
//          this.message,
//          this.data,
//     });

//    factory HomeCaraousalsModel.fromJson(Map<String, dynamic> json) =>
//       HomeCaraousalsModel(
//         message: json["message"],
//         data: json["data"] == null
//             ? null
//             : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "message": message,
//         "data": data == null
//             ? []
//             : List<dynamic>.from(data!.map((x) => x.toJson())),
//       };
// }

// class Datum {
//     int id;
//     String type;
//     String datumFor;
//     String auctionRegistrationUrl;
//     dynamic redirectionUrl;
//     String imageUrl;
//     String? imageUrl1;
//     dynamic auctionStartDate;
//     String? heading;
//     String? text;
//     dynamic auctionEndDate;
//     int caraousalOrder;
//     String? buttonText;
//     DateTime createdAt;
//     DateTime updatedAt;

//     Datum({
//         required this.id,
//         required this.type,
//         required this.datumFor,
//         required this.auctionRegistrationUrl,
//         required this.redirectionUrl,
//         required this.imageUrl,
//         required this.imageUrl1,
//         required this.auctionStartDate,
//         required this.heading,
//         required this.text,
//         required this.auctionEndDate,
//         required this.caraousalOrder,
//         required this.buttonText,
//         required this.createdAt,
//         required this.updatedAt,
//     });

//     factory Datum.fromJson(Map<String, dynamic> json) => Datum(
//         id: json["id"],
//         type: json["type"],
//         datumFor: json["for"],
//         auctionRegistrationUrl: json["auctionRegistrationUrl"],
//         redirectionUrl: json["redirectionUrl"],
//         imageUrl: json["imageUrl"],
//         imageUrl1: json["imageUrl1"],
//         auctionStartDate: json["auctionStartDate"],
//         heading: json["heading"],
//         text: json["text"],
//         auctionEndDate: json["auctionEndDate"],
//         caraousalOrder: json["caraousalOrder"],
//         buttonText: json["buttonText"],
//         createdAt: DateTime.parse(json["createdAt"]),
//         updatedAt: DateTime.parse(json["updatedAt"]),
//     );

//     Map<String, dynamic> toJson() => {
//         "id": id,
//         "type": type,
//         "for": datumFor,
//         "auctionRegistrationUrl": auctionRegistrationUrl,
//         "redirectionUrl": redirectionUrl,
//         "imageUrl": imageUrl,
//         "imageUrl1": imageUrl1,
//         "auctionStartDate": auctionStartDate,
//         "heading": heading,
//         "text": text,
//         "auctionEndDate": auctionEndDate,
//         "caraousalOrder": caraousalOrder,
//         "buttonText": buttonText,
//         "createdAt": createdAt.toIso8601String(),
//         "updatedAt": updatedAt.toIso8601String(),
//     };
// }
import 'dart:convert';

HomeCaraousalsModel homeCaraousalsModelFromJson(String str) => 
    HomeCaraousalsModel.fromJson(json.decode(str));

String homeCaraousalsModelToJson(HomeCaraousalsModel data) => 
    json.encode(data.toJson());

class HomeCaraousalsModel {
    final String? message;
    final List<Datum>? data;

    HomeCaraousalsModel({
        this.message,
        this.data,
    });

    factory HomeCaraousalsModel.fromJson(Map<String, dynamic> json) => 
        HomeCaraousalsModel(
            message: json["message"] as String?,
            data: json["data"] == null 
                ? null 
                : List<Datum>.from(
                    (json["data"] as List).map((x) => Datum.fromJson(x as Map<String, dynamic>))
                  ),
        );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null 
            ? [] 
            : List<dynamic>.from(data!.map((x) => x.toJson())),
    };
}

class Datum {
    final int id;
    final String type;
    final String datumFor;
    final String auctionRegistrationUrl;
    final dynamic redirectionUrl;
    final String imageUrl;
    final String? imageUrl1;
    final dynamic auctionStartDate;
    final String? heading;
    final String? text;
    final dynamic auctionEndDate;
    final int caraousalOrder;
    final String? buttonText;
    final DateTime createdAt;
    final DateTime updatedAt;

    Datum({
        required this.id,
        required this.type,
        required this.datumFor,
        required this.auctionRegistrationUrl,
        required this.redirectionUrl,
        required this.imageUrl,
        this.imageUrl1,
        this.auctionStartDate,
        this.heading,
        this.text,
        this.auctionEndDate,
        required this.caraousalOrder,
        this.buttonText,
        required this.createdAt,
        required this.updatedAt,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"] as int,
        type: json["type"] as String,
        datumFor: json["for"] as String,
        auctionRegistrationUrl: json["auctionRegistrationUrl"] as String,
        redirectionUrl: json["redirectionUrl"],
        imageUrl: json["imageUrl"] as String,
        imageUrl1: json["imageUrl1"] as String?,
        auctionStartDate: json["auctionStartDate"],
        heading: json["heading"] as String?,
        text: json["text"] as String?,
        auctionEndDate: json["auctionEndDate"],
        caraousalOrder: json["caraousalOrder"] as int,
        buttonText: json["buttonText"] as String?,
        createdAt: DateTime.parse(json["createdAt"] as String),
        updatedAt: DateTime.parse(json["updatedAt"] as String),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "for": datumFor,
        "auctionRegistrationUrl": auctionRegistrationUrl,
        "redirectionUrl": redirectionUrl,
        "imageUrl": imageUrl,
        "imageUrl1": imageUrl1,
        "auctionStartDate": auctionStartDate,
        "heading": heading,
        "text": text,
        "auctionEndDate": auctionEndDate,
        "caraousalOrder": caraousalOrder,
        "buttonText": buttonText,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
    };
}