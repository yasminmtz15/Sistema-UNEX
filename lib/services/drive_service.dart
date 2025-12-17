import 'dart:typed_data';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class DriveService {
  
  // Obtener cliente autenticado
  Future<drive.DriveApi> _getDriveApi() async {
    final session = Supabase.instance.client.auth.currentSession;
    final String? googleAccessToken = session?.providerToken;

    if (googleAccessToken == null) {
      throw 'No se encontró el token de Google. Reinicia sesión.';
    }

    final authClient = authenticatedClient(
      http.Client(),
      AccessCredentials(
        AccessToken(
          'Bearer',
          googleAccessToken,
          DateTime.now().add(const Duration(hours: 1)).toUtc(),
        ),
        null,
        ['https://www.googleapis.com/auth/drive.file'],
      ),
    );

    return drive.DriveApi(authClient);
  }

  // SUBIR ARCHIVO (Directo a un ID específico)
  Future<String?> uploadFileToDrive(String fileName, Uint8List fileBytes, String targetFolderId) async {
    try {
      final driveApi = await _getDriveApi();

      final driveFile = drive.File();
      driveFile.name = fileName;
      // AQUÍ LA CLAVE: Le decimos el ID exacto de la carpeta destino
      driveFile.parents = [targetFolderId]; 

      final media = drive.Media(
        Stream.fromIterable([fileBytes]),
        fileBytes.length,
      );

      final result = await driveApi.files.create(
        driveFile,
        uploadMedia: media,
      );

      return result.id;
    } catch (e) {
      print('Error en DriveService: $e');
      rethrow;
    }
  }
}