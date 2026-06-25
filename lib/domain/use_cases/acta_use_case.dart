import 'package:flutter_tts/flutter_tts.dart';
import 'package:local_auth/local_auth.dart';
import '../models/acta.dart';
import '../../data/repositories/acta_repository.dart';
import '../../core/platform_channels/device_hash_channel.dart';

class ActaUseCase {
  final FlutterTts _tts = FlutterTts();
  final LocalAuthentication _localAuth = LocalAuthentication();
  final ActaRepository _repository = ActaRepository();

  Future<void> speakActa(Acta acta) async {
    await _tts.setLanguage('es-ES');
    await _tts.setSpeechRate(0.5);

    final votosText =
        acta.votos.entries.map((e) => '${e.key}: ${e.value} votos').join('. ');

    final text =
        'Acta de la JRV número ${acta.jrvId}. $votosText. Votos nulos: ${acta.nulos}. Votos en blanco: ${acta.blanco}.';
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  Future<bool> authenticateForFirma() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      if (!isAvailable) return false;

      return await _localAuth.authenticate(
        localizedReason: 'Autentíquese para firmar el acta electrónicamente',
      );
    } catch (e) {
      return false;
    }
  }

  Future<String?> getDeviceHash() async {
    return DeviceHashChannel.getDeviceHash();
  }

  Future<void> saveActa(Acta acta) async {
    await _repository.saveActa(acta);
  }

  Future<void> firmarActa(Acta acta, String firmaHash, String deviceHash) async {
    final actaFirmada = acta.copyWith(
      firmaHash: firmaHash,
      deviceHash: deviceHash,
      status: ActaStatus.firmada,
    );
    await _repository.firmarActa(actaFirmada);
  }

  Future<void> syncPending() async {
    await _repository.syncPending();
  }

  Future<List<Acta>> getAllActas() async {
    return _repository.getAllActas();
  }
}
