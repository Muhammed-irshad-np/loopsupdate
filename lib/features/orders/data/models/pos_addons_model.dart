
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';

class PosAddOns {
  PosAddOns(
      {this.salesInvoiceLineId,
      this.salesInvoiceId,
      this.productId,
      this.productName,
      this.taxId,
      this.rate,
      this.amount,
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
      this.code = "",
      this.companyId = '',
      this.productCode = "",
      this.deleted = 0,
      this.toDeleteFromDb = false,
      this.masterProductID = "",
      this.localOrderLinesID,
      this.postedDate = "",
      this.postedUserName = "",
      this.orderId = "",
      this.orderNo = "",
      this.orderLinesID = "",
      this.postedUserId = "",
      this.unPostedUserName = "",
      this.invoiceNo = "",
      this.ids,
      this.id,});

  factory PosAddOns.fromJson(Map<String, dynamic> json) => PosAddOns(
        id: json["id"],
        ids: json["id"] as String?,
        salesInvoiceLineId: json["salesInvoiceLineId"] as int?,
        salesInvoiceId: json["salesInvoiceId"] as int?,
        productId: json["productId"] as int?,
        productName: json["productName"],
        taxId: json["taxId"] as int?,
        rate: (json["rate"] as num?)?.toDouble(),
        amount: (json["amount"] as dynamic)?.toString() ?? "",
        description: json["description"] as String?,
        remarks: json["remarks"],
        qty: (json["qty"] as num?)?.toDouble(),
        taxAmount: (json["taxAmount"] as num?)?.toDouble(),
        discount: (json["discount"] as num?)?.toDouble(),
        discountedAmount: (json["discountedAmount"] as num?)?.toDouble(),
        discountPerc: (json["discountPerc"] as num?)?.toDouble(),
        creditnoteAmount: (json["creditnoteAmount"] as num?)?.toDouble(),
        netAmount: (json["netAmount"] as num?)?.toDouble(),
        createdBy: json["createdBy"] as int?,
        createdOn: json["createdOn"] == null
            ? null
            : DateTime.parse(json["createdOn"] as String).toIso8601String(),
        modifiedBy: json["modifiedBy"] as int?,
        modifiedOn: json["modifiedOn"] == null
            ? null
            : DateTime.parse(json["modifiedOn"] as String),
        binId: json["binId"] as int?,
        vflag: json["vflag"] as int?,
        addOn: json["addOn"],
        salesInvoiceLineAddonId: json["salesInvoiceLineAddonId"] as int?,
      );

  factory PosAddOns.fromMapFromDB(Map<String, dynamic> json) {
    final PosAddOns data = PosAddOns(
        id: json[PosAddOnsDao.id],
        ids: json[PosAddOnsDao.ids] as String?,
        salesInvoiceId: int.tryParse(
          (json[PosAddOnsDao.orderId] as String?) ?? "",
        ),
        orderLinesID: json[PosAddOnsDao.orderLinesID],
        localOrderLinesID: json[PosAddOnsDao.localOrderLinesID] as String?,
        masterProductID: json[PosAddOnsDao.masterProductID] as String?,
        companyId: json[PosAddOnsDao.companyId] as String?,
        productCode: json[PosAddOnsDao.productCode] as String?,
        productName: json[PosAddOnsDao.productName],
        qty: double.tryParse((json[PosAddOnsDao.qty] as String?) ?? "0.0"),
        amount: json[PosAddOnsDao.amount] as String?,
        orderId: json[PosAddOnsDao.orderId] as String?,
        orderNo: json[PosAddOnsDao.orderNo] as String?,
        postedDate: json[PosAddOnsDao.postedDate] as String?,
        postedUserId: json[PosAddOnsDao.postedUserId] as String?,
        postedUserName: json[PosAddOnsDao.postedUserName] as String?,
        deleted: json[PosAddOnsDao.deleted] as int?,);
    return data;
  }
  int? salesInvoiceLineId;
  int? salesInvoiceId;
  int? productId;
  dynamic productName;
  int? taxId;
  double? rate;
  String? amount;
  String? description;
  dynamic remarks;
  double? qty;
  double? taxAmount;
  double? discount;
  double? discountedAmount;
  double? discountPerc;
  double? creditnoteAmount;
  double? netAmount;
  int? createdBy;
  String? createdOn;
  int? modifiedBy;
  DateTime? modifiedOn;
  int? binId;
  int? vflag;
  String? ids;
  dynamic id;

  dynamic addOn;
  int? salesInvoiceLineAddonId;
  String? code;
  String? companyId;
  String? productCode;
  int? deleted;
  bool? toDeleteFromDb;
  String? masterProductID;
  String? localOrderLinesID;
  String? postedDate;
  String? postedUserName;
  String? orderId;
  String? orderNo;
  dynamic orderLinesID;
  String? postedUserId;
  String? unPostedUserName;
  String? invoiceNo;

  Map<String, dynamic> toJson() => {
        "id": ids,
        "salesInvoiceLineId": salesInvoiceLineId,
        "salesInvoiceId": salesInvoiceId,
        "productId": productId,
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
        "createdOn": createdOn,
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn?.toIso8601String(),
        "binId": binId,
        "vflag": vflag,
        "addOn": addOn,
        "salesInvoiceLineAddonId": salesInvoiceLineAddonId,
      };

  Map<String, dynamic> toMapToDb() => {
        PosAddOnsDao.orderId: orderId ?? salesInvoiceId?.toString(),
        PosAddOnsDao.ids: id,
        PosAddOnsDao.localOrderLinesID: localOrderLinesID,
        PosAddOnsDao.orderLinesID: salesInvoiceLineId,
        PosAddOnsDao.masterProductID: masterProductID,
        PosAddOnsDao.companyId: companyId,
        PosAddOnsDao.productCode: productCode,
        PosAddOnsDao.productName: productName,
        PosAddOnsDao.amount: amount,
        PosAddOnsDao.qty: qty,
        PosAddOnsDao.type: "type",
        PosAddOnsDao.orderNo: orderNo,
        PosAddOnsDao.postedDate: postedDate,
        PosAddOnsDao.postedUserId: postedUserId,
        PosAddOnsDao.postedUserName: postedUserName,
        PosAddOnsDao.deleted: deleted,
      };
}
