import 'package:flutter/services.dart';

class DeviceHashChannel {
  static const _channel = MethodChannel('trep/device_hash');

  static Future<String?> getDeviceHash() async {
    try {
      final result = await _channel.invokeMethod<String>('getDeviceHash');
      return result;
    } on MissingPluginException {
      return null;
    } catch (e) {
      return null;
    }
  }
}
