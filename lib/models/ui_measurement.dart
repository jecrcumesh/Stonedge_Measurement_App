class UiLessArea {
  double length;
  double width;

  UiLessArea({
    this.length = 0,
    this.width = 0,
  });
}

class UiMeasurement {
  double grossLength;
  double grossWidth;

  List<UiLessArea> lessAreas;

  UiMeasurement({
    this.grossLength = 0,
    this.grossWidth = 0,
    List<UiLessArea>? lessAreas,
  }) : lessAreas = lessAreas ?? [];
}