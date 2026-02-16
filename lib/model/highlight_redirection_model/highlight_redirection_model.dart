import 'dart:convert';

HighlightRedirectionModel highlightRedirectionFromJson(String str) => HighlightRedirectionModel.fromJson(json.decode(str));

String highlightRedirectionToJson(HighlightRedirectionModel data) => json.encode(data.toJson());

class HighlightRedirectionModel {
    String? message;
    Data? data;

    HighlightRedirectionModel({
        this.message,
        this.data,
    });

    factory HighlightRedirectionModel.fromJson(Map<String, dynamic> json) => HighlightRedirectionModel(
        message: json["message"],
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    String? config;
    String? value;
    dynamic data;

    Data({
        this.config,
        this.value,
        this.data,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        config: json["config"],
        value: json["value"],
        data: json["data"],
    );

    Map<String, dynamic> toJson() => {
        "config": config,
        "value": value,
        "data": data,
    };
}
