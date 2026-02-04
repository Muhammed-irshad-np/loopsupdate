
import 'dart:convert';

List<Quote> quoteFromJson(String str) =>
    List<Quote>.from((json.decode(str) as Iterable<dynamic>).map((x) => Quote.fromJson(x as Map<String, dynamic>)));

String quoteToJson(List<Quote> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Quote {

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
        quoteApproveNo: json["quoteApproveNo"],
        codeId: json["codeID"] as int?,
        id: json["id"] as String?,
        companyId: json["companyID"] as String?,
        quoteNo: json["quoteNo"] as String?,
        amd: json["amd"] as int?,
        amdno: json["amdno"] as int?,
        paymentTermsId: json["paymentTermsId"],
        paymentTermsName: json["paymentTermsName"],
        salesPersonId: json["salesPersonId"],
        salesPersonName: json["salesPersonName"] as String?,
        shipVia: json["shipVia"],
        shippingAc: json["shippingAc"],
        shipTo: json["shipTo"],
        requisitionNumber: json["requisitionNumber"],
        amount: json["amount"] as String?,
        discounts: json["discounts"],
        taxAmount: json["taxAmount"] as String?,
        netAmount: json["netAmount"] as String?,
        costCenter1Id: json["costCenter1Id"] as String?,
        costCenter2Id: json["costCenter2Id"],
        costCenter3Id: json["costCenter3Id"] as String?,
        costCenter4Id: json["costCenter4Id"],
        postedDate: DateTime.parse(json["postedDate"] as String),
        postedUserId: json["postedUserID"],
        postedUserName: json["postedUserName"],
        unPostedDate: json["unPostedDate"],
        unPostedUserId: json["unPostedUserID"],
        unPostedUserName: json["unPostedUserName"],
        postVerifiedDate: json["postVerifiedDate"],
        postVerifiedUserId: json["postVerifiedUserID"],
        postVerifiedUserName: json["postVerifiedUserName"],
        postApprovedDate: json["postApprovedDate"],
        postApprovedUserId: json["postApprovedUserId"],
        postApprovedUserName: json["postApprovedUserName"],
        modifiedDate: json["modifiedDate"],
        modifiedUserId: json["modifiedUserID"],
        modifiedUserName: json["modifiedUserName"],
        modifiedHistoryId: json["modifiedHistoryID"] as String?,
        modifiedHistory: json["modifiedHistory"],
        deleted: json["deleted"] as int?,
        currency: json["currency"],
        notes: json["notes"],
        type: json["type"],
        flag: json["flag"] as String?,
        vflag: json["vflag"],
      );
  Quote({
    this.quoteApproveNo,
    this.codeId,
    this.id,
    this.companyId,
    this.quoteNo,
    this.amd,
    this.amdno,
    this.paymentTermsId,
    this.paymentTermsName,
    this.salesPersonId,
    this.salesPersonName,
    this.shipVia,
    this.shippingAc,
    this.shipTo,
    this.requisitionNumber,
    this.amount,
    this.discounts,
    this.taxAmount,
    this.netAmount,
    this.costCenter1Id,
    this.costCenter2Id,
    this.costCenter3Id,
    this.costCenter4Id,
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
    this.currency,
    this.notes,
    this.type,
    this.flag,
    this.vflag,
  });

  dynamic quoteApproveNo;
  int? codeId;
  String? id;
  String? companyId;
  String? quoteNo;
  int? amd;
  int? amdno;
  dynamic paymentTermsId;
  dynamic paymentTermsName;
  dynamic salesPersonId;
  String? salesPersonName;
  dynamic shipVia;
  dynamic shippingAc;
  dynamic shipTo;
  dynamic requisitionNumber;
  String? amount;
  dynamic discounts;
  String? taxAmount;
  String? netAmount;
  String? costCenter1Id;
  dynamic costCenter2Id;
  String? costCenter3Id;
  dynamic costCenter4Id;
  DateTime? postedDate;
  dynamic postedUserId;
  dynamic postedUserName;
  dynamic unPostedDate;
  dynamic unPostedUserId;
  dynamic unPostedUserName;
  dynamic postVerifiedDate;
  dynamic postVerifiedUserId;
  dynamic postVerifiedUserName;
  dynamic postApprovedDate;
  dynamic postApprovedUserId;
  dynamic postApprovedUserName;
  dynamic modifiedDate;
  dynamic modifiedUserId;
  dynamic modifiedUserName;
  String? modifiedHistoryId;
  dynamic modifiedHistory;
  int? deleted;
  dynamic currency;
  dynamic notes;
  dynamic type;
  String? flag;
  dynamic vflag;

  Map<String, dynamic> toJson() => {
        "quoteApproveNo": quoteApproveNo,
        "codeID": codeId,
        "id": id,
        "companyID": companyId,
        "quoteNo": quoteNo,
        "amd": amd,
        "amdno": amdno,
        "paymentTermsId": paymentTermsId,
        "paymentTermsName": paymentTermsName,
        "salesPersonId": salesPersonId,
        "salesPersonName": salesPersonName,
        "shipVia": shipVia,
        "shippingAc": shippingAc,
        "shipTo": shipTo,
        "requisitionNumber": requisitionNumber,
        "amount": amount,
        "discounts": discounts,
        "taxAmount": taxAmount,
        "netAmount": netAmount,
        "costCenter1Id": costCenter1Id,
        "costCenter2Id": costCenter2Id,
        "costCenter3Id": costCenter3Id,
        "costCenter4Id": costCenter4Id,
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
        "currency": currency,
        "notes": notes,
        "type": type,
        "flag": flag,
        "vflag": vflag,
      };
}
