class TableModel {
  String id;
  String name;
  double relX;
  double relY;
  double relWidth;
  double relHeight; 
  String roomName;

  TableModel({
    required this.id,
    this.name = 'Table',
    this.relX = 0.1,
    this.relY = 0.1,
    this.relWidth = 0.1,  // 10%
    this.relHeight = 0.1,
    required this.roomName,
  });

  Map<String, dynamic> toJson() => {
      'id': id,
      'name': name,
      'roomName': roomName,
      'relX': relX,
      'relY': relY,
      'relWidth': relWidth,
      'relHeight': relHeight,
    };

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      id: json['id'],
      name: json['name'] ?? 'Table',
      roomName: json['roomName'] ?? '',
      relX: (json['relX'] as num?)?.toDouble() ?? 0.1,
      relY: (json['relY'] as num?)?.toDouble() ?? 0.1,
      relWidth: (json['relWidth'] as num?)?.toDouble() ?? 0.1,
      relHeight: (json['relHeight'] as num?)?.toDouble() ?? 0.1,
    );
  }
}
