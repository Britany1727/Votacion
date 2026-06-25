import 'package:appwrite/appwrite.dart';
import '../../domain/models/acta.dart';
import '../../domain/models/veedor.dart';
import '../../domain/models/jrv.dart';

class AppwriteService {
  late final Databases _databases;

  AppwriteService() {
    final client = Client(
      endPoint: 'https://cloud.appwrite.io/v1',
      selfSigned: true,
    )..setProject('trep-project-id');
    _databases = Databases(client);
  }

  Future<Veedor?> loginWithCedula(String cedula) async {
    try {
      final result = await _databases.listDocuments(
        databaseId: 'trep_db',
        collectionId: 'veedores',
        queries: [Query.equal('cedula', cedula)],
      );
      if (result.documents.isNotEmpty) {
        return Veedor.fromJson(result.documents.first.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<JRV?> getJRVById(String jrvId) async {
    try {
      final result = await _databases.getDocument(
        databaseId: 'trep_db',
        collectionId: 'jrv',
        documentId: jrvId,
      );
      return JRV.fromJson(result.data);
    } catch (e) {
      return null;
    }
  }

  Future<Acta?> uploadActa(Acta acta) async {
    try {
      final result = await _databases.createDocument(
        databaseId: 'trep_db',
        collectionId: 'actas',
        documentId: 'unique()',
        data: acta.toJson(),
      );
      return Acta.fromJson(result.data);
    } catch (e) {
      return null;
    }
  }

  Future<void> syncActa(Acta acta) async {
    try {
      if (acta.id != null) {
        await _databases.updateDocument(
          databaseId: 'trep_db',
          collectionId: 'actas',
          documentId: acta.id!,
          data: acta.toJson(),
        );
      } else {
        await _databases.createDocument(
          databaseId: 'trep_db',
          collectionId: 'actas',
          documentId: 'unique()',
          data: acta.toJson(),
        );
      }
    } catch (e) {
      rethrow;
    }
  }
}
