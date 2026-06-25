import 'package:local_auth/local_auth.dart';
import '../models/veedor.dart';
import '../../data/remote/appwrite_service.dart';
import '../../core/platform_channels/biometric_status_channel.dart';

class AuthUseCase {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final AppwriteService _appwriteService = AppwriteService();

  Future<Map<String, dynamic>> getBiometricStatus() async {
    return BiometricStatusChannel.getBiometricStatus();
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      if (!isAvailable) return false;

      final result = await _localAuth.authenticate(
        localizedReason: 'Autenticación biométrica requerida',
      );
      return result;
    } catch (e) {
      return false;
    }
  }

  Future<Veedor?> loginWithCedula(String cedula) async {
    return _appwriteService.loginWithCedula(cedula);
  }
}
