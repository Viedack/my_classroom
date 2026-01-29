// lib/excel_downloader_web.dart
import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:html' as html;

class ExcelDownloader {
  final String baseUrl; // ej.: http://10.26.231.5:5001
  final http.Client _client;

  ExcelDownloader(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  Uri get _pingUrl => Uri.parse('$baseUrl/ping');
  Uri get _baseDownloadUrl => Uri.parse('$baseUrl/download/excel');

  Uri _buildDownloadUrl(Map<String, String>? queryParams) {
    if (queryParams == null || queryParams.isEmpty) {
      return _baseDownloadUrl;
    }
    // Filtra vacíos por si acaso
    final qp = <String, String>{};
    queryParams.forEach((k, v) {
      final vv = v.trim();
      if (vv.isNotEmpty) qp[k] = vv;
    });
    return _baseDownloadUrl.replace(queryParameters: qp);
  }

  /// Verifica conectividad rápida con el backend
  Future<bool> ping({Duration timeout = const Duration(seconds: 4)}) async {
    try {
      final r = await _client.get(_pingUrl).timeout(timeout);
      return r.statusCode == 200 && r.body.contains('"ok": true');
    } catch (_) {
      return false;
    }
  }

  /// En Web: dispara la descarga con <a download>. El navegador maneja el guardado.
  Future<String> downloadAndOpen({
    Duration timeout = const Duration(seconds: 20),
    bool saveInDocuments = false, // ignorado en Web
    String fallbackFileName = 'Lista_de_asistencia.xlsx',
    Map<String, String>? queryParams, // << NUEVO
  }) async {
    final url = _buildDownloadUrl(queryParams);
    final a = html.AnchorElement(href: url.toString());
    a.download = ''; // usará Content-Disposition si el server lo envía
    a.click();
    return 'Descarga iniciada en el navegador';
  }
}