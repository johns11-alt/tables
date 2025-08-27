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

  if (imageBytes != null || imageFile != null) {
    // Get image dimensions using Image widget with LayoutBuilder
    displayImage = LayoutBuilder(
      builder: (context, constraints) {
        return FutureBuilder<Size>(
          future: _getImageSize(), // async helper to get image size
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final imageSize = snapshot.data!;
            final maxWidth = constraints.maxWidth;
            final maxHeight = constraints.maxHeight;

            // Scale down proportionally if image is larger than available space
            final widthScale = maxWidth / imageSize.width;
            final heightScale = maxHeight / imageSize.height;
            final scale = widthScale < heightScale ? widthScale : heightScale;

            final displayWidth = imageSize.width * scale;
            final displayHeight = imageSize.height * scale;

            return SizedBox(
              width: displayWidth,
              height: displayHeight,
              child: (imageBytes != null)
                  ? Image.memory(imageBytes!, fit: BoxFit.contain)
                  : Image.file(imageFile!, fit: BoxFit.contain),
            );
          },
        );
      },
    );
  } else {
    displayImage = const Center(child: Text("No image selected"));
  }

  return Scaffold(
    appBar: AppBar(title: const Text("Tables New Room")),
    body: Row(
      children: [
        Expanded(
          child: Column(
          children: [
            Expanded(
              child: Center(child: displayImage),
            ),
            SizedBox(
              height: 50,
            )
          ],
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

/// Helper: Reads image dimensions without building the whole image first
Future<Size> _getImageSize() async {
  final completer = Completer<Size>();
  final provider = (imageBytes != null)
      ? MemoryImage(imageBytes!)
      : FileImage(imageFile!) as ImageProvider;

  final imageStream = provider.resolve(const ImageConfiguration());
  final listener = ImageStreamListener((info, _) {
    completer.complete(Size(
      info.image.width.toDouble(),
      info.image.height.toDouble(),
    ));
  });
  imageStream.addListener(listener);
  return completer.future;
}

}