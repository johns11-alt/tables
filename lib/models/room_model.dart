import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;

class Room {
  final String name;
  final File? imageFile;
  final Uint8List? imageBytes;

  Room({required this.name, this.imageFile, this.imageBytes});

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'imageFilePath': imageFile?.path,
      'imageBytes': imageBytes != null ? base64Encode(imageBytes!) : null,
    };
  }

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      name: map['name'],
      imageFile: map['imageFilePath'] != null && !kIsWeb
          ? File(map['imageFilePath'])
          : null,
      imageBytes: map['imageBytes'] != null
          ? base64Decode(map['imageBytes'])
          : null,
    );
  }

  String toJson() => jsonEncode(toMap());
  factory Room.fromJson(String source) => Room.fromMap(jsonDecode(source));
}
