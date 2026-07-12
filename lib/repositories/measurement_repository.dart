import '../database/database_helper.dart';
import '../models/measurement.dart';
import '../models/less_area.dart';

class MeasurementRepository {
Future<void> saveMeasurementSet(
int challanId,
List<MeasurementModel> measurements,
Map<int, List<LessAreaModel>> lessAreas, {
  // Which material section these rows belong
  // to. Leave null for legacy single-section
  // challans (matches the old behavior
  // exactly).
  int? materialId,
}) async {
final db =
await DatabaseHelper.instance.database;

await db.transaction((txn) async {
  final existing =
      await txn.query(
    'measurements',
    where: materialId == null
        ? 'challan_id=? AND material_id IS NULL'
        : 'challan_id=? AND material_id=?',
    whereArgs: materialId == null
        ? [challanId]
        : [challanId, materialId],
  );

  for (final row in existing) {
    final measurementId =
        row['id'] as int;

    await txn.delete(
      'less_areas',
      where:
          'measurement_id=?',
      whereArgs: [measurementId],
    );
  }

  await txn.delete(
    'measurements',
    where: materialId == null
        ? 'challan_id=? AND material_id IS NULL'
        : 'challan_id=? AND material_id=?',
    whereArgs: materialId == null
        ? [challanId]
        : [challanId, materialId],
  );

  int index = 1;

  for (final measurement
      in measurements) {
    final measurementId =
        await txn.insert(
      'measurements',
      measurement.toMap(),
    );

    final children =
        lessAreas[index] ?? [];

    for (final less
        in children) {
      await txn.insert(
        'less_areas',
        {
          'measurement_id':
              measurementId,
          'length':
              less.length,
          'width':
              less.width,
        },
      );
    }

    index++;
  }
});


}

Future<List<Map<String, dynamic>>>
loadMeasurementSet(
int challanId, {
  // Which material section to load. Leave
  // null for legacy single-section challans
  // (matches rows saved with materialId ==
  // null).
  int? materialId,
}) async {
final db =
await DatabaseHelper.instance.database;

final measurements =
    await db.query(
  'measurements',
  where: materialId == null
      ? 'challan_id=? AND material_id IS NULL'
      : 'challan_id=? AND material_id=?',
  whereArgs: materialId == null
      ? [challanId]
      : [challanId, materialId],
  orderBy: 'id',
);

List<Map<String, dynamic>>
    result = [];

for (final measurement
    in measurements) {
  final measurementId =
      measurement['id'] as int;

  final lessAreas =
      await db.query(
    'less_areas',
    where:
        'measurement_id=?',
    whereArgs: [measurementId],
  );

  result.add({
    'measurement':
        measurement,
    'less_areas':
        lessAreas,
  });
}

return result;

}
}
