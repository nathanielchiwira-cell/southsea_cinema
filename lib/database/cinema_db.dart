import 'package:path/path.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite/sqflite.dart';

class CinemaDatabase {
  CinemaDatabase._internal();

  static final CinemaDatabase instance = CinemaDatabase._internal();

  static Database? _database;
  
  void setDatabase(Database? db) {
  _database = db;
}

Future<Database> get database async {
  final Database? cachedDatabase = _database;

  if (cachedDatabase != null) {
    return cachedDatabase;
  }

  final Database db = await _initDB('cinema_data.db');
  _database = db;
  return db;
}

Future<Database> _initDB(String fileName) async {
  final String folder = await getDatabasesPath();
  final String filePath = join(folder, fileName);

  final Database db = await openDatabase(
    filePath,
    version: 1,
    onCreate: _createDB,
  );

  return db;
}
Future<void> createTables(Database db, int version) async {
  await db.execute('''
    CREATE TABLE IF NOT EXISTS bookings (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      booking_number INTEGER NOT NULL,
      summary TEXT NOT NULL,
      total REAL NOT NULL,
      date TEXT NOT NULL
    )
  ''');
}

Future<void> _createDB(Database db, int version) async {
  await createTables(db, version);

  await db.insert('bookings', <String, Object?>{
    'booking_number': 1003,
    'summary': '2 x Black Panther (2018)',
    'total': 20.00,
    'date': '18/04/2026 12:45',
  });

  await db.insert('bookings', <String, Object?>{
    'booking_number': 1002,
    'summary': "1 x Marvels's Spider-Man: No Way Home (2021)",
    'total': 12.50,
    'date': '02/03/2026 18:10',
  });

  await db.insert('bookings', <String, Object?>{
    'booking_number': 1001,
    'summary': '3 x Black Panther (2018)',
    'total': 30.00,
    'date': '11/01/2026 13:02',
  });
}
}