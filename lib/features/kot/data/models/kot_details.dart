import 'dart:convert';
import 'package:f2cflutter/features/kot/data/models/kot_orders.dart';

List<KotDetails> kotDetailsFromJson(String str) =>
    List<KotDetails>.from((json.decode(str) as Iterable<dynamic>).map((x) => KotDetails.fromJson(x as Map<String, dynamic>)));

String kotDetailsToJson(List<KotDetails> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class KotDetails {

  factory KotDetails.fromJson(Map<String, dynamic> json) => KotDetails(
        id: json["id"] as String?,
        companyId: json["companyID"] as String?,
        orderType: json["orderType"] as String?,
        orderTime: json["orderTime"] as String?,
        orderNo: json["orderNo"] as String?,
        tableNo: json["tableNo"] as String?,
        noOfGuest: json["noOfGuest"] as String?,
        customerName: json["customerName"] as String?,
        isStartPreparing: json["vflag"] as String?,
        posOrderLines: List<KotOrders>.from(
            (json["posOrderLines"] as Iterable<dynamic>).map((x) => KotOrders.fromJson(x as Map<String, dynamic>)),),
      );
  KotDetails(
      {this.id,
      this.companyId,
      this.orderType,
      this.orderTime,
      this.orderNo,
      this.tableNo,
      this.noOfGuest,
      this.customerName,
      this.isStartPreparing,
      this.totalItems = 0,
      this.posOrderLines,
      this.isAllPrepared = false,
      this.isAllServed = false,});
  String? id;
  String? companyId;
  String? orderType;
  String? orderNo;
  String? orderTime;
  String? tableNo;
  String? noOfGuest;
  String? customerName;
  double totalItems;
  String? isStartPreparing;
  bool? isAllPrepared;
  bool? isAllServed;
  List<KotOrders>? posOrderLines;

  Map<String, dynamic> toJson() => {
        "id": id,
        "companyID": companyId,
        "orderType": orderType,
        "orderNo": orderNo,
        "orderTime": orderTime,
        "tableNo": tableNo,
        "noOfGuest": noOfGuest,
        "customerName": customerName,
        "vflag": isStartPreparing,
        "posOrderLines":
            List<KotOrders>.from(posOrderLines!.map((x) => x.toJson())),
      };
}
