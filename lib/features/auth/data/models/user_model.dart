
import 'dart:convert';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str) as Map<String, dynamic>);

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {

  UserModel({
    this.userId,
    this.companyid,
    this.companyName,
    this.password,
    this.firstName,
    this.email,
    this.lastName,
    this.signature,
    this.profilePicture,
    this.contactNo,
    this.address1,
    this.address2,
    this.token,
    this.message,
    this.salt,
    this.redirection,
    this.notificationId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        userId: json["userId"] as int?,
        companyid: json["companyid"] as int?,
        companyName: json["companyName"] as String?,
        password: json["password"],
        firstName: json["firstName"] as String?,
        email: json["email"] as String?,
        lastName: json["lastName"] as String?,
        signature: json["signature"] as String?,
        profilePicture: json["profilePicture"] as String?,
        contactNo: json["contactNo"] as String?,
        address1: json["address1"] as String?,
        address2: json["address2"] as String?,
        token: json["token"] as String?,
        message: json["message"] as String?,
        salt: json["salt"],
        redirection: json["redirection"] as int?,
        notificationId: json["notificationID"] as int?,
      );
  final int? userId;
  final int? companyid;
  final String? companyName;
  final dynamic password;
  final String? firstName;
  final String? email;
  final String? lastName;
  final String? signature;
  final String? profilePicture;
  final String? contactNo;
  final String? address1;
  final String? address2;
  final String? token;
  final String? message;
  final dynamic salt;
  final int? redirection;
  final int? notificationId;

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "companyid": companyid,
        "companyName": companyName,
        "password": password,
        "firstName": firstName,
        "email": email,
        "lastName": lastName,
        "signature": signature,
        "profilePicture": profilePicture,
        "contactNo": contactNo,
        "address1": address1,
        "address2": address2,
        "token": token,
        "message": message,
        "salt": salt,
        "redirection": redirection,
        "notificationID": notificationId,
      };
}
