// To parse this JSON data, do
//
//     final companyDetails = companyDetailsFromJson(jsonString);

import 'dart:convert';

CompanyDetails companyDetailsFromJson(String str) =>
    CompanyDetails.fromJson(json.decode(str) as Map<String, dynamic>);

String companyDetailsToJson(CompanyDetails data) => json.encode(data.toJson());

class CompanyDetails {

  CompanyDetails({
    this.companyId,
    this.branchId,
    this.countryId,
    this.companyName,
    this.companyType,
    this.state,
    this.city,
    this.emailId,
    this.telePhoneNo,
    this.mobileNo,
    this.taxRegistrationNo,
    this.postalCode,
    this.logo,
    this.isActive,
    this.isBranch,
    this.isDocAvailable,
    this.currencyId,
    this.createdBy,
    this.createdOn,
    this.modifiedBy,
    this.modifiedOn,
    this.message,
    this.totalRecords,
    this.decimalpoint,
  });

  factory CompanyDetails.fromJson(Map<String, dynamic> json) => CompanyDetails(
        companyId: json["companyId"] as int?,
        branchId: json["branchId"] as int?,
        countryId: json["countryID"] as int?,
        companyName: json["companyName"] as String?,
        companyType: json["companyType"] as String?,
        state: json["state"] as String?,
        city: json["city"] as String?,
        emailId: json["emailId"] as String?,
        telePhoneNo: json["telePhoneNo"] as String?,
        mobileNo: json["mobileNo"] as String?,
        taxRegistrationNo: json["taxRegistrationNo"] as String?,
        postalCode: json["postalCode"] as String?,
        logo: json["logo"] as String?,
        isActive: json["isActive"] as bool?,
        isBranch: json["isBranch"] as bool?,
        isDocAvailable: json["isDocAvailable"] as bool?,
        currencyId: json["currencyId"] as int?,
        createdBy: json["createdBy"] as int?,
        createdOn: json["createdOn"] == null
            ? null
            : DateTime.parse(json["createdOn"] as String),
        modifiedBy: json["modifiedBy"] as int?,
        modifiedOn: json["modifiedOn"],
        message: json["message"],
        totalRecords: json["totalRecords"] as int?,
        decimalpoint: json["decimalpoint"] as int?,
      );
  final int? companyId;
  final int? branchId;
  final int? countryId;
  final String? companyName;
  final String? companyType;
  final String? state;
  final String? city;
  final String? emailId;
  final String? telePhoneNo;
  final String? mobileNo;
  final String? taxRegistrationNo;
  final String? postalCode;
  final String? logo;
  final bool? isActive;
  final bool? isBranch;
  final bool? isDocAvailable;
  final int? currencyId;
  final int? createdBy;
  final DateTime? createdOn;
  final int? modifiedBy;
  final dynamic modifiedOn;
  final dynamic message;
  final int? totalRecords;
  final int? decimalpoint;

  Map<String, dynamic> toJson() => {
        "companyId": companyId,
        "branchId": branchId,
        "countryID": countryId,
        "companyName": companyName,
        "companyType": companyType,
        "state": state,
        "city": city,
        "emailId": emailId,
        "telePhoneNo": telePhoneNo,
        "mobileNo": mobileNo,
        "taxRegistrationNo": taxRegistrationNo,
        "postalCode": postalCode,
        "logo": logo,
        "isActive": isActive,
        "isBranch": isBranch,
        "isDocAvailable": isDocAvailable,
        "currencyId": currencyId,
        "createdBy": createdBy,
        "createdOn": createdOn?.toIso8601String(),
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn,
        "message": message,
        "totalRecords": totalRecords,
        "decimalpoint": decimalpoint,
      };
}
