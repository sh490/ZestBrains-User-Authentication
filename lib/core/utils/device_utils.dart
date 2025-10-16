import 'dart:io';
// import 'package:firebase_messaging/firebase_messaging.dart';

class DeviceUtils {
  // static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  /// Get a unique device ID
  static Future<String> getDeviceId() async {
    // if (Platform.isAndroid) {
    //   final androidInfo = await _deviceInfo.androidInfo;
    //   return androidInfo.id ?? 'unknown_android_id';
    // } else if (Platform.isIOS) {
    //   final iosInfo = await _deviceInfo.iosInfo;
    //   return iosInfo.identifierForVendor ?? 'unknown_ios_id';
    // }
    return '12345';
  }

  /// Get device type as string
  static String getDeviceType() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'unknown';
  }

  /// Get FCM token for push notifications
  static Future<String> getDeviceToken() async {
    return /*await FirebaseMessaging.instance.getToken() ??*/ 'dhsbchsbhsadsaded';
  }
}
