import 'dart:convert';

class BankModel {

  BankModel({
    required this.bankId,
    required this.companyId,
    required this.accountTitle,
    required this.accountNo,
    required this.bankName,
    required this.branchName,
    this.branchAddress,
    required this.shortName,
    required this.currencyId,
    required this.countryId,
    required this.isActive,
    required this.isDefault,
    required this.showInPOS,
    required this.coaId,
    required this.createdBy,
    required this.createdOn,
    required this.modifiedBy,
    this.modifiedOn,
    this.message,
    required this.totalRecords,
  });

  factory BankModel.fromJson(Map<String, dynamic> json) => BankModel(
        bankId: (json["bankId"] as int?) ?? 0,
        companyId: (json["companyId"] as int?) ?? 0,
        accountTitle: (json["accountTitle"] as String?) ?? "",
        accountNo: (json["accountNo"] as String?) ?? "",
        bankName: (json["bankName"] as String?) ?? "",
        branchName: (json["branchName"] as String?) ?? "",
        branchAddress: json["branchAddress"] as String?,
        shortName: (json["shortName"] as String?) ?? "",
        currencyId: (json["currencyId"] as int?) ?? 0,
        countryId: (json["countryId"] as int?) ?? 0,
        isActive: (json["isActive"] as bool?) ?? false,
        isDefault: (json["isDefault"] as bool?) ?? false,
        showInPOS: (json["showInPOS"] as bool?) ?? false,
        coaId: (json["coaId"] as int?) ?? 0,
        createdBy: (json["createdBy"] as int?) ?? 0,
        createdOn: (json["createdOn"] as String?) ?? "",
        modifiedBy: (json["modifiedBy"] as int?) ?? 0,
        modifiedOn: json["modifiedOn"] as String?,
        message: json["message"] as String?,
        totalRecords: (json["totalRecords"] as int?) ?? 0,
      );
  final int bankId;
  final int companyId;
  final String accountTitle;
  final String accountNo;
  final String bankName;
  final String branchName;
  final String? branchAddress;
  final String shortName;
  final int currencyId;
  final int countryId;
  final bool isActive;
  final bool isDefault;
  final bool showInPOS;
  final int coaId;
  final int createdBy;
  final String createdOn;
  final int modifiedBy;
  final String? modifiedOn;
  final String? message;
  final int totalRecords;

  Map<String, dynamic> toJson() => {
        "bankId": bankId,
        "companyId": companyId,
        "accountTitle": accountTitle,
        "accountNo": accountNo,
        "bankName": bankName,
        "branchName": branchName,
        "branchAddress": branchAddress,
        "shortName": shortName,
        "currencyId": currencyId,
        "countryId": countryId,
        "isActive": isActive,
        "isDefault": isDefault,
        "showInPOS": showInPOS,
        "coaId": coaId,
        "createdBy": createdBy,
        "createdOn": createdOn,
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn,
        "message": message,
        "totalRecords": totalRecords,
      };
}

List<BankModel> bankModelFromJson(String str) =>
    List<BankModel>.from((json.decode(str) as List<dynamic>).map((x) => BankModel.fromJson(x as Map<String, dynamic>)));
