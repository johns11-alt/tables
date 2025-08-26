import 'table_model.dart';

class RoomModel {
  final String id;
  final String name;
  final List<TableModel> tables;

  RoomModel({required this.id, required this.name, required this.tables});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tables': tables.map((t) => t.toJson()).toList(),
      };

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
        id: json['id'],
        name: json['name'],
        tables: (json['tables'] as List)
            .map((t) => TableModel.fromJson(t))
            .toList(),
      );
}
