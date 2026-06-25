import 'package:connectivity_plus/connectivity_plus.dart';
import '../local/local_database.dart';
import '../remote/appwrite_service.dart';
import '../../domain/models/acta.dart';

class ActaRepository {
  final AppwriteService _appwriteService = AppwriteService();

  Future<bool> get isOnline async {
    final result = await Connectivity().checkConnectivity();
    return result.any((c) => c != ConnectivityResult.none);
  }

  Future<Acta> saveActa(Acta acta) async {
    final localActa = acta.copyWith(status: ActaStatus.borrador);
    await LocalDatabase.insertActa(localActa);
    return localActa;
  }

  Future<void> firmarActa(Acta acta) async {
    final firmada = acta.copyWith(status: ActaStatus.firmada);
    await LocalDatabase.updateActa(firmada);
    if (await isOnline) {
      await _syncActa(firmada);
    }
  }

  Future<void> _syncActa(Acta acta) async {
    try {
      await _appwriteService.syncActa(acta);
      await LocalDatabase.markAsSynced(acta.id!);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> syncPending() async {
    if (!(await isOnline)) return;
    final pendings =
        await LocalDatabase.getActasByStatus(ActaStatus.firmada);
    for (final acta in pendings) {
      try {
        await _syncActa(acta);
      } catch (_) {}
    }
  }

  Future<List<Acta>> getAllActas() async {
    return LocalDatabase.getAllActas();
  }
}
