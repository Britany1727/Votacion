import 'package:flutter/services.dart';

class FlashlightChannel {
  static const _channel = MethodChannel('trep/flashlight');

  static Future<bool> turnOn() async {
    try {
      final result = await _channel.invokeMethod<bool>('turnOn');
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> turnOff() async {
    try {
      final result = await _channel.invokeMethod<bool>('turnOff');
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (e) {
      return false;
    }
  }
}
