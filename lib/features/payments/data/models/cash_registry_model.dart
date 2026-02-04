
// CashRegistry CashRegistryFromJson(String str) =>
//     CashRegistry.fromJson(json.decode(str));

// String CashRegistryToJson(CashRegistry data) => json.encode(data.toJson());

class CashRegistry {

  CashRegistry({
    this.id,
    this.companyId,
    this.registerId,
    this.postedDate,
    this.postedUserId,
    this.postedUserName,
  });
  dynamic id;
  String? companyId;
  String? registerId;
  String? postedDate;
  String? postedUserId;
  String? postedUserName;

  // factory CashRegistry.fromJson(Map<String, dynamic> json) => CashRegistry(
  //       id: json["id"],
  //       companyId: json["companyID"],
  //       registerId: json["registerID"],
  //       postedDate: json["postedDate"],
  //       postedUserId: json["postedUserID"],
  //       postedUserName: json["postedUserName"],
  //     );

  Map<String, dynamic> toJson() => {
        "id": id,
        "companyID": companyId,
        "registerID": registerId,
        "postedDate": postedDate,
        "postedUserID": postedUserId,
        "postedUserName": postedUserName,
      };
}
