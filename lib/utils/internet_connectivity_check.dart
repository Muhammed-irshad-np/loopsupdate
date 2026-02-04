import 'package:connectivity_plus/connectivity_plus.dart';

//To check network connection
class NetworkChecker {
  Future<Map<dynamic, dynamic>> get isAvailable async {
    Map<String, dynamic> connectionStatus;
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.mobile) {
      connectionStatus = <String, dynamic>{"status": true, "connectionType": "mobile"};
      return connectionStatus;
    } else if (connectivityResult == ConnectivityResult.wifi) {
      connectionStatus = <String, dynamic>{"status": true, "type": "wifi"};
      return connectionStatus;
    } else if (connectivityResult == ConnectivityResult.ethernet) {
      connectionStatus = <String, dynamic>{"status": true, "type": "ethernet"};
      return connectionStatus;
    } else {
      connectionStatus = <String, dynamic>{"status": false, "type": null};
      return connectionStatus;
    }
  }
}
