import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._();

  DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await openDatabase(
      join(
        await getDatabasesPath(),
        'stonedge_v4.db',
      ),

      version: 4,

      onCreate: (db, version) async {
        await db.execute('''
CREATE TABLE challans(
id INTEGER PRIMARY KEY AUTOINCREMENT,
challan_no TEXT,
date TEXT,
customer_name TEXT,
material TEXT,
vehicle_no TEXT,
remarks TEXT
)
''');

        await db.execute('''
CREATE TABLE measurements(
id INTEGER PRIMARY KEY AUTOINCREMENT,
challan_id INTEGER,
gross_length REAL,
gross_width REAL
)
''');

        await db.execute('''
CREATE TABLE less_areas(
id INTEGER PRIMARY KEY AUTOINCREMENT,
measurement_id INTEGER,
length REAL,
width REAL
)
''');

        await db.execute('''
CREATE TABLE company_settings(
id INTEGER PRIMARY KEY,
company_name TEXT,
address TEXT,
phone TEXT,
email TEXT,
website TEXT,
gstin TEXT,
logo_path TEXT
)
''');
      },

      onUpgrade: (
        db,
        oldVersion,
        newVersion,
      ) async {
        if (oldVersion < 3) {
          await db.execute('''
CREATE TABLE IF NOT EXISTS company_settings(
id INTEGER PRIMARY KEY,
company_name TEXT,
address TEXT,
phone TEXT,
email TEXT,
website TEXT,
logo_path TEXT
)
''');
        }
  if (oldVersion < 4) {
  await db.execute(
    '''
    ALTER TABLE company_settings
    ADD COLUMN gstin TEXT
    '''
  );
}
      },
    );

    return _database!;
  }
}