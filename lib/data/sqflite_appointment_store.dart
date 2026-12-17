import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../contract/services.dart';
import '../models/appointment.dart';
import '../variant.dart';

class SqfliteAppointmentStore implements AppointmentStore {
  final DatabaseFactory? factory;
  final String? path;
  Database? _db;

  SqfliteAppointmentStore({this.factory, this.path});

  // Open the database once, then reuse it.
  Future<Database> get _database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = path ?? join(await getDatabasesPath(), 'medibook.db');
    return (factory ?? databaseFactory).openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) {
          return db.execute(
            'CREATE TABLE appointments('
                'id INTEGER PRIMARY KEY AUTOINCREMENT, '
                'doctorId INTEGER, doctorName TEXT, patientName TEXT, '
                'phone TEXT, date TEXT, time TEXT, userEmail TEXT)',
          );
        },
      ),
    );
  }

  @override
  Future<int> insert(Appointment appointment) async {
    final db = await _database;
    final row = appointment.toMap()..remove('id'); // the database sets the id
    return db.insert('appointments', row);
  }

  @override
  Future<List<Appointment>> getAll() async {
    final db = await _database;
    final rows = await db.query(
      'appointments',
      orderBy: sortNewestFirst ? 'date DESC, time DESC' : 'date ASC, time ASC',
    );
    return rows.map(Appointment.fromMap).toList();
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}