class LessAreaModel {
  final int? id;
  final int measurementId;

  final double length;
  final double width;

  LessAreaModel({
    this.id,
    required this.measurementId,
    required this.length,
    required this.width,
  });

  double get sqft {
    return (length * width) / 144;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'measurement_id': measurementId,
      'length': length,
      'width': width,
    };
  }

  factory LessAreaModel.fromMap(
    Map<String, dynamic> map,
  ) {
    return LessAreaModel(
      id: map['id'],
      measurementId: map['measurement_id'],
      length:
          (map['length'] as num)
              .toDouble(),
      width:
          (map['width'] as num)
              .toDouble(),
    );
  }
}