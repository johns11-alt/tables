import '../imports.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class NewRoomToolbarRight extends StatelessWidget {
  final void Function({File? file, Uint8List? bytes}) onImageSelected;

  const NewRoomToolbarRight({super.key, required this.onImageSelected});

  Future<void> addImage(BuildContext context) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        onImageSelected(bytes: bytes);
      } else {
        final file = File(pickedFile.path);
        onImageSelected(file: file);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      child: Column(
        children: [
          ElevatedButton(
            onPressed: () {
              // Save logic here
            },
            child: const Text('Save'),
          ),
          ElevatedButton(
            onPressed: () => addImage(context),
            child: const Text('Add Image'),
          ),
        ],
      ),
    );
  }
}
