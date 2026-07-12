// Represents one "material section" within a
// challan — e.g. a challan for Sayaji Hotels
// might have three sections: White Satvario
// Italian Marble, Michelangelo Italian Marble,
// and Pietra Armani Italian Marble, each with
// its own rows of measurements and its own
// subtotal, all under one Challan No.
//
// Legacy challans (created before this feature
// existed) have zero rows in the materials
// table and keep working exactly as before,
// using Challan.material directly.
class MaterialSection {
  final int? id;
  final int challanId;

  // 'Granite' or 'Marble'. Controls whether
  // this section shows Less Area columns.
  final String materialType;

  // Free-text description shown on the
  // printed sheet, e.g. "White Satvario
  // Italian Marble". May be blank.
  final String quality;

  final int sortOrder;

  MaterialSection({
    this.id,
    required this.challanId,
    required this.materialType,
    this.quality = '',
    this.sortOrder = 0,
  });

  bool get isGranite => materialType == 'Granite';

  // What to show in headers/exports when
  // the Material name was left blank.
  String get displayLabel =>
      quality.trim().isEmpty
          ? materialType
          : quality;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'challan_id': challanId,
      'material_type': materialType,
      'quality': quality,
      'sort_order': sortOrder,
    };
  }

  factory MaterialSection.fromMap(
    Map<String, dynamic> map,
  ) {
    return MaterialSection(
      id: map['id'],
      challanId: map['challan_id'],
      materialType:
          map['material_type'] ?? '',
      quality: map['quality'] ?? '',
      sortOrder: map['sort_order'] ?? 0,
    );
  }
}
