// lib/excel_downloader_io.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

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

  /// En IO: descarga y guarda en /Documents o /tmp y abre con OpenFilex
  Future<String> downloadAndOpen({
    Duration timeout = const Duration(seconds: 20),
    bool saveInDocuments = true,
    String fallbackFileName = 'Lista_de_asistencia.xlsx',
    Map<String, String>? queryParams,
  }) async {
    final url = _buildDownloadUrl(queryParams);
    final res = await _client.get(url).timeout(timeout);

    if (res.statusCode != 200) {
      throw Exception('Error en descarga: ${res.statusCode}');
    }

    Uint8List bytes = res.bodyBytes;

    // Guardar archivo
    Directory dir;
    if (saveInDocuments) {
      dir = await getApplicationDocumentsDirectory();
    } else {
      dir = await getTemporaryDirectory();
    }

    final filePath = '${dir.path}/$fallbackFileName';
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);

    // Abrir archivo
    await OpenFilex.open(filePath);

    return filePath;
  }
}
