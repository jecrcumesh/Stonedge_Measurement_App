class MeasurementModel {
  final int? id;

  final int challanId;

  final double grossLength;
  final double grossWidth;

  MeasurementModel({
    this.id,
    required this.challanId,
    required this.grossLength,
    required this.grossWidth,
  });

  double get grossSqFt {
    return (grossLength * grossWidth) /
        144;
  }

Map<String, dynamic> toMap() {
  return {
    'challan_id': challanId,
    'gross_length': grossLength,
    'gross_width': grossWidth,
  };
}

  factory MeasurementModel.fromMap(
    Map<String, dynamic> map,
  ) {
    return MeasurementModel(
      id: map['id'],
      challanId: map['challan_id'],
      grossLength:
          (map['gross_length'] as num)
              .toDouble(),
      grossWidth:
          (map['gross_width'] as num)
              .toDouble(),
    );
  }
}