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
  print('Converting room to map:');
  print(' - name: $name');
  print(' - imageBytes: ${imageBytes != null ? "${imageBytes!.length} bytes" : "null"}');
  print(' - imageFilePath: ${imageFile?.path}');
  
  String? encodedImageBytes;
  if (imageBytes != null) {
    try {
      encodedImageBytes = base64Encode(imageBytes!);
      print(' - encoded imageBytes length: ${encodedImageBytes.length} chars');
    } catch (e) {
      print('Error encoding imageBytes: $e');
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
    print('Loading room from map: $map');
    
    // Handle imageBytes first (for web and mobile)
    Uint8List? bytes;
    if (map['imageBytes'] != null) {
      try {
        bytes = base64Decode(map['imageBytes']);
        print('Successfully decoded imageBytes: ${bytes.length} bytes');
      } catch (e) {
        print('Error decoding imageBytes: $e');
      }
    } else {
      print('No imageBytes in map');
    }
    
    // Handle imageFile only if not web and path exists
    File? file;
    if (!kIsWeb && map['imageFilePath'] != null) {
      file = File(map['imageFilePath']);
      // Check if file actually exists before using it
      if (file.existsSync()) {
        print('Image file exists at path: ${file.path}');
      } else {
        print('Image file does NOT exist at path: ${file.path}');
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