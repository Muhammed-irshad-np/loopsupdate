import 'package:connectivity_plus/connectivity_plus.dart';

//To check network connection
class NetworkChecker {
  Future<Map<String, dynamic>> get isAvailable async {
    Map<String, dynamic> connectionStatus;
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.mobile) {
      connectionStatus = {"status": true, "connectionType": "mobile"};
      return connectionStatus;
    } else if (connectivityResult == ConnectivityResult.wifi) {
      connectionStatus = {"status": true, "type": "wifi"};
      return connectionStatus;
    } else if (connectivityResult == ConnectivityResult.ethernet) {
      connectionStatus = {"status": true, "type": "ethernet"};
      return connectionStatus;
    } else {
      connectionStatus = {"status": false, "type": null};
      return connectionStatus;
    }
  }
}
