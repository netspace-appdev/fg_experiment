import 'dart:convert';

FaqQuestionAnswersModel faqQuestionAnswersModelFromJson(String str) => FaqQuestionAnswersModel.fromJson(json.decode(str));

String faqQuestionAnswersModelToJson(FaqQuestionAnswersModel data) => json.encode(data.toJson());

class FaqQuestionAnswersModel {
  String? message;
  Data? data;

  FaqQuestionAnswersModel({
    this.message,
    this.data,
  });

  factory FaqQuestionAnswersModel.fromJson(Map<String, dynamic> json) => FaqQuestionAnswersModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  int? count;
  List<Row>? rows;

  Data({
    this.count,
    this.rows,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        count: json["count"],
        rows: json["rows"] == null ? [] : List<Row>.from(json["rows"]!.map((x) => Row.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "count": count,
        "rows": rows == null ? [] : List<dynamic>.from(rows!.map((x) => x.toJson())),
      };
}

class Row {
  int? id;
  String? question;
  String? answer;
  String? type;
  DateTime? createdAt;
  DateTime? updatedAt;

  Row({
    this.id,
    this.question,
    this.answer,
    this.type,
    this.createdAt,
    this.updatedAt,
  });

  factory Row.fromJson(Map<String, dynamic> json) => Row(
        id: json["id"],
        question: json["question"],
        answer: json["answer"],
        type: json["type"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "question": question,
        "answer": answer,
        "type": type,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}
