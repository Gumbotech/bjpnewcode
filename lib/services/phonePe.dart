 
import 'dart:convert';
import 'package:bjpnew/const/platformsdetails.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PhonePe {
  final String packageId;
  // final int amount;
  final String paymentFlow;
  final String? targetApp;

  const PhonePe({
    // required this.amount,
    required this.packageId,
    required this.paymentFlow,
    required this.targetApp,
  });

  Future<String> getResponse() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');
    final String? userId = prefs.getString('userId');
    final String? deviceId = prefs.getString('deviceId');
    print("deviceid for premium phonepe");
     
    final body = jsonEncode({
      'packageId': this.packageId,
      'paymentFlow': this.paymentFlow,
      'targetApp': this.targetApp,
    });

    final url = Uri.parse(
        'https://backend.designboxconsuting.com/poster/subscription/v1/subscriptions');
    print("respons3 id");
    final response = await http.post(url,
        headers: <String, String>{
      'Content-Type': 'application/json',
      'TOKEN': token ?? '',
      'app-user-id': userId ?? ' ',
      "DEVICE_ID": deviceId ?? '',
      "CLIENT_VERSION": AppInfoService.clientVersion,
      "CLIENT_TYPE": "ANDROID",
       "CLIENT_VERSION_CODE": AppInfoService.clientVersionCode,
      "package-name": AppInfoService.packageName
    },
        body: body);
    final status = response.statusCode;
    // print("xvyzawe");
    if (status != 200) {
      throw Exception('http.post error: statusCode= $status');
    }
    final responseBody = jsonDecode(response.body);
    // print("xvywsuwuw8");
    return responseBody['data']['phonePe']['redirectUrl'];
  }
}
