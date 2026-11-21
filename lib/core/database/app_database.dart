import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase extends GetxService {
  late Database db;

  Future<AppDatabase> init() async {
    final dbPath = await getDatabasesPath();

    db = await openDatabase(
      join(dbPath, 'ejary.db'),
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE properties (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            description TEXT,
            address TEXT NOT NULL,
            rooms INTEGER DEFAULT 0,
            area REAL DEFAULT 0,
            rent_price REAL NOT NULL,
            rent_period TEXT NOT NULL,
            status TEXT DEFAULT 'available',
            created_at TEXT
          )
        ''');

        await database.execute('''
          CREATE TABLE tenants (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            full_name TEXT NOT NULL,
            id_number TEXT NOT NULL,
            phone TEXT NOT NULL
          )
        ''');

        await database.execute('''
          CREATE TABLE contracts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            property_id INTEGER NOT NULL,
            tenant_id INTEGER NOT NULL,
            rent_amount REAL NOT NULL,
            rent_period TEXT NOT NULL,
            payment_method TEXT NOT NULL,
            start_date TEXT NOT NULL,
            end_date TEXT NOT NULL,
            due_day INTEGER DEFAULT 1,
            total_amount REAL NOT NULL,
            paid_amount REAL DEFAULT 0,
            status TEXT DEFAULT 'active',
            created_at TEXT,
            FOREIGN KEY(property_id) REFERENCES properties(id),
            FOREIGN KEY(tenant_id) REFERENCES tenants(id)
          )
        ''');

        await database.execute('''
          CREATE TABLE payments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            contract_id INTEGER NOT NULL,
            amount REAL NOT NULL,
            paid_at TEXT NOT NULL,
            note TEXT,
            FOREIGN KEY(contract_id) REFERENCES contracts(id)
          )
        ''');
      },
    );

    return this;
  }
}
