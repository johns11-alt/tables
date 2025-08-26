import '../imports.dart';

class NewRoomPage extends StatefulWidget {
  const NewRoomPage({super.key});

  @override
  State<NewRoomPage> createState() => _NewRoomPageState();
}

class _NewRoomPageState extends State<NewRoomPage> {
  File? imageFile;
  Uint8List? imageBytes;

void onImageSelected({File? file, Uint8List? bytes}) {
  setState(() {
    imageFile = file;
    imageBytes = bytes;
  });
}
  @override
  Widget build(BuildContext context) {
    Widget displayImage;
    if (imageBytes != null) {
      displayImage = Image.memory(
        imageBytes!,
        fit: BoxFit.contain,
        width: 700,
        height: 700,
      );
    } else if (imageFile != null) {
      displayImage = Image.file(
        imageFile!,
        fit: BoxFit.contain,
        width: 700,
        height: 700,
      );
    } else {
      displayImage = const Center(child: Text("No image selected"));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Tables New Room")),
      body: Row(
        children: [
          Expanded(
            child: Center(
              child: Container(
                width: 700,
                height: 700,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.black12,
                ),
                child: displayImage,
              ),
            ),
          ),
          NewRoomToolbarRight(
            onImageSelected: onImageSelected,
            imageFile: imageFile,
            imageBytes: imageBytes,
          ),
        ],
      ),
    );
  }
}