import '../imports.dart';

class TableRect {
  double x, y, width, height;
  bool isSaved;

  TableRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.isSaved = false
  });

  Map<String, dynamic> toMap() => {
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'isSaved': isSaved
      };

  factory TableRect.fromMap(Map<String, dynamic> map) => TableRect(
        x: map['x'],
        y: map['y'],
        width: map['width'],
        height: map['height'],
        isSaved: map['isSaved'] ?? false,
      );
}
