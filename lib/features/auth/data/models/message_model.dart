// To parse this JSON data, do
//
//     final messageModel = messageModelFromJson(jsonString);

import 'dart:convert';

MessageModel messageModelFromJson(String str) =>
    MessageModel.fromJson(json.decode(str) as Map<String, dynamic>);

String messageModelToJson(MessageModel data) => json.encode(data.toJson());

class MessageModel {

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        messageId: json["messageId"] as String?,
        message: json["message"] as String?,
        userId: json["userId"],
        token: json["token"],
        name: json["name"],
        address2: json["address2"],
      );
  MessageModel({
    this.messageId,
    this.message,
    this.userId,
    this.token,
    this.name,
    this.address2,
  });

  final String? messageId;
  final String? message;
  final dynamic userId;
  final dynamic token;
  final dynamic name;
  final dynamic address2;

  Map<String, dynamic> toJson() => {
        "messageId": messageId,
        "message": message,
        "userId": userId,
        "token": token,
        "name": name,
        "address2": address2,
      };
}
