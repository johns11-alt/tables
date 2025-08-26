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
  };
}

  factory Room.fromMap(Map<String, dynamic> map) {
    
    Uint8List? bytes;
    if (map['imageBytes'] != null) {
      try {
        bytes = base64Decode(map['imageBytes']);
      } catch (e) {
        print('Error decoding imageBytes: $e');
      }
    } else {
      print('No imageBytes in map');
    }

    File? file;
    if (!kIsWeb && map['imageFilePath'] != null) {
      file = File(map['imageFilePath']);

      if (file.existsSync()) {

      } else {

        file = null;
      }
    }

    return Room(
      name: map['name'],
      imageFile: file,
      imageBytes: bytes,
    );
  }

  String toJson() => jsonEncode(toMap());
  factory Room.fromJson(String source) => Room.fromMap(jsonDecode(source));
}