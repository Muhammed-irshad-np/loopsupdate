
import 'dart:convert';

List<UserRights> userRightsFromJson(String str) =>
    List<UserRights>.from((json.decode(str) as List<dynamic>).map((x) => UserRights.fromJson(x as Map<String, dynamic>)));

String userRightsToJson(List<UserRights> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class UserRights {

  UserRights({
    this.menuId,
    this.createAllowed,
    this.deleteAllowed,
    this.editAllowed,
    this.viewAllowed,
    this.controllerName,
    this.actionName,
    this.menuName,
    this.moduleId,
    this.moduleName,
    this.moduleSortOrder,
    this.menuSortOrder,
    this.companyId,
  });

  factory UserRights.fromJson(Map<String, dynamic> json) => UserRights(
        menuId: json["menuID"] as int?,
        createAllowed: json["createAllowed"] as bool?,
        deleteAllowed: json["deleteAllowed"] as bool?,
        editAllowed: json["editAllowed"] as bool?,
        viewAllowed: json["viewAllowed"] as bool?,
        controllerName: json["controllerName"] as String?,
        actionName: json["actionName"] as String?,
        menuName: json["menuName"] as String?,
        moduleId: json["moduleID"] as int?,
        moduleName: json["moduleName"] as String?,
        moduleSortOrder: json["moduleSortOrder"] as int?,
        menuSortOrder: json["menuSortOrder"] as int?,
        companyId: json["companyId"] as int?,
      );
  final int? menuId;
  final bool? createAllowed;
  final bool? deleteAllowed;
  final bool? editAllowed;
  final bool? viewAllowed;
  final String? controllerName;
  final String? actionName;
  final String? menuName;
  final int? moduleId;
  final String? moduleName;
  final int? moduleSortOrder;
  final int? menuSortOrder;
  final int? companyId;

  Map<String, dynamic> toJson() => {
        "menuID": menuId,
        "createAllowed": createAllowed,
        "deleteAllowed": deleteAllowed,
        "editAllowed": editAllowed,
        "viewAllowed": viewAllowed,
        "controllerName": controllerName,
        "actionName": actionName,
        "menuName": menuName,
        "moduleID": moduleId,
        "moduleName": moduleName,
        "moduleSortOrder": moduleSortOrder,
        "menuSortOrder": menuSortOrder,
        "companyId": companyId,
      };
}
