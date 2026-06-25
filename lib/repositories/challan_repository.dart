import '../database/database_helper.dart';
import '../models/challan.dart';

class ChallanRepository {
  Future<int> insert(
    Challan challan,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    return db.insert(
      'challans',
      challan.toMap(),
    );
  }

  Future<List<Challan>> getAll() async {
    final db =
        await DatabaseHelper.instance.database;

    final rows = await db.query(
      'challans',
      orderBy: 'id DESC',
    );

    return rows
        .map((e) => Challan.fromMap(e))
        .toList();
  }

  Future<Challan?> getById(
    int id,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    final rows = await db.query(
      'challans',
      where: 'id=?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return Challan.fromMap(
      rows.first,
    );
  }

  Future<int> update(
  Challan challan,
) async {
  final db =
      await DatabaseHelper.instance.database;

  return db.update(
    'challans',
    challan.toMap(),
    where: 'id=?',
    whereArgs: [challan.id],
  );
}

  Future<int> delete(int id) async {
    final db =
        await DatabaseHelper.instance.database;

    return db.delete(
      'challans',
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<List<Challan>> search(
    String text,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    final rows = await db.query(
      'challans',
      where:
          'challan_no LIKE ? OR customer_name LIKE ?',
      whereArgs: [
        '%$text%',
        '%$text%',
      ],
    );

    return rows
        .map((e) => Challan.fromMap(e))
        .toList();
  }
}