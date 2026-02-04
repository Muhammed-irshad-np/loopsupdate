import 'dart:convert';

import 'package:f2cflutter/features/notifications/data/datasources/notification_datasource.dart';

List<Notifications> notificationsFromJson(String str) =>
    List<Notifications>.from(
        (json.decode(str) as Iterable<dynamic>).map((x) => Notifications.fromJson(x as Map<String, dynamic>)),);

String notificationsToJson(List<Notifications> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Notifications {

  factory Notifications.fromJson(Map<String, dynamic> json) => Notifications(
        id: json["id"].toString(),
        companyId: json["companyID"].toString(),
        type: json["type"].toString(),
        userId: json["userId"].toString(),
        nDate: json["nDate"].toString(),
        message: json["message"].toString(),
        isopen: json["isopen"].toString(),
        isread: json["isread"].toString(),
        vflag: json["vFlag"].toString(),
        flag: json["flag"].toString(),
        postedDate: json["postedDate"].toString(),
        postedUserId: json["postedUserID"].toString(),
        postedUserName: json["postedUserName"].toString(),
        unPostedDate: json["unPostedDate"].toString(),
        unPostedUserId: json["unPostedUserID"].toString(),
        unPostedUserName: json["unPostedUserName"].toString(),
        postVerifiedDate: json["postVerifiedDate"].toString(),
        postVerifiedUserId: json["postVerifiedUserID"].toString(),
        postVerifiedUserName: json["postVerifiedUserName"].toString(),
        postApprovedDate: json["postApprovedDate"].toString(),
        postApprovedUserId: json["postApprovedUserId"].toString(),
        postApprovedUserName: json["postApprovedUserName"].toString(),
        modifiedDate: json["modifiedDate"].toString(),
        modifiedUserId: json["modifiedUserID"].toString(),
        modifiedUserName: json["modifiedUserName"].toString(),
        modifiedHistoryId: json["modifiedHistoryID"].toString(),
        modifiedHistory: json["modifiedHistory"].toString(),
        deleted: json["deleted"].toString(),
        table: json["table"].toString(),
        field: json["field"].toString(),
        lineId: json["lineId"].toString(),
        value: json["value"].toString(),
      );
  factory Notifications.fromMapFromDB(Map<String, dynamic> json) {
    final Notifications data = Notifications(
      id: json[NotificationDao.id] as String?,
    );
    return data;
  }
  Notifications({
    this.id,
    this.companyId,
    this.type,
    this.userId,
    this.nDate,
    this.message,
    this.isopen,
    this.isread,
    this.vflag,
    this.flag,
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
    this.table,
    this.field,
    this.lineId,
    this.value,
  });

  String? id;
  String? companyId;
  String? type;
  String? userId;
  String? nDate;
  String? message;
  String? isopen;
  String? isread;
  String? vflag;
  dynamic flag;
  String? postedDate;
  String? postedUserId;
  String? postedUserName;
  dynamic unPostedDate;
  dynamic unPostedUserId;
  dynamic unPostedUserName;
  dynamic postVerifiedDate;
  dynamic postVerifiedUserId;
  dynamic postVerifiedUserName;
  dynamic postApprovedDate;
  dynamic postApprovedUserId;
  dynamic postApprovedUserName;
  String? modifiedDate;
  dynamic modifiedUserId;
  dynamic modifiedUserName;
  dynamic modifiedHistoryId;
  dynamic modifiedHistory;
  String? deleted;
  dynamic table;
  String? field;
  String? lineId;
  String? value;

  Map<String, dynamic> toJson() => {
        "id": id,
        "companyID": companyId,
        "type": type,
        "userID": userId,
        "nDate": nDate,
        "message": message,
        "isopen": isopen,
        "isread": isread,
        "vflag": vflag,
        "flag": flag,
        "postedDate": postedDate,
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
        "table": table,
        "field": field,
        "lineID": lineId,
        "value": value,
      };
  Map<String, dynamic> toMapToDb() => {NotificationDao.id: id};

  Notifications copyWith({String? id}) {
    return Notifications(
      id: id ?? this.id,
    );
  }
}
