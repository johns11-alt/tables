import '../imports.dart';

class TableRect {
  double x, y, width, height;

  TableRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  Map<String, dynamic> toMap() => {
        'x': x,
        'y': y,
        'width': width,
        'height': height,
      };

  factory TableRect.fromMap(Map<String, dynamic> map) => TableRect(
        x: map['x'],
        y: map['y'],
        width: map['width'],
        height: map['height'],
      );
}
