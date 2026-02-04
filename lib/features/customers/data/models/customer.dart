import 'dart:convert';

List<Customer> customerFromJson(String str) =>
    List<Customer>.from((json.decode(str) as Iterable<dynamic>).map((x) => Customer.fromJson(x as Map<String, dynamic>)));

String customerToJson(List<Customer> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Customer {

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        customerId: json["customerId"]?.toString() ?? "",
        countryID: json["countryID"]?.toString(),
        companyId: json["companyId"]?.toString(),
        customerName: json["customerName"] as String?,
        address1: json["address1"] as String?,
        address2: json["address2"] as String?,
        state: json["state"] as String?,
        city: json["city"] as String?,
        emailId: json["emailId"] as String?,
        telePhoneNo: json["telePhoneNo"] as String?,
        mobileNo: json["mobileNo"] as String?,
        taxRegistrationNo: json["taxRegistrationNo"] as String?,
        postalCode: json["postalCode"] as String?,
        isPublic: json["isPublic"] as bool?,
        isActive: json["isActive"] as bool?,
        isDocAvailable: json["isDocAvailable"] as bool?,
        createdBy: json["createdBy"] as int?,
        createdOn: json["createdOn"] as String?,
        modifiedBy: json["modifiedBy"] as int?,
        modifiedOn: json["modifiedOn"] as String?,
        currencyId: json["currencyId"] as int?,
        message: json["message"],
        totalRecords: json["totalRecords"] as int?,
      );
  Customer({
    this.customerId = "",
    this.countryID,
    this.companyId,
    this.customerName,
    this.address1,
    this.address2,
    this.state,
    this.city,
    this.emailId,
    this.telePhoneNo,
    this.mobileNo,
    this.taxRegistrationNo,
    this.postalCode,
    this.isPublic,
    this.isActive,
    this.isDocAvailable,
    this.createdBy,
    this.createdOn,
    this.modifiedBy,
    this.modifiedOn,
    this.currencyId,
    this.message,
    this.totalRecords,
  });

  String customerId;
  String? countryID;
  String? companyId;
  String? customerName;
  String? address1;
  String? address2;
  String? state;
  String? city;
  String? emailId;
  String? telePhoneNo;
  String? mobileNo;
  String? taxRegistrationNo;
  String? postalCode;
  bool? isPublic;
  bool? isActive;
  bool? isDocAvailable;
  int? createdBy;
  String? createdOn;
  int? modifiedBy;
  String? modifiedOn;
  int? currencyId;
  dynamic message;
  int? totalRecords;
  Map<String, dynamic> toJson() => {
        "customerId": int.tryParse(customerId),
        "countryID": int.tryParse(countryID ?? "0"),
        "companyId": int.tryParse(companyId ?? "0"),
        "customerName": customerName,
        "address1": address1,
        "address2": address2,
        "state": state,
        "city": city ?? "",
        "emailId": emailId,
        "telePhoneNo": telePhoneNo ?? "",
        "mobileNo": mobileNo,
        "taxRegistrationNo": taxRegistrationNo,
        "postalCode": postalCode,
        "isPublic": isPublic,
        "isActive": isActive,
        "isDocAvailable": isDocAvailable,
        "createdBy": int.tryParse(createdBy.toString()),
        "createdOn": createdOn ?? "",
        "modifiedBy": int.tryParse(modifiedBy.toString()) ?? 0,
        "modifiedOn": modifiedOn,
        "currencyId": int.tryParse(currencyId.toString()) ?? 0,
        "message": message,
        "totalRecords": int.tryParse(totalRecords.toString()) ?? 0,
      };
}
