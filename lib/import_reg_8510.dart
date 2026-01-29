// lib/import_reg_8510.dart
import 'dart:typed_data';
import 'package:excel/excel.dart';

class ImportResult {
  final int insertados;
  final int saltados;
  final List<String> warnings;

  const ImportResult({
    required this.insertados,
    required this.saltados,
    this.warnings = const [],
  });

  @override
  String toString() =>
      'ImportResult(insertados: $insertados, saltados: $saltados, warnings: $warnings)';
}

Future<ImportResult> importarPlantillaREG8510Bytes(
  Uint8List bytes, {
  required String grupo,
}) async {
  final excel = Excel.decodeBytes(bytes);

  if (excel.tables.isEmpty) {
    return const ImportResult(
      insertados: 0,
      saltados: 0,
      warnings: ['El archivo no contiene hojas.'],
    );
  }

  // Si existe una hoja llamada "REG-8510"/"REG8510" úsala; si no, la primera.
  final String firstKey = excel.tables.keys.first;
  final String regKey = excel.tables.keys.firstWhere(
    (k) => k.trim().toLowerCase() == 'reg-8510' || k.trim().toLowerCase() == 'reg8510',
    orElse: () => firstKey,
  );

  final sheet = excel.tables[regKey];
  if (sheet == null) {
    return ImportResult(
      insertados: 0,
      saltados: 0,
      warnings: ['No se pudo abrir la hoja "$regKey".'],
    );
  }

  if (sheet.rows.isEmpty) {
    return const ImportResult(
      insertados: 0,
      saltados: 0,
      warnings: ['La hoja está vacía.'],
    );
  }

  final headerIndex = _firstNonEmptyRowIndex(sheet.rows);
  if (headerIndex == null) {
    return const ImportResult(
      insertados: 0,
      saltados: 0,
      warnings: ['No se detectaron encabezados.'],
    );
  }

  final headerRow = sheet.rows[headerIndex];
  final headers = <int, String>{};
  for (int c = 0; c < headerRow.length; c++) {
    final h = _cellToString(headerRow[c]).trim();
    if (h.isNotEmpty) headers[c] = _normalize(h);
  }

  if (headers.isEmpty) {
    return const ImportResult(
      insertados: 0,
      saltados: 0,
      warnings: ['Encabezados vacíos.'],
    );
  }

  // Mapea posibles nombres de columna (ajusta a tu plantilla real)
  final expected = <String, List<String>>{
    'matricula': ['matricula', 'id', 'n.control', 'no.control', 'n° control'],
    'nombre': ['nombre', 'alumno', 'estudiante'],
    'apellido': ['apellido', 'apellidos', 'paterno', 'a.paterno'],
    'calificacion': ['calificacion', 'calificación', 'nota', 'score'],
  };

  final colIndex = _resolveColumns(headers, expected);

  final warnings = <String>[];
  expected.forEach((key, _) {
    if (!colIndex.containsKey(key)) warnings.add('Columna no encontrada: $key');
  });

  int insertados = 0;
  int saltados = 0;

  for (int r = headerIndex + 1; r < sheet.rows.length; r++) {
    final row = sheet.rows[r];
    if (_rowIsEmpty(row)) {
      saltados++;
      continue;
    }

    final matricula = _readCell(row, colIndex['matricula']);
    final nombre = _readCell(row, colIndex['nombre']);
    final apellido = _readCell(row, colIndex['apellido']);
    final calificacionStr = _readCell(row, colIndex['calificacion']);

    // Parse de calificación
    double? calificacion;
    if (calificacionStr != null && calificacionStr.isNotEmpty) {
      calificacion = double.tryParse(calificacionStr.replaceAll(',', '.'));
    }

    // Ahora SÍ se usan 'apellido' y 'calificacion' en la validación:
    final hasKeyData =
        (matricula?.isNotEmpty ?? false) ||
        (nombre?.isNotEmpty ?? false) ||
        (apellido?.isNotEmpty ?? false) ||
        (calificacion != null);

    if (!hasKeyData) {
      saltados++;
      continue;
    }

    // TODO: aquí guarda en tu LocalDB con los campos que correspondan.
    // await LocalDB.instance.insertAlumno(
    //   grupo: grupo,
    //   matricula: matricula ?? '',
    //   nombre: nombre ?? '',
    //   apellido: apellido ?? '',
    //   calificacion: calificacion,
    // );

    insertados++;
  }

  return ImportResult(insertados: insertados, saltados: saltados, warnings: warnings);
}

int? _firstNonEmptyRowIndex(List<List<Data?>> rows) {
  for (int i = 0; i < rows.length; i++) {
    if (!_rowIsEmpty(rows[i])) return i;
  }
  return null;
}

bool _rowIsEmpty(List<Data?> row) {
  for (final c in row) {
    final s = _cellToString(c).trim();
    if (s.isNotEmpty) return false;
  }
  return true;
}

String _cellToString(Data? cell) {
  final v = cell?.value;
  if (v == null) return '';
  return v.toString();
}

String _normalize(String s) {
  return s.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
}

Map<String, int> _resolveColumns(Map<int, String> headers, Map<String, List<String>> expected) {
  final result = <String, int>{};
  for (final entry in expected.entries) {
    final campo = entry.key;
    final candidatos = entry.value.map(_normalize).toList();
    int? matchIndex;
    headers.forEach((col, header) {
      if (matchIndex != null) return;
      if (candidatos.contains(header)) matchIndex = col;
    });
    if (matchIndex != null) result[campo] = matchIndex!;
  }
  return result;
}

String? _readCell(List<Data?> row, int? colIndex) {
  if (colIndex == null) return null;
  if (colIndex < 0 || colIndex >= row.length) return null;
  final s = _cellToString(row[colIndex]).trim();
  return s.isEmpty ? null : s;
}
