import 'dart:convert';

List<TableModel> tableModelFromJson(String str) =>
    List<TableModel>.from((json.decode(str) as List<dynamic>).map((x) => TableModel.fromJson(x as Map<String, dynamic>)));

String tableModelToJson(List<TableModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class TableModel {

  TableModel({
    this.tableMasterId,
    this.companyId,
    this.tableName,
    this.tableNo,
    this.area,
    this.location,
    this.maxCount,
    this.isHold,
    this.isActive,
    this.createdBy,
    this.createdOn,
    this.modifiedBy,
    this.modifiedOn,
    this.message,
    this.totalRecords,

    this.count = 0,
    this.isSelectedTable = false,
    this.tobeLocked = false,
    this.isCurrentTable = false,
    this.uniqueTablesFromServer,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) => TableModel(
        tableMasterId: json["tableMasterId"] as int?,
        companyId: json["companyId"] as int?,
        tableName: json["tableName"] as String?,
        tableNo: json["tableNo"] as String?,
        area: json["area"] as String?,
        location: json["location"] as String?,
        maxCount: json["maxCount"] as int?,
        isHold: json["isHold"] as bool?,
        isActive: json["isActive"] as bool?,
        createdBy: json["createdBy"] as int?,
        createdOn: json["createdOn"] == null
            ? null
            : DateTime.parse(json["createdOn"] as String),
        modifiedBy: json["modifiedBy"] as int?,
        modifiedOn: json["modifiedOn"],
        message: json["message"],
        totalRecords: json["totalRecords"] as int?,

      );
  final int? tableMasterId;
  final int? companyId;
  final String? tableName;
  final String? tableNo;
  final String? area;
  final String? location;
  final int? maxCount;
  final bool? isHold;
  final bool? isActive;
  final int? createdBy;
  final DateTime? createdOn;
  final int? modifiedBy;
  final dynamic modifiedOn;
  final dynamic message;
  final int? totalRecords;

  int count;
  bool isSelectedTable;
  bool tobeLocked;
  bool isCurrentTable;
  List<TableModel>? uniqueTablesFromServer;

  Map<String, dynamic> toJson() => {
        "tableMasterId": tableMasterId,
        "companyId": companyId,
        "tableName": tableName,
        "tableNo": tableNo,
        "area": area,
        "location": location,
        "maxCount": maxCount,
        "isHold": isHold,
        "isActive": isActive,
        "createdBy": createdBy,
        "createdOn": createdOn?.toIso8601String(),
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn,
        "message": message,
        "totalRecords": totalRecords,

      };
}
