
import 'dart:convert';

import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/products/data/models/pos_enabled_products_model.dart';
import 'order_line_model.dart';

List<Orders> ordersFromJson(String str) =>
    List<Orders>.from((json.decode(str) as Iterable<dynamic>).map((x) => Orders.fromMapFromServer(x as Map<String, dynamic>)));

List<Orders> ordersFromJsonWithData(String str) {
  final decoded = json.decode(str);
  if (decoded is Map && decoded['data'] != null) {
    return List<Orders>.from(
        ((decoded['data'] as Iterable<dynamic>)).map((x) => Orders.fromMapFromServer(x as Map<String, dynamic>)),);
  }
  return List<Orders>.from([decoded].map((x) => Orders.fromMapFromServer(x as Map<String, dynamic>)));
}

class Orders {

  Orders(
      {this.salesInvoiceId,
      this.proformaInvoiceId,
      this.quoteId,
      this.companyId,
      this.paxCount,
      this.vflag,
      this.staffId,
      this.email,
      this.cancelNo,
      this.mobileNo,
      this.tableMasterId,
      this.invoiceNo,
      this.creditNoteNo,
      this.returnMode,
      this.customerName,
      this.customerId,
      this.customerContactId,
      this.notes,
      this.invoiceTypeId,
      this.voucherId,
      this.paymentTermId,
      this.dueOn,
      this.invoiceDate,
      this.bankId,
      this.exRate,
      this.currencyId,
      this.isPosted,
      this.isCredit,
      this.isCreditNote,
      this.isCollected,
      this.isActive,
      this.isRevised,
      this.revisionNo,
      this.amount = "0",
      this.taxAmount = "0.0",
      this.discount,
      this.discountPerc,
      this.discountedAmount,
      this.collectedAmount,
      this.creditnoteAmount,
      this.tipAmount,
      this.netAmount = "0",
      this.createdBy,
      this.createdOn,
      this.modifiedBy,
      this.modifiedOn,
      this.message,
      this.totalRecords,
      this.value1,
      this.value2,
      this.value3,
      this.value4,
      this.value5,
      this.value6,
      this.value7,
      this.value8,
      this.value9,
      this.value10,
      this.value11,
      this.value12,
      this.value13,
      this.value14,
      this.value15,
      this.value16,
      this.pOsSale,
      this.salesInvoiceLines,
      this.selectedOrderCredit = false,
      this.selectedOrderfterReturn = false,

      this.postVerifiedDate = "",
      this.modifiedUserID = "",
      this.modifiedUserName = "",
      this.postedUserName = "",
      this.orderCompletedUserName = "",
      this.orderCompletedDate = "",
      this.floorNo,
      this.unPostedUserName,
      this.reason = "",
      this.tableNo = "",
      this.tax = "",
      this.taxPerc = "",
      this.messageId = "",
      this.mode = "",
      this.postedUserID = "",
      this.postedDate = "",
      this.orderTime = "",
      this.localId = "",
      this.productLines,
      this.flag = "",
      this.damageEntryLines,
      this.selectedOrder = false,
      this.kotNo = "",
      this.remainingNetAmount = "",
      this.invoiceno = "",
      this.voidNo = "",});

  factory Orders.fromMapFromServer(Map<String, dynamic> json) => Orders(
        salesInvoiceId: json["salesInvoiceId"]?.toString() ?? "0",
        proformaInvoiceId: json["proformaInvoiceId"],
        quoteId: json["quoteId"],
        companyId: json["companyId"],
        paxCount: json["paxCount"] as int?,
        vflag: (json["vflag"] as dynamic)?.toString(),
        staffId: (json["staffId"] as String?) ?? "",
        email: json["email"] ?? "",
        cancelNo: (json["cancelNo"] as String?) ?? "",
        mobileNo: json["mobileNo"] ?? "",
        tableMasterId: json["tableMasterId"],
        invoiceNo: json["invoiceNo"],
        creditNoteNo: json["creditNoteNo"],
        returnMode: (json["returnmode"] as String?) ?? "",
        customerName: json["customerName"],
        customerId: json["customerId"],
        customerContactId: json["customerContactId"],
        notes: json["notes"] ?? json["pOSSale"]?["notes"] ?? json["note"],
        invoiceTypeId: json["invoiceTypeId"] == null
            ? ""
            : (json["invoiceTypeId"] as dynamic).toString(),
        voucherId: json["voucherId"],
        paymentTermId: json["paymentTermId"],
        dueOn: json["dueOn"],
        invoiceDate: json["invoiceDate"],
        bankId: json["bankId"],
        exRate: json["exRate"],
        currencyId: json["currencyId"],
        isPosted: json["isPosted"],
        isCredit: json["isCredit"] ?? "",
        isCreditNote: json["isCreditNote"],
        isCollected: json["isCollected"],
        isActive: json["isActive"] as bool?,
        isRevised: json["isRevised"],
        revisionNo: json["revisionNo"],
        amount: (json["amount"] as dynamic)?.toString(),
        taxAmount: (json["taxAmount"] as dynamic)?.toString() ?? "0.0",
        discount: json["discount"],
        discountPerc: json["discountPerc"],
        discountedAmount: json["discountedAmount"],
        collectedAmount: json["collectedAmount"],
        creditnoteAmount: json["creditnoteAmount"],
        tipAmount: json["tipAmount"],
        netAmount: (json["netAmount"] as dynamic).toString(),
        createdBy: json["createdBy"] as int?,
        createdOn: json["createdOn"],
        modifiedBy: json["modifiedBy"] as int?,
        modifiedOn: json["modifiedOn"],
        message: json["message"],
        totalRecords: json["totalRecords"] as int?,
        value1: json["value1"],
        value2: json["value2"],
        value3: json["value3"],
        value4: json["value4"],
        value5: json["value5"],
        value6: json["value6"],
        value7: json["value7"],
        value8: json["value8"],
        value9: json["value9"],
        value10: json["value10"],
        value11: json["value11"],
        value12: json["value12"],
        value13: json["value13"],
        value14: json["value14"],
        value15: json["value15"],
        value16: json["value16"],
        pOsSale:
            json["pOSSale"] == null ? null : POsSale.fromJson(json["pOSSale"] as Map<String, dynamic>),
        salesInvoiceLines: json["salesInvoiceLines"] == null ||
                ((json["salesInvoiceLines"] as List).isEmpty)
            ? []
            : List<OrderLine>.from(
                ((json["salesInvoiceLines"] as Iterable<dynamic>)).map((x) => OrderLine.fromJson(x as Map<String, dynamic>)),),
        floorNo: (json["floorNo"] as String?) ?? "",
        postVerifiedDate: (json['postVerifiedDate'] as String?) ?? "",
        modifiedUserName: (json['modifiedUserName'] as String?) ?? "",
        unPostedUserName: json['unPostedUserName'] as String?,
        postedUserName: json['postedUserName'] as String?,
        orderCompletedUserName: json["orderCompletedUserName"] as String?,
        orderCompletedDate: json["orderCompletedDate"] is String? ? json["orderCompletedDate"] as String? : (json["orderCompletedDate"]?.toString()),
      );

  factory Orders.fromMapFromDB(Map<String, dynamic> json) {
    final Orders data = Orders(
        salesInvoiceId: json[OrdersDao.orderId] as String?,
        flag: json[OrdersDao.flag] as String,
        vflag: json[OrdersDao.vflag] as String?,
        localId: json[OrdersDao.localId] as String,
        companyId: json[OrdersDao.companyId],
        paxCount: int.tryParse((json[OrdersDao.guestCount] as String?) ?? "0"),
        email: json[OrdersDao.email],
        mobileNo: json[OrdersDao.mobileNo],
        customerId: json[OrdersDao.customerId],
        customerName: json[OrdersDao.customerName],
        tableNo: json[OrdersDao.tableNo] as String,
        floorNo: json[OrdersDao.floorNo] as String?,
        invoiceNo: json[OrdersDao.orderNo],
        invoiceTypeId: json[OrdersDao.orderType] as String?,
        amount: json[OrdersDao.amount] as String?,
        invoiceDate: json[OrdersDao.orderDate],
        postedDate: json[OrdersDao.postedDate] as String,
        orderTime: json[OrdersDao.orderTime] as String,
        taxAmount: json[OrdersDao.taxAmount] as String,
        netAmount: json[OrdersDao.netAmount] as String,
        mode: json[OrdersDao.mode] as String?,
        notes: json[OrdersDao.notes],
        postedUserName: json[OrdersDao.postedUserName] as String?,
        postedUserID: json[OrdersDao.postedUserID] as String,
        unPostedUserName: json[OrdersDao.unPostedUserName] as String?,
        staffId: json[OrdersDao.staffId] as String?,
        invoiceno: (json[OrdersDao.invoiceNo] as String?) ?? "",
        kotNo: json[OrdersDao.kotNo] as String,
        voidNo: json[OrdersDao.voidNo] as String,
        cancelNo: json[OrdersDao.cancelNo] as String?,
        orderCompletedDate: json[OrdersDao.orderCompletedDate] as String?,
        orderCompletedUserName: json[OrdersDao.orderCompletedUserName] as String?,);
    return data;
  }
  String? salesInvoiceId;
  dynamic proformaInvoiceId;
  dynamic quoteId;
  dynamic companyId;
  int? paxCount;
  String? vflag;
  bool selectedOrderCredit = false;
  String? orderCompletedDate;

  String? staffId;
  dynamic email;
  String? cancelNo;
  dynamic mobileNo;
  dynamic tableMasterId;
  dynamic invoiceNo;
  dynamic creditNoteNo;
  String? returnMode;
  dynamic customerName;
  dynamic customerId;
  dynamic customerContactId;
  dynamic notes;
  String? invoiceTypeId;
  dynamic voucherId;
  dynamic paymentTermId;
  dynamic dueOn;
  dynamic invoiceDate;
  dynamic bankId;
  dynamic exRate;
  dynamic currencyId;
  dynamic isPosted;
  dynamic isCredit;
  dynamic isCreditNote;
  dynamic isCollected;
  bool? isActive;
  dynamic isRevised;
  dynamic revisionNo;
  String? amount;
  String taxAmount;
  dynamic discount;
  dynamic discountPerc;
  dynamic discountedAmount;
  dynamic collectedAmount;
  dynamic creditnoteAmount;
  dynamic tipAmount;
  String netAmount;
  int? createdBy;
  dynamic createdOn;
  int? modifiedBy;
  dynamic modifiedOn;
  dynamic message;
  int? totalRecords;
  dynamic value1;
  dynamic value2;
  dynamic value3;
  dynamic value4;
  dynamic value5;
  dynamic value6;
  dynamic value7;
  dynamic value8;
  dynamic value9;
  dynamic value10;
  dynamic value11;
  dynamic value12;
  dynamic value13;
  dynamic value14;
  dynamic value15;
  dynamic value16;
  POsSale? pOsSale;
  List<OrderLine>? salesInvoiceLines;
  bool selectedOrderfterReturn;

  String? postVerifiedDate;
  String? modifiedUserID;
  String? modifiedUserName;
  String? orderCompletedUserName;
  String? floorNo;
  String? postedUserName;
  String? reason;
  String? unPostedUserName;
  String tableNo;
  String tax;
  String taxPerc;
  String messageId;
  String? mode;
  String postedUserID;
  String postedDate;
  String orderTime;
  String localId;
  List<ProductLine>? productLines = [];
  String flag;
  List<OrderLine>? damageEntryLines = [];
  bool selectedOrder = false;

  String kotNo;
  String? remainingNetAmount;
  String invoiceno;
  String voidNo;

  Map<String, dynamic> toJson() => {
        "salesInvoiceId": salesInvoiceId,
        "proformaInvoiceId": proformaInvoiceId,
        "quoteId": quoteId,
        "companyId": companyId,
        "paxCount": paxCount,
        "tableMasterId": tableMasterId,
        "invoiceNo": invoiceNo,
        "customerName": customerName,
        "customerId": customerId,
        "customerContactId": customerContactId,
        "notes": notes,
        "invoiceTypeId": invoiceTypeId,
        "voucherId": voucherId,
        "paymentTermId": paymentTermId,
        "dueOn": dueOn,
        "invoiceDate": invoiceDate,
        "bankId": bankId,
        "exRate": exRate,
        "currencyId": currencyId,
        "isPosted": isPosted,
        "isCreditNote": isCreditNote,
        "isCollected": isCollected,
        "isActive": isActive,
        "isRevised": isRevised,
        "revisionNo": revisionNo,
        "amount": amount,
        "taxAmount": taxAmount,
        "discount": discount,
        "discountPerc": discountPerc,
        "discountedAmount": discountedAmount,
        "collectedAmount": collectedAmount,
        "creditnoteAmount": creditnoteAmount,
        "tipAmount": tipAmount,
        "netAmount": netAmount,
        "createdBy": createdBy,
        "createdOn": createdOn?.toIso8601String(),
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn?.toIso8601String(),
        "message": message,
        "totalRecords": totalRecords,
        "pOSSale": pOsSale?.toJson(),

        "salesInvoiceLines": salesInvoiceLines?.map((x) => x.toJson()).toList(),
      };
  Map<String, dynamic> toMapToServerForDamaged({bool fromPayment = false}) => {
        "companyID": companyId,
        "flag": invoiceNo,
        "vflag": vflag,
        "damageDate": DateTime.now().toIso8601String(),
        "postedDate": DateTime.now().toIso8601String(),
        "postedUserID": postedUserID,
        "postedUserName": postedUserName,
        "reason": reason,

      };

  Map<String, dynamic> toMapToServerForChef() => {
        "id": salesInvoiceId.toString() == "Select Order" ||
                salesInvoiceId == null
            ? null
            : salesInvoiceId,
        "companyID": companyId,
        "orderType": invoiceTypeId,
        "orderNo": invoiceNo,
        "orderDate": invoiceDate,
        "orderTime": orderTime,
        "amount": amount,
        "taxAmount": taxAmount,
        "netAmount": netAmount,
        "postedDate": postedDate,
        "postedUserID": postedUserID,
        "postedUserName": postedUserName,
        "posOrderLines":
            List<dynamic>.from(productLines!.map((x) => x.toJson())),
      };

  Map<String, dynamic> toMapToDb(context) => {
        OrdersDao.orderId: salesInvoiceId.toString(),
        OrdersDao.localId: localId.toString(),
        OrdersDao.companyId: companyId.toString(),
        OrdersDao.guestCount: paxCount.toString(),
        OrdersDao.email: email.toString(),
        OrdersDao.mobileNo: mobileNo.toString(),
        OrdersDao.customerId: customerId.toString(),
        OrdersDao.customerName: customerName.toString(),
        OrdersDao.orderNo: invoiceNo.toString(),
        OrdersDao.tableNo: tableNo,
        OrdersDao.floorNo: floorNo,
        OrdersDao.orderType: invoiceTypeId.toString(),
        OrdersDao.amount: amount,
        OrdersDao.taxAmount: taxAmount,
        OrdersDao.netAmount: netAmount,
        OrdersDao.orderDate: invoiceDate.toString(),
        OrdersDao.postedDate: postedDate,
        OrdersDao.orderTime: orderTime,
        OrdersDao.vflag: vflag,
        OrdersDao.flag: flag,
        OrdersDao.unPostedUserName: unPostedUserName,
        OrdersDao.postedUserName: postedUserName,
        OrdersDao.postedUserID: postedUserID,
        OrdersDao.mode: mode,
        OrdersDao.notes: notes,
        OrdersDao.staffId: staffId,
        OrdersDao.invoiceNo: invoiceNo,
        OrdersDao.kotNo: kotNo,
        OrdersDao.voidNo: pOsSale?.voidNo.toString() ?? "",
        OrdersDao.cancelNo: cancelNo,
        OrdersDao.orderCompletedDate: orderCompletedDate,
        OrdersDao.orderCompletedUserName: orderCompletedUserName,
      };

  Orders copyWith({
    String? salesInvoiceId,
    dynamic proformaInvoiceId,
    dynamic quoteId,
    dynamic companyId,
    int? paxCount,
    String? vflag,
    String? staffId,
    dynamic email,
    String? cancelNo,
    dynamic mobileNo,
    dynamic tableMasterId,
    dynamic invoiceNo,
    dynamic creditNoteNo,
    String? returnMode,
    dynamic customerName,
    dynamic customerId,
    dynamic customerContactId,
    dynamic notes,
    String? invoiceTypeId,
    dynamic voucherId,
    dynamic paymentTermId,
    dynamic dueOn,
    dynamic invoiceDate,
    dynamic bankId,
    dynamic exRate,
    dynamic currencyId,
    dynamic isPosted,
    dynamic isCredit,
    dynamic isCreditNote,
    dynamic isCollected,
    bool? isActive,
    dynamic isRevised,
    dynamic revisionNo,
    String? amount,
    String? taxAmount,
    dynamic discount,
    dynamic discountPerc,
    dynamic discountedAmount,
    dynamic collectedAmount,
    dynamic creditnoteAmount,
    dynamic tipAmount,
    String? netAmount,
    int? createdBy,
    dynamic createdOn,
    int? modifiedBy,
    dynamic modifiedOn,
    dynamic message,
    int? totalRecords,
    dynamic value1,
    dynamic value2,
    dynamic value3,
    dynamic value4,
    dynamic value5,
    dynamic value6,
    dynamic value7,
    dynamic value8,
    dynamic value9,
    dynamic value10,
    dynamic value11,
    dynamic value12,
    dynamic value13,
    dynamic value14,
    dynamic value15,
    dynamic value16,
    POsSale? pOsSale,
    List<OrderLine>? salesInvoiceLines,
    bool? selectedOrderCredit,
    bool? selectedOrderfterReturn,
    String? postVerifiedDate,
    String? modifiedUserID,
    String? modifiedUserName,
    String? orderCompletedUserName,
    String? orderCompletedDate,
    String? floorNo,
    String? postedUserName,
    String? unPostedUserName,
    String? reason,
    String? tableNo,
    String? tax,
    String? taxPerc,
    String? messageId,
    String? mode,
    String? postedUserID,
    String? postedDate,
    String? orderTime,
    String? localId,
    List<ProductLine>? productLines,
    String? flag,
    List<OrderLine>? damageEntryLines,
    bool? selectedOrder,
    String? kotNo,
    String? remainingNetAmount,
    String? invoiceno,
    String? voidNo,
  }) {
    return Orders(
      salesInvoiceId: salesInvoiceId ?? this.salesInvoiceId,
      proformaInvoiceId: proformaInvoiceId ?? this.proformaInvoiceId,
      quoteId: quoteId ?? this.quoteId,
      companyId: companyId ?? this.companyId,
      paxCount: paxCount ?? this.paxCount,
      vflag: vflag ?? this.vflag,
      staffId: staffId ?? this.staffId,
      email: email ?? this.email,
      cancelNo: cancelNo ?? this.cancelNo,
      mobileNo: mobileNo ?? this.mobileNo,
      tableMasterId: tableMasterId ?? this.tableMasterId,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      creditNoteNo: creditNoteNo ?? this.creditNoteNo,
      returnMode: returnMode ?? this.returnMode,
      customerName: customerName ?? this.customerName,
      customerId: customerId ?? this.customerId,
      customerContactId: customerContactId ?? this.customerContactId,
      notes: notes ?? this.notes,
      invoiceTypeId: invoiceTypeId ?? this.invoiceTypeId,
      voucherId: voucherId ?? this.voucherId,
      paymentTermId: paymentTermId ?? this.paymentTermId,
      dueOn: dueOn ?? this.dueOn,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      bankId: bankId ?? this.bankId,
      exRate: exRate ?? this.exRate,
      currencyId: currencyId ?? this.currencyId,
      isPosted: isPosted ?? this.isPosted,
      isCredit: isCredit ?? this.isCredit,
      isCreditNote: isCreditNote ?? this.isCreditNote,
      isCollected: isCollected ?? this.isCollected,
      isActive: isActive ?? this.isActive,
      isRevised: isRevised ?? this.isRevised,
      revisionNo: revisionNo ?? this.revisionNo,
      amount: amount ?? this.amount,
      taxAmount: taxAmount ?? this.taxAmount,
      discount: discount ?? this.discount,
      discountPerc: discountPerc ?? this.discountPerc,
      discountedAmount: discountedAmount ?? this.discountedAmount,
      collectedAmount: collectedAmount ?? this.collectedAmount,
      creditnoteAmount: creditnoteAmount ?? this.creditnoteAmount,
      tipAmount: tipAmount ?? this.tipAmount,
      netAmount: netAmount ?? this.netAmount,
      createdBy: createdBy ?? this.createdBy,
      createdOn: createdOn ?? this.createdOn,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      modifiedOn: modifiedOn ?? this.modifiedOn,
      message: message ?? this.message,
      totalRecords: totalRecords ?? this.totalRecords,
      value1: value1 ?? this.value1,
      value2: value2 ?? this.value2,
      value3: value3 ?? this.value3,
      value4: value4 ?? this.value4,
      value5: value5 ?? this.value5,
      value6: value6 ?? this.value6,
      value7: value7 ?? this.value7,
      value8: value8 ?? this.value8,
      value9: value9 ?? this.value9,
      value10: value10 ?? this.value10,
      value11: value11 ?? this.value11,
      value12: value12 ?? this.value12,
      value13: value13 ?? this.value13,
      value14: value14 ?? this.value14,
      value15: value15 ?? this.value15,
      value16: value16 ?? this.value16,
      pOsSale: pOsSale ?? this.pOsSale,
      salesInvoiceLines: salesInvoiceLines ??
          List<OrderLine>.from(this.salesInvoiceLines ?? []),
      selectedOrderCredit: selectedOrderCredit ?? this.selectedOrderCredit,
      selectedOrderfterReturn:
          selectedOrderfterReturn ?? this.selectedOrderfterReturn,
      postVerifiedDate: postVerifiedDate ?? this.postVerifiedDate,
      modifiedUserID: modifiedUserID ?? this.modifiedUserID,
      modifiedUserName: modifiedUserName ?? this.modifiedUserName,
      orderCompletedUserName:
          orderCompletedUserName ?? this.orderCompletedUserName,
      orderCompletedDate: orderCompletedDate ?? this.orderCompletedDate,
      floorNo: floorNo ?? this.floorNo,
      postedUserName: postedUserName ?? this.postedUserName,
      unPostedUserName: unPostedUserName ?? this.unPostedUserName,
      reason: reason ?? this.reason,
      tableNo: tableNo ?? this.tableNo,
      tax: tax ?? this.tax,
      taxPerc: taxPerc ?? this.taxPerc,
      messageId: messageId ?? this.messageId,
      mode: mode ?? this.mode,
      postedUserID: postedUserID ?? this.postedUserID,
      postedDate: postedDate ?? this.postedDate,
      orderTime: orderTime ?? this.orderTime,
      localId: localId ?? this.localId,
      productLines:
          productLines ?? List<ProductLine>.from(this.productLines ?? []),
      flag: flag ?? this.flag,
      damageEntryLines:
          damageEntryLines ?? List<OrderLine>.from(this.damageEntryLines ?? []),
      selectedOrder: selectedOrder ?? this.selectedOrder,
      kotNo: kotNo ?? this.kotNo,
      remainingNetAmount: remainingNetAmount ?? this.remainingNetAmount,
      invoiceno: invoiceno ?? this.invoiceno,
      voidNo: voidNo ?? this.voidNo,
    );
  }
}

class POsSale {

  POsSale({
    this.posSaleId,
    this.tableMasterId,
    this.salesInvoiceId,
    this.companyId,
    this.paxCount,
    this.isCompleted,
    this.isActive,
    this.kotNo = "",
    this.voidNo = "",
    this.cancelNo,
    this.kot,
    this.createdBy,
    this.createdOn,
    this.modifiedBy,
    this.modifiedOn,
    this.notes,
  });

  factory POsSale.fromJson(Map<String, dynamic> json) => POsSale(
        posSaleId: json["posSaleId"] as int?,
        tableMasterId: json["tableMasterId"] as int?,
        salesInvoiceId: json["salesInvoiceId"] as int?,
        companyId: json["companyId"] as int?,
        paxCount: json["paxCount"] == null ? "" : (json["paxCount"] as dynamic).toString(),
        isCompleted: json["isCompleted"],
        isActive: json["isActive"] as bool?,
        kotNo: json["kotNo"],
        voidNo: json["voidNo"],
        cancelNo: json["cancelNo"],
        kot: json["kot"],
        createdBy: json["createdBy"].toString(),
        createdOn: json["createdOn"] == null
            ? null
            : DateTime.parse(json["createdOn"] as String),
        modifiedBy: json["modifiedBy"],
        modifiedOn: json["modifiedOn"] == null
            ? null
            : DateTime.parse(json["modifiedOn"] as String),
        notes: json["notes"],
      );
  final int? posSaleId;
  final int? tableMasterId;
  final int? salesInvoiceId;
  final int? companyId;
  final String? paxCount;
  final dynamic isCompleted;
  final bool? isActive;
  dynamic kotNo;
  dynamic voidNo;
  final dynamic cancelNo;
  final dynamic kot;
  final String? createdBy;
  final DateTime? createdOn;
  final dynamic modifiedBy;
  final DateTime? modifiedOn;

  dynamic notes;

  Map<String, dynamic> toJson() => {
        "posSaleId": posSaleId,
        "tableMasterId": tableMasterId,
        "salesInvoiceId": salesInvoiceId,
        "companyId": companyId,
        "paxCount": paxCount,
        "isCompleted": isCompleted,
        "isActive": isActive,
        "kotNo": kotNo,
        "voidNo": voidNo,
        "cancelNo": cancelNo,
        "kot": kot,
        "createdBy": createdBy,
        "createdOn": createdOn?.toIso8601String(),
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn?.toIso8601String(),
        "notes": notes,
      };
}
