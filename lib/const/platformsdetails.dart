import 'dart:io';

 

class AppInfoService {
  static String packageName = "com.postersforb.BB";
  static final String clientType = Platform.isAndroid ? 'ANDROID' : 'IOS';
  static const String clientVersion = "42";
  static const String clientVersionCode = "95";


//  static String   versionCode = "95";

// Future<void> getAppVersion() async {  
   
//  PackageInfo packageInfo = await PackageInfo.fromPlatform();

// String appName = packageInfo.appName;
// String packageName = packageInfo.packageName;
// String version = packageInfo.version;
// String buildNumber = packageInfo.buildNumber;  // 10
//   versionCode =version+buildNumber ;
//   print("Version: $version+$buildNumber");
// }


}