import '../database/database_helper.dart';
import '../models/material_section.dart';

class MaterialRepository {
  Future<int> insert(
    MaterialSection material,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    final map = material.toMap();
    map.remove('id');

    return db.insert('materials', map);
  }

  Future<List<MaterialSection>> getByChallan(
    int challanId,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    final rows = await db.query(
      'materials',
      where: 'challan_id=?',
      whereArgs: [challanId],
      orderBy: 'sort_order, id',
    );

    return rows
        .map(
          (e) => MaterialSection.fromMap(e),
        )
        .toList();
  }

  Future<int> update(
    MaterialSection material,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    return db.update(
      'materials',
      material.toMap(),
      where: 'id=?',
      whereArgs: [material.id],
    );
  }

  Future<int> delete(int id) async {
    final db =
        await DatabaseHelper.instance.database;

    return db.delete(
      'materials',
      where: 'id=?',
      whereArgs: [id],
    );
  }
}
