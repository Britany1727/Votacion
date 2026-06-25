import '../../core/sensors/accelerometer_service.dart';
import '../../core/blur_detector/blur_detector.dart';
import '../../core/platform_channels/flashlight_channel.dart';

class PhotoUseCase {
  final AccelerometerService _accelerometerService = AccelerometerService();

  void startStabilityMonitoring() {
    _accelerometerService.startListening();
  }

  void stopStabilityMonitoring() {
    _accelerometerService.stopListening();
  }

  bool get isDeviceStable => _accelerometerService.isStable;

  Future<bool> turnOnFlash() => FlashlightChannel.turnOn();
  Future<bool> turnOffFlash() => FlashlightChannel.turnOff();

  Future<bool> isPhotoBlurred(String imagePath) {
    return BlurDetector.isBlurred(imagePath);
  }
}
