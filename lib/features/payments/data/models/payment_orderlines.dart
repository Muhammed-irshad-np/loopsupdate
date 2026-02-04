
import 'dart:convert';

List<PaymentOrderLine> paymentOrderLineFromJson(String str) =>
    List<PaymentOrderLine>.from(
        (json.decode(str) as List<dynamic>).map((x) => PaymentOrderLine.fromJson(x as Map<String, dynamic>)),);

String paymentOrderLineToJson(List<PaymentOrderLine> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class PaymentOrderLine {

  factory PaymentOrderLine.fromJson(Map<String, dynamic> json) =>
      PaymentOrderLine(
        qty: json["qty"] is String? ? json["qty"] as String? : (json["qty"]?.toString()),
        amount: (json["amount"] as String?) ?? '0',
        taxAmount: (json["taxAmount"] as String?) ?? '0',
        netAmount: (json["netAmount"] as String?) ?? '0',
        addOn: json["addOn"] as String?,
        size: json["size"] as String?,
        productName: json["productName"] as String?,
        category: json["category"] as String?,
        subCategory: json["subCategory"] as String?,
        vflag: json["vflag"] as String?,
        flag: json["flag"] as String?,
        posAddOn: List<PaymentAddOn>.from(
            (json["posAddOn"] as List<dynamic>).map((x) => PaymentAddOn.fromJson(x as Map<String, dynamic>)),),
      );
  PaymentOrderLine({
    this.qty,
    this.amount,
    this.taxAmount,
    this.netAmount,
    this.addOn,
    this.size,
    this.productName,
    this.category,
    this.subCategory,
    this.vflag,
    this.flag,
    this.posAddOn,
  });
  String? qty;
  String? amount;
  String? taxAmount;
  String? netAmount;
  String? addOn;
  dynamic size;
  String? productName;
  dynamic category;
  dynamic subCategory;
  String? vflag;
  dynamic flag;
  String? orderId;
  List<PaymentAddOn>? posAddOn;

  Map<String, dynamic> toJson() => {
        "qty": qty,
        "amount": amount,
        "taxAmount": taxAmount,
        "netAmount": netAmount,
        "addOn": addOn,
        "size": size,
        "productName": productName,
        "category": category,
        "subCategory": subCategory,
        "vflag": vflag,
        "flag": flag,
        "orderID": orderId,
        "posAddOn": List<dynamic>.from(posAddOn!.map((x) => x.toJson())),
      };
}

List<PaymentAddOn> posAddOnFromJson(String str) => List<PaymentAddOn>.from(
    (json.decode(str) as List<dynamic>).map((x) => PaymentOrderLine.fromJson(x as Map<String, dynamic>)),);

String localidsToJson(List<PaymentAddOn> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class PaymentAddOn {

  factory PaymentAddOn.fromJson(Map<String, dynamic> json) => PaymentAddOn(
      productCode: json["productCode"] as String?,
      productName: json["productName"] as String?,
      qty: json["qty"] as String?,
      amount: (json["amount"] as String?) ?? '0',);
  PaymentAddOn({this.productCode, this.productName, this.qty, this.amount});

  String? productCode;
  String? productName;
  String? qty;
  String? amount;

  Map<String, dynamic> toJson() => {
        "productCode": productCode,
        "productName": productName,
        "qty": qty,
        "amount": amount,
      };
}
