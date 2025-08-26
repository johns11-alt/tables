import '../imports.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class NewRoomToolbarRight extends StatelessWidget {
  final void Function({File? file, Uint8List? bytes}) onImageSelected;

  final File? imageFile;
  final Uint8List? imageBytes;

  const NewRoomToolbarRight({
    super.key,
    required this.onImageSelected,
    this.imageFile,
    this.imageBytes,
  });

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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image selected!')),
      );
    }
  }

  Future<void> showSaveDialog(BuildContext context) async {
    final roomNameController = TextEditingController();
    bool isNameEmpty = true;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Enter Room Name'),
            content: TextField(
              controller: roomNameController,
              decoration: const InputDecoration(hintText: 'Room name'),
              onChanged: (value) {
                setState(() {
                  isNameEmpty = value.trim().isEmpty;
                });
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isNameEmpty
                    ? null
                    : () {
                        final name = roomNameController.text.trim();
                        final room = Room(
                          name: name,
                          imageFile: imageFile,
                          imageBytes: imageBytes,
                        );
                        Provider.of<RoomProvider>(context, listen: false)
                            .addRoom(room);
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Room saved!')),
                        );
                      },
                child: const Text('Save Room'),
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      child: Column(
        children: [
          ElevatedButton(
            onPressed: () => showSaveDialog(context),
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
