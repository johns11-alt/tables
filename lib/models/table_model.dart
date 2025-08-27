import '../imports.dart';

class TableRect {
  double x, y, width, height;
  bool isSaved;
  double borderRadius;
  int? tagId;
  int? seats;

  TableRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.isSaved = false,
    this.borderRadius = 0.0,
    this.tagId,
    this.seats,
  });

  Map<String, dynamic> toMap() => {
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'isSaved': isSaved,
    'borderRadius': borderRadius,
    'tagId': tagId,        
    'seats': seats,      
  };

  factory TableRect.fromMap(Map<String, dynamic> map) => TableRect(
    x: map['x'],
    y: map['y'],
    width: map['width'],
    height: map['height'],
    isSaved: map['isSaved'] ?? false,
    borderRadius: map['borderRadius'] ?? 0.0,
    tagId: map['tagId'],  
    seats: map['seats'],    
  );

  TableRect copy() {
  return TableRect(
    x: x,
    y: y,
    width: width,
    height: height,
    borderRadius: borderRadius,
    tagId: tagId,   
    seats: seats,   
  );
}
}