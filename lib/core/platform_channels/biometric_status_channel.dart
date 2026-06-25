import 'package:flutter/services.dart';

class BiometricStatusChannel {
  static const _channel = MethodChannel('trep/biometric_status');

  static Future<Map<String, dynamic>> getBiometricStatus() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>('getBiometricStatus');
      if (result == null) {
        return {
          'isAvailable': false,
          'isEnrolled': false,
          'hasBackup': false,
          'error': 'No response from native',
        };
      }
      return result.cast<String, dynamic>();
    } on MissingPluginException {
      return {
        'isAvailable': false,
        'isEnrolled': false,
        'hasBackup': false,
        'error': 'Channel not implemented',
      };
    } catch (e) {
      return {
        'isAvailable': false,
        'isEnrolled': false,
        'hasBackup': false,
        'error': e.toString(),
      };
    }
  }
}
