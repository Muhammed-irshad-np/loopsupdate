import 'dart:convert';

import 'package:f2cflutter/features/orders/data/models/pos_addons_model.dart';

import 'order_line_model.dart';
import 'order_model.dart';

CompleteOrderData completeOrderDataFromJson(String str) =>
    CompleteOrderData.fromJson(json.decode(str) as Map<String, dynamic>);

String completeOrderDataToJson(CompleteOrderData data) =>
    json.encode(data.toJson());

class CompleteOrderData {

  CompleteOrderData({
    this.orders,
    this.orderLines,
    this.addOns,
  });

  factory CompleteOrderData.fromJson(Map<String, dynamic> json) =>
      CompleteOrderData(
        orders: json["posOrder"] == null
            ? []
            : List<Orders>.from((json["posOrder"] as Iterable<dynamic>).map((x) {
                final order = Orders.fromMapFromServer(x as Map<String, dynamic>);
                order.salesInvoiceLines = json["posOrderLines"] == null
                    ? []
                    : List<OrderLine>.from((json["posOrderLines"] as Iterable<dynamic>)
                        .where((line) =>
                            (line as Map<String, dynamic>)["salesInvoiceId"] == order.salesInvoiceId,)
                        .map((y) => OrderLine.fromJson(y as Map<String, dynamic>)),);
                return order;
              }),),
        orderLines: json["posOrderLines"] == null
            ? []
            : List<OrderLine>.from((json["posOrderLines"] as Iterable<dynamic>).map((x) {
                final orderLines = OrderLine.fromJson(x as Map<String, dynamic>);
                orderLines.addOn = json["posOrderlineAddons"] == null
                    ? []
                    : List<PosAddOns>.from((json["posOrderlineAddons"] as Iterable<dynamic>)
                        .where((line) =>
                            (line as Map<String, dynamic>)["salesInvoiceLineId"] ==
                            orderLines.salesInvoiceLineId,)
                        .map((y) => PosAddOns.fromJson(y as Map<String, dynamic>)),);
                return orderLines;
              }),),

        addOns: json["posOrderlineAddons"] == null
            ? []
            : List<PosAddOns>.from(
                (json["posOrderlineAddons"] as Iterable<dynamic>).map((x) => PosAddOns.fromJson(x as Map<String, dynamic>)),),
      );
  final List<Orders>? orders;
  final List<OrderLine>? orderLines;
  final List<PosAddOns>? addOns;

  Map<String, dynamic> toJson() => {
        "posOrder": orders == null
            ? <dynamic>[]
            : List<dynamic>.from(orders!.map((x) => x.toJson())),
        "posOrderLines": orderLines == null
            ? <dynamic>[]
            : List<dynamic>.from(orderLines!.map((x) => x.toJson())),
        "posOrderlineAddons": addOns == null
            ? <dynamic>[]
            : List<dynamic>.from(addOns!.map((x) => x.toJson())),
      };
}
