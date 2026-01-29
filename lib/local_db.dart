import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalDB {
  static Database? _db;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'my_classroom.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE alumnos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            matricula TEXT UNIQUE,
            nombre TEXT,
            grupo TEXT
          );
        ''');

        await db.execute('''
          CREATE TABLE asistencias(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            alumnoId INTEGER,
            fecha TEXT,
            estado TEXT,
            origen TEXT,
            UNIQUE(alumnoId, fecha) ON CONFLICT REPLACE
          );
        ''');

        await db.execute('CREATE INDEX idx_asistencias_fecha ON asistencias(fecha);');
        await db.execute('CREATE INDEX idx_asistencias_alumno ON asistencias(alumnoId);');
      },
    );
    return _db!;
  }

  static Future<int> upsertAlumno({
    required String matricula,
    required String nombre,
    String? grupo,
  }) async {
    final db = await instance;

    await db.insert('alumnos', {
      'matricula': matricula,
      'nombre': nombre,
      'grupo': grupo
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    final rows = await db.query(
      'alumnos',
      columns: ['id'],
      where: 'matricula = ?',
      whereArgs: [matricula],
      limit: 1,
    );

    final id = rows.first['id'] as int;

    await db.update('alumnos', {
      'nombre': nombre,
      'grupo': grupo
    }, where: 'id = ?', whereArgs: [id]);

    return id;
  }

  static Future<void> upsertAsistencia({
    required int alumnoId,
    required String fecha,
    required String estado,
    String origen = 'excel',
  }) async {
    final db = await instance;
    await db.insert('asistencias', {
      'alumnoId': alumnoId,
      'fecha': fecha,
      'estado': estado,
      'origen': origen,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<int> countAlumnos() async {
    final db = await instance;
    final x = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM alumnos'));
    return x ?? 0;
  }
}
