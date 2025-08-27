import '../imports.dart';
import 'dart:math' as math;

class NewRoomPage extends StatefulWidget {
  const NewRoomPage({super.key});

  @override
  State<NewRoomPage> createState() => _NewRoomPageState();
}

class _NewRoomPageState extends State<NewRoomPage> {
  File? imageFile;
  Uint8List? imageBytes;
  List<TableRect> tables = [];
  bool isCreating = false;          // Tracks if a new table is being added
  int? activeTableIndex;            // Tracks which table is active

  void onImageSelected({File? file, Uint8List? bytes}) {
    setState(() {
      imageFile = file;
      imageBytes = bytes;
    });
  }

  void addNewTable() {
    setState(() {
      isCreating = true;
      tables.add(TableRect(x: 0.1, y: 0.1, width: 0.2, height: 0.1));
      activeTableIndex = tables.length - 1;
    });
  }

  void saveTables() {
    setState(() {
      isCreating = false;
      activeTableIndex = null;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Table saved!')));
  }

  void saveRoom() {
  final roomNameController = TextEditingController();
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Enter Room Name'),
        content: TextField(
          controller: roomNameController,
          decoration: const InputDecoration(hintText: 'Room name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = roomNameController.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Room name cannot be empty!")),
                );
                return; // Don't save
              }

              final room = Room(
                name: name,
                imageFile: imageFile,
                imageBytes: imageBytes,
                tables: tables,
              );

              Provider.of<RoomProvider>(context, listen: false).addRoom(room);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Room saved!')),
              );
            },
            child: const Text('Save Room'),
          ),
        ],
      );
    },
  );
}


  Future<Size> _getImageSize() async {
    final completer = Completer<Size>();
    final provider = (imageBytes != null)
        ? MemoryImage(imageBytes!)
        : FileImage(imageFile!) as ImageProvider;
    final imageStream = provider.resolve(const ImageConfiguration());
    final listener = ImageStreamListener((info, _) {
      completer.complete(
        Size(info.image.width.toDouble(), info.image.height.toDouble()),
      );
    });
    imageStream.addListener(listener);
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    Widget displayImage;
    bool isImageLoaded = imageFile != null || imageBytes != null;

    if (imageBytes != null || imageFile != null) {
      displayImage = LayoutBuilder(
        builder: (context, constraints) {
          return FutureBuilder<Size>(
            future: _getImageSize(),
            builder: (context, snapshot) {
              if (!snapshot.hasData)
                return const Center(child: CircularProgressIndicator());

              final imageSize = snapshot.data!;
              final maxWidth = constraints.maxWidth;
              final maxHeight = constraints.maxHeight;
              final scale = (maxWidth / imageSize.width)
                  .clamp(0.0, maxHeight / imageSize.height);
              final displayWidth = imageSize.width * scale;
              final displayHeight = imageSize.height * scale;

              return SizedBox(
                width: displayWidth,
                height: displayHeight,
                child: Stack(
                  children: [
                    (imageBytes != null)
                        ? Image.memory(imageBytes!, fit: BoxFit.contain)
                        : Image.file(imageFile!, fit: BoxFit.contain),
                    // tables overlay
                    ...tables.asMap().entries.map((entry) {
                      final index = entry.key;
                      final table = entry.value;

                      return Positioned(
                        left: table.x * displayWidth,
                        top: table.y * displayHeight,
                        width: table.width * displayWidth,
                        height: table.height * displayHeight,
                        child: Stack(
                          children: [
                            // Main rectangle
                            GestureDetector(
                              onTap: () {
                                if (isCreating && activeTableIndex != index) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          "Please save the new table before editing others."),
                                    ),
                                  );
                                } else {
                                  setState(() {
                                    activeTableIndex = index;
                                    isCreating = true;
                                  });
                                }
                              },
                              onPanUpdate: activeTableIndex == index
                                  ? (details) {
                                      setState(() {
                                        table.x += details.delta.dx / displayWidth;
                                        table.y += details.delta.dy / displayHeight;
                                        table.x = table.x.clamp(0.0, 1 - table.width);
                                        table.y = table.y.clamp(0.0, 1 - table.height);
                                      });
                                    }
                                  : null,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.5),
                                  border: Border.all(
                                    color: Colors.blue,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    table.borderRadius *
                                        math.min(
                                          displayWidth * table.width,
                                          displayHeight * table.height,
                                        ),
                                  ),
                                ),
                              ),
                            ),

                            // Resize handle
                            if (activeTableIndex == index)
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: GestureDetector(
                                  onPanUpdate: (details) {
                                    setState(() {
                                      table.width += details.delta.dx / displayWidth;
                                      table.height += details.delta.dy / displayHeight;
                                      table.width = table.width.clamp(0.05, 1 - table.x);
                                      table.height = table.height.clamp(0.05, 1 - table.y);
                                    });
                                  },
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(color: Colors.blue, width: 2),
                                    ),
                                    child: const Icon(
                                      Icons.drag_handle,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),

                            // Round-corner handle
                            if (activeTableIndex == index)
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onPanUpdate: (details) {
                                    setState(() {
                                      table.borderRadius += details.delta.dx / 100;
                                      table.borderRadius =
                                          table.borderRadius.clamp(0.0, 0.5);
                                    });
                                  },
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(color: Colors.blue, width: 2),
                                    ),
                                    child: const Icon(
                                      Icons.crop_square,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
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
          Expanded(child: Center(child: displayImage)),
          const VerticalDivider(width: 1, color: Colors.grey),
          SizedBox(
            width: 200,
            child: Column(
              children: [
                isImageLoaded
                    ? (isCreating
                        ? ElevatedButton(
                            onPressed: saveTables,
                            child: const Text('Save Table'),
                          )
                        : ElevatedButton(
                            onPressed: addNewTable,
                            child: const Text('New Table'),
                          ))
                    : Container(),
                SizedBox(height: 10),
                isImageLoaded
                    ? ElevatedButton(
                        onPressed: saveRoom,
                        child: const Text('Save Room'),
                      )
                    : Container(),
                isImageLoaded
                    ? Container()
                    : ElevatedButton(
                        onPressed: () async {
                          final picker = ImagePicker();
                          final pickedFile =
                              await picker.pickImage(source: ImageSource.gallery);
                          if (pickedFile != null) {
                            if (kIsWeb) {
                              final bytes = await pickedFile.readAsBytes();
                              onImageSelected(bytes: bytes);
                            } else {
                              final file = File(pickedFile.path);
                              onImageSelected(file: file);
                            }
                          }
                        },
                        child: const Text('Add Image'),
                      ),
                // After the buttons in the right toolbar
                if (activeTableIndex != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Table Details", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: "Tag ID"),
                          onChanged: (value) {
                            setState(() {
                              tables[activeTableIndex!].tagId = int.tryParse(value) ?? 0;
                            });
                          },
                          controller: TextEditingController(
                              text: tables[activeTableIndex!].tagId?.toString() ?? ""),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: "Seats"),
                          onChanged: (value) {
                            setState(() {
                              tables[activeTableIndex!].seats = int.tryParse(value) ?? 0;
                            });
                          },
                          controller: TextEditingController(
                              text: tables[activeTableIndex!].seats?.toString() ?? ""),
                        ),
                      ],
                    ),
                  ),
                ]

              ],
            ),
          ),
        ],
      ),
    );
  }
}
