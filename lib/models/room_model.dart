import '../imports.dart';

class Room {
  final String name;
  final File? imageFile;
  final Uint8List? imageBytes;
  final List<TableRect> tables; 

  Room({required this.name, this.imageFile, this.imageBytes, this.tables = const []});

  Map<String, dynamic> toMap() {
    String? encodedImageBytes;
    if (imageBytes != null) {
      try {
        encodedImageBytes = base64Encode(imageBytes!);
      } catch (e) {
        encodedImageBytes = null;
      }
    }

    return {
      'name': name,
      'imageFilePath': imageFile?.path,
      'imageBytes': encodedImageBytes,
      'tables': tables.map((t) => t.toMap()).toList(), 
    };
  }

  factory Room.fromMap(Map<String, dynamic> map) {
    Uint8List? bytes;
    if (map['imageBytes'] != null) {
      try {
        bytes = base64Decode(map['imageBytes']);
      } catch (e) {
        debugPrint('Error decoding imageBytes: $e');
      }
    }

    File? file;
    if (!kIsWeb && map['imageFilePath'] != null) {
      file = File(map['imageFilePath']);
      if (!file.existsSync()) file = null;
    }

    List<TableRect> tables = [];
    if (map['tables'] != null) {
      try {
        tables = List<Map<String, dynamic>>.from(map['tables'])
            .map((t) => TableRect.fromMap(t))
            .toList();
      } catch (e) {
        debugPrint('Error decoding tables: $e');
      }
    }

    return Room(
      name: map['name'],
      imageFile: file,
      imageBytes: bytes,
      tables: tables,
    );
  }

  String toJson() => jsonEncode(toMap());
  factory Room.fromJson(String source) => Room.fromMap(jsonDecode(source));
}