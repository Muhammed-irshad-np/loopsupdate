
import 'dart:convert';

List<Invoice> invoiceFromJson(String str) =>
    List<Invoice>.from((json.decode(str) as Iterable<dynamic>).map((x) => Invoice.fromJson(x as Map<String, dynamic>)));

String invoiceToJson(List<Invoice> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Invoice {

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
        codeId: json["codeID"] as int?,
        id: json["id"] as String?,
        companyId: json["companyID"] as String?,
        invoiceNo: json["invoiceNo"] as String?,
        vouchersId: json["vouchersId"],
        narration: json["narration"],
        lineNarration: json["lineNarration"],
        paymentTermsId: json["paymentTermsId"],
        projectId: json["projectId"],
        quotationId: json["quotationId"],
        salesPersonId: json["salesPersonId"],
        paymentTermsName: json["paymentTermsName"] as String?,
        salesPersonName: json["salesPersonName"] as String?,
        crCoaId: json["crCOAId"],
        crCoaAccountCode: json["crCOAAccountCode"],
        crCoaAccountName: json["crCOAAccountName"],
        crAmount: json["crAmount"],
        flag: json["flag"] as String?,
        vflag: json["vflag"],
        drCoaId: json["drCOAId"] as String?,
        drCoaAccountCode: json["drCOAAccountCode"],
        drCoaAccountName: json["drCOAAccountName"],
        drAmount: json["drAmount"],
        amount: json["amount"] as String?,
        discounts: json["discounts"],
        taxAmount: json["taxAmount"] as String?,
        netAmount: json["netAmount"] as String?,
        costCenter1Id: json["costCenter1Id"],
        costCenter2Id: json["costCenter2Id"] as String?,
        costCenter3Id: json["costCenter3Id"] as String?,
        costCenter4Id: json["costCenter4Id"],
        shipDate: json["shipDate"],
        shipVia: json["shipVia"],
        requstor: json["requstor"],
        deliveryDate: json["deliveryDate"],
        postedDate: json["postedDate"] == null
            ? null
            : DateTime.parse(json["postedDate"] as String),
        postedUserId: json["postedUserID"] as String?,
        postedUserName: json["postedUserName"] as String?,
        unPostedDate: json["unPostedDate"],
        unPostedUserId: json["unPostedUserID"],
        unPostedUserName: json["unPostedUserName"] as String?,
        postVerifiedDate: json["postVerifiedDate"],
        postVerifiedUserId: json["postVerifiedUserID"],
        postVerifiedUserName: json["postVerifiedUserName"],
        postApprovedDate: json["postApprovedDate"],
        postApprovedUserId: json["postApprovedUserId"] as String?,
        postApprovedUserName: json["postApprovedUserName"],
        modifiedDate: json["modifiedDate"],
        modifiedUserId: json["modifiedUserID"],
        modifiedUserName: json["modifiedUserName"],
        modifiedHistoryId: json["modifiedHistoryID"],
        modifiedHistory: json["modifiedHistory"],
        deleted: json["deleted"] as int?,
        poDate: json["poDate"],
        proformaInvoiceNo: json["proformaInvoiceNo"],
        invoiceType: json["invoiceType"] as String?,
        dueDate:
            json["dueDate"] == null ? null : DateTime.parse(json["dueDate"] as String),
        poNo: json["poNo"],
        bank: json["bank"],
        currency: json["currency"] as String?,
        notes: json["notes"],
        type: json["type"],
        paymentDone: json["paymentDone"],
        exchangeRate: json["exchangeRate"] as int?,
      );
  Invoice({
    this.codeId,
    this.id,
    this.companyId,
    this.invoiceNo,
    this.vouchersId,
    this.narration,
    this.lineNarration,
    this.paymentTermsId,
    this.paymentTermsName,
    this.projectId,
    this.quotationId,
    this.salesPersonId,
    this.salesPersonName,
    this.crCoaId,
    this.crCoaAccountCode,
    this.crCoaAccountName,
    this.crAmount,
    this.flag,
    this.vflag,
    this.drCoaId,
    this.drCoaAccountCode,
    this.drCoaAccountName,
    this.drAmount,
    this.amount,
    this.discounts,
    this.taxAmount,
    this.netAmount,
    this.costCenter1Id,
    this.costCenter2Id,
    this.costCenter3Id,
    this.costCenter4Id,
    this.shipDate,
    this.shipVia,
    this.requstor,
    this.deliveryDate,
    this.postedDate,
    this.postedUserId,
    this.postedUserName,
    this.unPostedDate,
    this.unPostedUserId,
    this.unPostedUserName,
    this.postVerifiedDate,
    this.postVerifiedUserId,
    this.postVerifiedUserName,
    this.postApprovedDate,
    this.postApprovedUserId,
    this.postApprovedUserName,
    this.modifiedDate,
    this.modifiedUserId,
    this.modifiedUserName,
    this.modifiedHistoryId,
    this.modifiedHistory,
    this.deleted,
    this.poDate,
    this.proformaInvoiceNo,
    this.invoiceType,
    this.dueDate,
    this.poNo,
    this.bank,
    this.currency,
    this.notes,
    this.type,
    this.paymentDone,
    this.exchangeRate,
  });

  int? codeId;
  String? id;
  String? companyId;
  String? invoiceNo;
  dynamic vouchersId;
  dynamic narration;
  dynamic lineNarration;
  dynamic paymentTermsId;
  String? paymentTermsName;
  dynamic projectId;
  dynamic quotationId;
  dynamic salesPersonId;
  String? salesPersonName;
  dynamic crCoaId;
  dynamic crCoaAccountCode;
  dynamic crCoaAccountName;
  dynamic crAmount;
  String? flag;
  dynamic vflag;
  String? drCoaId;
  dynamic drCoaAccountCode;
  dynamic drCoaAccountName;
  dynamic drAmount;
  String? amount;
  dynamic discounts;
  String? taxAmount;
  String? netAmount;
  dynamic costCenter1Id;
  String? costCenter2Id;
  String? costCenter3Id;
  dynamic costCenter4Id;
  dynamic shipDate;
  dynamic shipVia;
  dynamic requstor;
  dynamic deliveryDate;
  DateTime? postedDate;
  String? postedUserId;
  String? postedUserName;
  dynamic unPostedDate;
  dynamic unPostedUserId;
  String? unPostedUserName;
  dynamic postVerifiedDate;
  dynamic postVerifiedUserId;
  dynamic postVerifiedUserName;
  dynamic postApprovedDate;
  String? postApprovedUserId;
  dynamic postApprovedUserName;
  dynamic modifiedDate;
  dynamic modifiedUserId;
  dynamic modifiedUserName;
  dynamic modifiedHistoryId;
  dynamic modifiedHistory;
  int? deleted;
  dynamic poDate;
  dynamic proformaInvoiceNo;
  String? invoiceType;
  DateTime? dueDate;
  dynamic poNo;
  dynamic bank;
  String? currency;
  dynamic notes;
  dynamic type;
  dynamic paymentDone;
  int? exchangeRate;

  Map<String, dynamic> toJson() => {
        "codeID": codeId,
        "id": id,
        "companyID": companyId,
        "invoiceNo": invoiceNo,
        "vouchersId": vouchersId,
        "narration": narration,
        "lineNarration": lineNarration,
        "paymentTermsId": paymentTermsId,
        "paymentTermsName": paymentTermsName,
        "projectId": projectId,
        "quotationId": quotationId,
        "salesPersonId": salesPersonId,
        "salesPersonName": salesPersonName,
        "crCOAId": crCoaId,
        "crCOAAccountCode": crCoaAccountCode,
        "crCOAAccountName": crCoaAccountName,
        "crAmount": crAmount,
        "flag": flag,
        "vflag": vflag,
        "drCOAId": drCoaId,
        "drCOAAccountCode": drCoaAccountCode,
        "drCOAAccountName": drCoaAccountName,
        "drAmount": drAmount,
        "amount": amount,
        "discounts": discounts,
        "taxAmount": taxAmount,
        "netAmount": netAmount,
        "costCenter1Id": costCenter1Id,
        "costCenter2Id": costCenter2Id,
        "costCenter3Id": costCenter3Id,
        "costCenter4Id": costCenter4Id,
        "shipDate": shipDate,
        "shipVia": shipVia,
        "requstor": requstor,
        "deliveryDate": deliveryDate,
        "postedDate": postedDate?.toIso8601String(),
        "postedUserID": postedUserId,
        "postedUserName": postedUserName,
        "unPostedDate": unPostedDate,
        "unPostedUserID": unPostedUserId,
        "unPostedUserName": unPostedUserName,
        "postVerifiedDate": postVerifiedDate,
        "postVerifiedUserID": postVerifiedUserId,
        "postVerifiedUserName": postVerifiedUserName,
        "postApprovedDate": postApprovedDate,
        "postApprovedUserId": postApprovedUserId,
        "postApprovedUserName": postApprovedUserName,
        "modifiedDate": modifiedDate,
        "modifiedUserID": modifiedUserId,
        "modifiedUserName": modifiedUserName,
        "modifiedHistoryID": modifiedHistoryId,
        "modifiedHistory": modifiedHistory,
        "deleted": deleted,
        "poDate": poDate,
        "proformaInvoiceNo": proformaInvoiceNo,
        "invoiceType": invoiceType,
        "dueDate": dueDate?.toIso8601String(),
        "poNo": poNo,
        "bank": bank,
        "currency": currency,
        "notes": notes,
        "type": type,
        "paymentDone": paymentDone,
        "exchangeRate": exchangeRate,
      };
}
