import 'dart:convert';

import 'package:f2cflutter/features/payments/data/models/payment_orderlines.dart';

List<PaymentOrderModel> paymentOrderModelFromJson(String str) =>
    List<PaymentOrderModel>.from(
        (json.decode(str) as List<dynamic>).map((x) => PaymentOrderModel.fromJson(x as Map<String, dynamic>)),);

String paymentOrderModelToJson(List<PaymentOrderModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class PaymentOrderModel {

  factory PaymentOrderModel.fromJson(Map<String, dynamic> json) =>
      PaymentOrderModel(
          id: json["id"] is String ? json["id"] as String : (json["id"]?.toString() ?? ''),
          orderNo: (json["orderNo"] as String?) ?? '',
          orderType: json["orderType"] as String?,
          tableNo: (json["tableNo"] as String?) ?? '',
          noOfGuest: (json["noOfGuest"] as String?) ?? "0",
          floorNo: (json["floorNo"] as String?) ?? '',
          amount: (json["amount"] as String?) ?? '0',
          taxAmount: (json["taxAmount"] as String?) ?? '0',
          netAmount: (json["netAmount"] as String?) ?? '0',
          vflag: json["vflag"] as String?,
          flag: json["flag"] as String?,
          postedDate: (json["postedDate"] as String?) ?? '',
          orderDate: (json["orderDate"] as String?) ?? '',
          orderTime: (json["orderTime"] as String?) ?? '',
          customerName: (json["customerName"] as String?) ?? '',
          paymentOrderLines: List<PaymentOrderLine>.from(
              (json["posOrderLines"] as List<dynamic>).map((x) => PaymentOrderLine.fromJson(x as Map<String, dynamic>)),),
      );
  PaymentOrderModel({
    this.id,
    this.orderNo,
    this.orderType,
    this.tableNo,
    this.noOfGuest,
    this.floorNo,
    this.amount,
    this.taxAmount,
    this.netAmount,
    this.vflag,
    this.flag,
    this.postedDate,
    this.orderDate,
    this.orderTime,
    this.customerName,
    this.paymentOrderLines,
  });

  String? id;
  String? orderNo;
  String? orderType;
  String? tableNo;
  String? noOfGuest;
  String? floorNo;
  String? amount;
  String? taxAmount;
  String? netAmount;
  String? vflag;
  String? flag;
  String? postedDate;
  String? orderDate;
  String? orderTime;
  String? customerName;
  List<PaymentOrderLine>? paymentOrderLines;

  Map<String, dynamic> toJson() => {
        "id": id,
        "orderNo": orderNo,
        "orderType": orderType,
        "tableNo": tableNo,
        "noOfGuest": noOfGuest,
        "floorNo": floorNo,
        "amount": amount,
        "taxAmount": taxAmount,
        "netAmount": netAmount,
        "vflag": vflag,
        "flag": flag,
        "orderTime": orderTime,
        "customerName": customerName,
        "posOrderLines": paymentOrderLines ?? 0,
      };
}
