// To parse this JSON data, do
//
//     final devices = devicesFromJson(jsonString);
// To parse this JSON data, do
//
//     final devices = devicesFromJson(jsonString);

import 'dart:convert';

List<Devices> devicesFromJson(String str) =>
    List<Devices>.from((json.decode(str) as Iterable<dynamic>).map((x) => Devices.fromJson(x as Map<String, dynamic>)));

String devicesToJson(List<Devices> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Devices {

  Devices({
    this.devicesId,
    this.companyId,
    this.deviceTypeId,
    this.deviceName,
    this.deviceMac,
    this.deviceIp,
    this.devicePort,
    this.deviceArea,
    this.deviceLocation,
    this.isKot,
    this.isBill,
    this.isPrimary,
    this.printPreference,
    this.isActive,
    this.createdBy,
    this.createdOn,
    this.modifiedBy,
    this.modifiedOn,
    this.message,
    this.totalRecords,
  });

  factory Devices.fromJson(Map<String, dynamic> json) => Devices(
        devicesId: json["devicesId"] as int?,
        companyId: json["companyId"] as int?,
        deviceTypeId: json["deviceTypeId"] as int?,
        deviceName: json["deviceName"] as String?,
        deviceMac: json["deviceMac"] as String?,
        deviceIp: json["deviceIP"] as String?,
        devicePort: json["devicePort"] as String?,
        deviceArea: json["deviceArea"] as String?,
        deviceLocation: json["deviceLocation"] as String?,
        isKot: json["isKOT"] as bool?,
        isBill: json["isBill"] as bool?,
        isPrimary: json["isPrimary"] as bool?,
        printPreference: json["printPreference"],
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
  final int? devicesId;
  final int? companyId;
  final int? deviceTypeId;
  final String? deviceName;
  final String? deviceMac;
  final String? deviceIp;
  final String? devicePort;
  final String? deviceArea;
  final String? deviceLocation;
  final bool? isKot;
  final bool? isBill;
  final bool? isPrimary;
  final dynamic printPreference;
  final bool? isActive;
  final int? createdBy;
  final DateTime? createdOn;
  final int? modifiedBy;
  final dynamic modifiedOn;
  late final dynamic message;
  final int? totalRecords;

  Map<String, dynamic> toJson() => {
        "devicesId": devicesId,
        "companyId": companyId,
        "deviceTypeId": deviceTypeId,
        "deviceName": deviceName,
        "deviceMac": deviceMac,
        "deviceIP": deviceIp,
        "devicePort": devicePort,
        "deviceArea": deviceArea,
        "deviceLocation": deviceLocation,
        "isKOT": isKot,
        "isBill": isBill,
        "isPrimary": isPrimary,
        "printPreference": printPreference,
        "isActive": isActive,
        "createdBy": createdBy,
        "createdOn": createdOn?.toIso8601String(),
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn,
        "message": message,
        "totalRecords": totalRecords,
      };
}

class DeviceStatus {
  DeviceStatus(
      {this.id,
      this.deviceNameAndNumber,
      this.port,
      this.ip,
      this.time,
      this.kot,
      this.bill,
      this.status = false,
      this.statusString = "Check Status",});
  String? id;
  String? deviceNameAndNumber;
  String? port;
  String? ip;
  String? time;
  bool? kot;
  bool? bill;
  String statusString = "Check Status";
  bool status = false;
}
