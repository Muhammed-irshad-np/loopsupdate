
import 'dart:convert';

import 'package:f2cflutter/features/orders/data/models/pos_addons_model.dart';

import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';

List<OrderLine> orderLinesFromJson(String str) =>
    List<OrderLine>.from((json.decode(str) as Iterable<dynamic>).map((x) => OrderLine.fromJson(x as Map<String, dynamic>)));

class OrderLine {

  OrderLine(
      {this.salesInvoiceLineId,
      this.invoiceNo = "",
      this.kotNo = "",
      this.cancelNo = "",
      this.voidNo = "",
      this.salesInvoiceId,
      this.code,
      this.productName,
      this.taxId,
      this.rate,
      this.amount = "",
      this.description,
      this.remarks,
      this.qty,
      this.taxAmount,
      this.discount,
      this.discountedAmount,
      this.discountPerc,
      this.creditnoteAmount,
      this.netAmount,
      this.createdBy,
      this.createdOn,
      this.modifiedBy,
      this.modifiedOn,
      this.binId,
      this.vflag,
      this.addOn,
      this.salesInvoiceLineAddonId,
      this.deleted = 0,
      this.displayRemaining = "0.0",
      this.returnQuantity = "0.0",
      this.postApprovedUserId = "1",
      this.damage = "1",
      this.reason = "",
      this.deviceId = "",
      this.companyId = "",
      this.categoryId = "",
      this.subCategoryId = "",
      this.postedDate = "",
      this.postedUserName = "",
      this.productId,
      this.postedUserId = "",
      this.productCondition = "",
      this.tableName = "",
      this.tax = "",
      this.taxPerc = "",
      this.customized = "",
      this.selectedLine = false,
      this.customizationsWithPrice,
      this.customizations,
      this.productAddOn = "",
      this.note,
      this.unPostedUserID = "",
      this.unPostedUserName = "",
      this.item = "",
      this.customizedAddOns,
      this.voidQuantity = "1.0",
      this.remainingNetAmount = "",
      this.remainingAmount,
      this.remainingTaxAmount = 0.0,
      this.localids,
      this.id,
      this.ids,}) {
    actions = ["Damage", "Resell", "Not yet started"];
    selectedAction = (actions![0] as String?);
  }
  factory OrderLine.fromMapFromDB(Map<String, dynamic> json) {
    final OrderLine data = OrderLine(
        id: json[OrderLineDao.id] as String?,
        ids: json[OrderLineDao.ids] as int?,
        salesInvoiceId: json[OrderLineDao.orderId] as String?,
        vflag: json[OrderLineDao.vflag] as String?,
        companyId: json[OrderLineDao.companyId] as String?,
        salesInvoiceLineId: json[OrderLineDao.orderLineId] as String?,
        productId: json[OrderLineDao.productId] as String?,
        code: json[OrderLineDao.code] as String?,
        productName: json[OrderLineDao.productName] as String?,
        qty: json[OrderLineDao.quantity] as String?,
        amount: json[OrderLineDao.amount] as String?,
        taxAmount: double.tryParse((json[OrderLineDao.taxamount] as String?) ?? "0.0"),
        tax: json[OrderLineDao.tax] as String?,
        taxPerc: json[OrderLineDao.taxperc] as String?,
        tableName: json[OrderLineDao.tableName] as String?,
        netAmount: double.tryParse((json[OrderLineDao.totalAmount] as String?) ?? "0.0"),
        categoryId: json[OrderLineDao.categoryId] as String?,
        subCategoryId: json[OrderLineDao.subCategoryId] as String?,
        postedDate: json[OrderLineDao.postedDate] as String?,
        postedUserId: json[OrderLineDao.postedUserId] as String?,
        postedUserName: json[OrderLineDao.postedUserName] as String?,
        productAddOn: json[OrderLineDao.addOn] as String?,
        productCondition: json[OrderLineDao.conditions] as String?,
        remarks: json[OrderLineDao.remarks] as String?,
        customized: json[OrderLineDao.customized] as String?,
        rate: json[OrderLineDao.individualRate] as String?,
        deleted: json[OrderLineDao.deleted] as int?,
        deviceId: json[OrderLineDao.deviceId] as String?,
        note: json[OrderLineDao.note] as String?,
        kotNo: json[OrderLineDao.kotNo] as String?,
        voidNo: json[OrderLineDao.voidNo] as String?,
        cancelNo: json[OrderLineDao.cancelNo] as String?,);
    return data;
  }

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
        salesInvoiceLineId: (json["salesInvoiceLineId"] as dynamic)?.toString(),
        salesInvoiceId: (json["salesInvoiceId"] as dynamic).toString(),
        code: json["productId"] == null ? "" : (json["productId"] as dynamic).toString(),
        productName: (json["productName"] as String?) ?? "",
        taxId: json["taxId"] as int?,
        rate: ((json["rate"] as dynamic)?.toString()) ?? "",
        amount: ((json["amount"] as dynamic)?.toString()) ?? "",
        description: json["description"] as String?,
        remarks: (json["remarks"] as String?) ?? "",
        qty: json["qty"] == null ? "" : ((json["qty"] as dynamic)?.toString()) ?? "",
        taxAmount: (json["taxAmount"] as num?)?.toDouble(),
        discount: (json["discount"] as num?)?.toDouble(),
        discountedAmount: (json["discountedAmount"] as num?)?.toDouble(),
        discountPerc: (json["discountPerc"] as num?)?.toDouble(),
        creditnoteAmount: (json["creditnoteAmount"] as num?)?.toDouble(),
        netAmount: (json["netAmount"] as num?)?.toDouble(),
        note: json["note"] as String?,
        createdBy: json["createdBy"] as int?,
        createdOn: json["createdOn"] == null
            ? DateTime.now()
            : DateTime.parse((json["createdOn"] as String)),
        modifiedBy: json["modifiedBy"] as int?,
        modifiedOn: json["modifiedOn"] == null
            ? null
            : DateTime.parse((json["modifiedOn"] as String)),
        binId: json["binId"] as int?,
        vflag: ((json["vflag"] as dynamic)?.toString()) ?? "",
        taxPerc: ((json["taxPerc"] as dynamic)?.toString()) ?? ((json["taxperc"] as dynamic)?.toString()),
        addOn: json["addOn"] == null || ((json["addOn"] as List).isEmpty)
            ? null
            : List<PosAddOns>.from(
                ((json["addOn"] as Iterable<dynamic>)).map((x) => PosAddOns.fromJson(x as Map<String, dynamic>)),),
        salesInvoiceLineAddonId: json["salesInvoiceLineAddonId"] as int?,
      );
  factory OrderLine.fromMapFromDBServer(Map<String, dynamic> json) {
    final OrderLine data = OrderLine(
      salesInvoiceId: json[OrderLineDao.orderId.toString()] as String?,
      localids: json[OrderLineDao.id] as String?,
      vflag: json[OrderLineDao.vflag] as String?,
      companyId: json[OrderLineDao.companyId] as String?,
      salesInvoiceLineId: json[OrderLineDao.orderLineId] as String?,
      productId: json[OrderLineDao.productId] as String?,
      code: json[OrderLineDao.code] as String?,
      productName: json[OrderLineDao.productName] as String?,
      qty: json[OrderLineDao.quantity] as String?,
      amount: json[OrderLineDao.amount] as String?,
      taxAmount: double.tryParse((json[OrderLineDao.taxamount] as String?) ?? "0.0"),
      tax: json[OrderLineDao.tax] as String?,
      taxPerc: json[OrderLineDao.taxperc] as String?,
      tableName: json[OrderLineDao.tableName] as String?,
      netAmount: double.tryParse((json[OrderLineDao.totalAmount] as String?) ?? "0.0"),
      categoryId: json[OrderLineDao.categoryId] as String?,
      subCategoryId: json[OrderLineDao.subCategoryId] as String?,
      postedDate: json[OrderLineDao.postedDate] as String?,
      postedUserId: json[OrderLineDao.postedUserId] as String?,
      postedUserName: json[OrderLineDao.postedUserName] as String?,
      unPostedUserID: json[OrderLineDao.unPostedUserID] as String?,
      productAddOn: json[OrderLineDao.addOn] as String?,
      productCondition: json[OrderLineDao.conditions] as String?,
      remarks: json[OrderLineDao.remarks] as String?,
      customized: json[OrderLineDao.customized] as String?,
      rate: json[OrderLineDao.individualRate] as String?,
      deleted: json[OrderLineDao.deleted] as int?,
      deviceId: json[OrderLineDao.deviceId] as String?,
      note: json[OrderLineDao.note] as String?,

    );
    return data;
  }
  String? salesInvoiceLineId;
  String? salesInvoiceId;
  String? code;
  String? productName;
  int? taxId;
  String? rate;
  String? amount;
  String? description;
  String? remarks;
  String? qty;
  double? taxAmount;
  double? discount;
  double? discountedAmount;
  double? discountPerc;
  double? creditnoteAmount;
  double? netAmount;
  int? createdBy;
  DateTime? createdOn;
  int? modifiedBy;
  DateTime? modifiedOn;
  int? binId;
  String? vflag;
  int? deleted;
  List<PosAddOns>? addOn;
  int? salesInvoiceLineAddonId;
  String? displayRemaining = "0.0";
  String? returnQuantity;
  String? postApprovedUserId;
  String? damage;
  String? deviceId;
  int? ids;
  String? id;
  String? reason;
  String? companyId;
  String? categoryId;
  String? subCategoryId;
  String? postedDate;
  String? postedUserName;
  String? productId;
  String? postedUserId;
  String? productCondition;
  String? tableName = "";
  String? tax;
  String? taxPerc;
  String? customized;
  bool selectedLine = false;
  String? voidQuantity = "1.0";
  List<String>? actions = ["Damage", "Resell", "Not yet started"];
  String? selectedAction;
  List<dynamic>? customizations;
  List<dynamic>? customizationsWithPrice;
  String? productAddOn;
  String? note;
  String? unPostedUserID;
  String? unPostedUserName;
  String? item;
  String? invoiceNo;
  List<PosAddOns>? customizedAddOns;
  String? remainingNetAmount;
  String? remainingAmount;
  double? remainingTaxAmount;
  String? localids;
  String? kotNo;
  String? voidNo;
  String? cancelNo;

  Map<String, dynamic> toMapToDb() => {
        OrderLineDao.id: ids.toString(),
        OrderLineDao.ids: ids,
        OrderLineDao.vflag: vflag,
        OrderLineDao.orderId: salesInvoiceId.toString(),
        OrderLineDao.orderNo: invoiceNo.toString(),
        OrderLineDao.companyId: companyId.toString(),
        OrderLineDao.orderLineId: salesInvoiceLineId,
        OrderLineDao.code: code.toString(),
        OrderLineDao.productId: code.toString(),
        OrderLineDao.productName: productName.toString(),
        OrderLineDao.quantity: qty.toString(),
        OrderLineDao.amount: amount.toString(),
        OrderLineDao.tableName: tableName.toString(),
        OrderLineDao.tax: tax.toString(),
        OrderLineDao.taxperc: taxPerc.toString(),
        OrderLineDao.taxamount: taxAmount.toString(),
        OrderLineDao.totalAmount: netAmount.toString(),
        OrderLineDao.categoryId: categoryId.toString(),
        OrderLineDao.subCategoryId: subCategoryId.toString(),
        OrderLineDao.postedDate: postedDate.toString(),
        OrderLineDao.postedUserId: postedUserId.toString(),
        OrderLineDao.postedUserName: postedUserName.toString(),
        OrderLineDao.unPostedUserID: unPostedUserID.toString(),
        OrderLineDao.addOn: productAddOn.toString(),
        OrderLineDao.conditions: productCondition.toString(),
        OrderLineDao.remarks: remarks,
        OrderLineDao.customized: customized.toString(),
        OrderLineDao.deleted: deleted.toString(),
        OrderLineDao.individualRate: rate.toString(),
        OrderLineDao.deviceId: deviceId.toString(),
        OrderLineDao.note: note,
        OrderLineDao.kotNo: kotNo,
        OrderLineDao.voidNo: voidNo,
        OrderLineDao.cancelNo: cancelNo,
      };

  Map<String, dynamic> toJson() => {
        "salesInvoiceLineId": salesInvoiceLineId,
        "salesInvoiceId": salesInvoiceId,
        "productId": code,
        "productName": productName,
        "taxId": taxId,
        "rate": rate,
        "amount": amount,
        "description": description,
        "remarks": remarks,
        "qty": qty,
        "taxAmount": taxAmount,
        "discount": discount,
        "discountedAmount": discountedAmount,
        "discountPerc": discountPerc,
        "creditnoteAmount": creditnoteAmount,
        "netAmount": netAmount,
        "createdBy": createdBy,
        "createdOn":
            createdOn?.toIso8601String() ?? DateTime.now().toIso8601String(),
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn?.toIso8601String(),
        "binId": binId,
        "vflag": vflag,
        "taxPerc": taxPerc,
        "addOn": addOn,
        "salesInvoiceLineAddonId": salesInvoiceLineAddonId,
        "note": note,
      };
}
