import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/sensor.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static const _tabel = 'pembacaan_sensor';
  Future<Database>? _db;
  Future<Database> get database => _db ??= _init();

  Future<Database> _init() async => openDatabase(
        join(await getDatabasesPath(), 'peringatan_dini.db'),
        version: 1,
        onCreate: (db, v) => db.execute('''
          CREATE TABLE $_tabel (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            jenis_sensor TEXT NOT NULL,
            nilai REAL NOT NULL,
            lokasi_pos TEXT NOT NULL,
            waktu TEXT NOT NULL
          )'''),
      );

  Future<int> tambah(PembacaanSensor p) async =>
      (await database).insert(_tabel, p.toMap());

  Future<List<PembacaanSensor>> ambilSemua() async =>
      (await (await database).query(_tabel, orderBy: 'waktu DESC, id DESC'))
          .map(PembacaanSensor.fromMap)
          .toList();

  Future<int> ubahNilai(int id, double nilai) async => (await database)
      .update(_tabel, {'nilai': nilai}, where: 'id = ?', whereArgs: [id]);

  Future<int> hapus(int id) async =>
      (await database).delete(_tabel, where: 'id = ?', whereArgs: [id]);
}