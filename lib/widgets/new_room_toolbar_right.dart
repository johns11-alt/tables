import '../imports.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class NewRoomToolbarRight extends StatefulWidget {
  final void Function({File? file, Uint8List? bytes}) onImageSelected;
  final File? imageFile;
  final Uint8List? imageBytes;

  const NewRoomToolbarRight({
    super.key,
    required this.onImageSelected,
    required this.imageFile,
    required this.imageBytes,
  });

  @override
  State<NewRoomToolbarRight> createState() => _NewRoomToolbarRightState();
}

class _NewRoomToolbarRightState extends State<NewRoomToolbarRight> {
  Future<void> addImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        widget.onImageSelected(bytes: bytes);
      } else {
        final file = File(pickedFile.path);
        widget.onImageSelected(file: file);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image selected!')),
      );
    }
  }

  Future<void> showSaveDialog() async {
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
                          imageFile: widget.imageFile,
                          imageBytes: widget.imageBytes,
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
            onPressed: showSaveDialog,
            child: const Text('Save'),
          ),
          ElevatedButton(
            onPressed: addImage,
            child: const Text('Add Image'),
          ),
        ],
      ),
    );
  }
}