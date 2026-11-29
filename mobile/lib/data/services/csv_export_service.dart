import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/config.dart';
import 'token_storage.dart';

class CsvExportService {
  CsvExportService({TokenStorage? storage, http.Client? client})
      : _storage = storage ?? TokenStorage(),
        _client = client ?? http.Client();

  final TokenStorage _storage;
  final http.Client _client;

  Future<void> exportAndShare() async {
    final token = await _storage.readToken();
    if (token == null) throw Exception('Non authentifié');

    final response = await _client.get(
      Uri.parse('${AppConfig.apiBaseUrl}/history/export.csv'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Erreur export (${response.statusCode})');
    }

    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'historique.csv'));
    await file.writeAsBytes(response.bodyBytes);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: 'Mon historique Product Scanner',
    );
  }
}