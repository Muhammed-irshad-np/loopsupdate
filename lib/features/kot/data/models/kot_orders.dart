import 'dart:convert';

List<KotOrders> kotOrdersFromJson(String str) =>
    List<KotOrders>.from((json.decode(str) as Iterable<dynamic>).map((x) => KotOrders.fromJson(x as Map<String, dynamic>)));

String kotOrdersToJson(List<KotOrders> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class KotOrders {

  factory KotOrders.fromJson(Map<String, dynamic> json) => KotOrders(
      id: json["id"] as String?,
      quantity: json["qty"] as String?,
      productName: json["productName"] as String?,
      addOn: json["addOn"] as String?,
      isPrepared: json["vflag"] as String?,);
  KotOrders({
    this.id,
    this.quantity,
    this.productName,
    this.addOn,
    this.isPrepared,
  });
  String? id;
  String? quantity;
  String? productName;
  String? addOn;
  String? isPrepared;

  Map<String, dynamic> toJson() => {
        "id": id,
        "qty": quantity,
        "productName": productName,
        "addOn": addOn,
        "vflag": isPrepared,
      };
}

