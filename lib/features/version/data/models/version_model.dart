
import 'dart:convert';

VersionDetails versionDetailsFromJson(String str) =>
    VersionDetails.fromJson(json.decode(str) as Map<String, dynamic>);

String versionDetailsToJson(VersionDetails data) => json.encode(data.toJson());

class VersionDetails {

  factory VersionDetails.fromJson(Map<String, dynamic> json) => VersionDetails(
      id: json["id"] as String?,
      version: json["version"] as String?,
      force: json["force"] as String?,
      updateMessage: json["updateMessage"] as String?,
      appLink: json["appLink"] as String?,
      minVersion: json["minVersion"] as String?,
      type: json["type"] as String?,
      updateDate: json["updateDate"] as String?,);
  VersionDetails({
    this.id,
    this.version,
    this.force,
    this.updateMessage,
    this.appLink,
    this.minVersion,
    this.type,
    this.updateDate,
  });

  String? id;
  String? version;
  String? force;
  String? updateMessage;
  String? appLink;
  String? minVersion;
  String? type;
  String? updateDate;

  Map<String, dynamic> toJson() => {
        "id": id,
        "version": version,
        "force": force,
        "updateMessage": updateMessage,
        "appLink": appLink,
        "minVersion": minVersion,
        "type": type,
        "updateDate": updateDate,
      };
}
