
import 'dart:convert';

List<StaffDetails> staffDetailsFromJson(String str) => List<StaffDetails>.from(
    (json.decode(str) as List<dynamic>).map((x) => StaffDetails.fromJson(x as Map<String, dynamic>)),);

String staffDetailsToJson(List<StaffDetails> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class StaffDetails {

  StaffDetails({
    this.staffId,
    this.companyId,
    this.staffName,
    this.isActive,
    this.createdBy,
    this.createdOn,
    this.modifiedBy,
    this.modifiedOn,
    this.message,
    this.totalRecords,
  });

  factory StaffDetails.fromJson(Map<String, dynamic> json) => StaffDetails(
        staffId: json["staffId"] as int?,
        companyId: json["companyId"] as int?,
        staffName: json["staffName"] as String?,
        isActive: json["isActive"] as bool?,
        createdBy: json["createdBy"] as int?,
        createdOn: json["createdOn"] == null
            ? null
            : DateTime.parse(json["createdOn"] as String),
        modifiedBy: json["modifiedBy"] as int?,
        modifiedOn: json["modifiedOn"] == null
            ? null
            : DateTime.parse(json["modifiedOn"] as String),
        message: json["message"],
        totalRecords: json["totalRecords"] as int?,
      );
  final int? staffId;
  final int? companyId;
  final String? staffName;
  final bool? isActive;
  final int? createdBy;
  final DateTime? createdOn;
  final int? modifiedBy;
  final DateTime? modifiedOn;
  final dynamic message;
  final int? totalRecords;

  Map<String, dynamic> toJson() => {
        "staffId": staffId,
        "companyId": companyId,
        "staffName": staffName,
        "isActive": isActive,
        "createdBy": createdBy,
        "createdOn": createdOn?.toIso8601String(),
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn?.toIso8601String(),
        "message": message,
        "totalRecords": totalRecords,
      };
}
