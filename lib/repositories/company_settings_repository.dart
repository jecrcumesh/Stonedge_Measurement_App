import '../database/database_helper.dart';
import '../models/company_settings.dart';
import 'package:sqflite/sqflite.dart';

class CompanySettingsRepository {
  Future<void> save(
    CompanySettings settings,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    await db.insert(
      'company_settings',
      settings.toMap(),
      conflictAlgorithm:
          ConflictAlgorithm.replace,
    );
  }

  Future<CompanySettings>
      getSettings() async {
    final db =
        await DatabaseHelper.instance.database;

    final rows = await db.query(
      'company_settings',
      where: 'id=?',
      whereArgs: [1],
    );

    if (rows.isEmpty) {
      return CompanySettings(
        id: 1,
        companyName:
            'Stonedge Private Limited',
        address:
            'First Floor 32-33, Rivier Arcade, 100 Feet Road, Nr. Prahladnagar Garden, Satellite, Ahmedabad, Gujarat, 380015',
        phone:
            '+91-9714944008',
        email:
            'info@thestonedge.com',
        website:
            'www.thestonedge.com',
        logoPath: '',
      );
    }

    return CompanySettings.fromMap(
      rows.first,
    );
  }
}