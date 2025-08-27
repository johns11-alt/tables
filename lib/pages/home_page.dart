import '../imports.dart';
import 'dart:math' as math;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int? selectedTableIndex; // Track which table is selected in the view mode

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final roomProvider = Provider.of<RoomProvider>(context, listen: false);
      await roomProvider.loadRooms();

      if (roomProvider.selectedRoom == null && roomProvider.rooms.isNotEmpty) {
        roomProvider.selectRoom(roomProvider.rooms.first);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final roomProvider = Provider.of<RoomProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Tables Homepage")),
      body: Row(
        children: [
          const HomeToolbarLeft(),
          const VerticalDivider(width: 1, color: Colors.grey),
          Expanded(
            child: Center(
              child: Builder(
                builder: (_) {
                  final room = roomProvider.selectedRoom;
                  if (room == null) return const Text("Select a room");

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final maxWidth = constraints.maxWidth;
                      final maxHeight = constraints.maxHeight;

                      if (room.imageBytes == null && room.imageFile == null) {
                        return const Text("No image available");
                      }

                      return FutureBuilder<Size>(
                        future: _getImageSize(room),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const CircularProgressIndicator();
                          }

                          final imageSize = snapshot.data!;
                          final scale = (maxWidth / imageSize.width).clamp(
                            0.0,
                            maxHeight / imageSize.height,
                          );
                          final displayWidth = imageSize.width * scale;
                          final displayHeight = imageSize.height * scale;

                          return SizedBox(
                            width: displayWidth,
                            height: displayHeight,
                            child: Stack(
                              children: [
                                room.imageBytes != null
                                    ? Image.memory(
                                        room.imageBytes!,
                                        fit: BoxFit.contain,
                                      )
                                    : Image.file(
                                        room.imageFile!,
                                        fit: BoxFit.contain,
                                      ),
                                // Tables overlay
                                ...room.tables.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final table = entry.value;
                                  return Positioned(
                                    left: table.x * displayWidth,
                                    top: table.y * displayHeight,
                                    width: table.width * displayWidth,
                                    height: table.height * displayHeight,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedTableIndex = index;
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: selectedTableIndex == index
                                              ? Colors.blue.withOpacity(0.9)
                                              : Colors.blue.withOpacity(0.7),
                                          border: Border.all(
                                            color: selectedTableIndex == index
                                                ? Colors.yellow
                                                : Colors.blue,
                                            width: selectedTableIndex == index ? 3 : 2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            table.borderRadius *
                                                math.min(
                                                  displayWidth * table.width,
                                                  displayHeight * table.height,
                                                ),
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            table.tagId?.toString() ?? '?',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
          const VerticalDivider(width: 1, color: Colors.grey),
          HomeToolbarRight(selectedTableIndex: selectedTableIndex),
        ],
      ),
    );
  }

  Future<Size> _getImageSize(Room room) async {
    final completer = Completer<Size>();
    final provider = room.imageBytes != null
        ? MemoryImage(room.imageBytes!)
        : FileImage(room.imageFile!) as ImageProvider;

    final stream = provider.resolve(const ImageConfiguration());
    stream.addListener(
      ImageStreamListener((info, _) {
        completer.complete(
          Size(info.image.width.toDouble(), info.image.height.toDouble()),
        );
      }),
    );

    return completer.future;
  }
}

// Toolbar left: list of rooms + add button
class HomeToolbarLeft extends StatelessWidget {
  const HomeToolbarLeft({super.key});

  @override
  Widget build(BuildContext context) {
    final roomProvider = Provider.of<RoomProvider>(context);

    return SizedBox(
      width: 200,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NewRoomPage()),
                );
              },
              child: const Text('Add Room'),
            ),
          ),
          roomProvider.rooms.isEmpty
              ? const Center(child: Text('No rooms found'))
              : Expanded(
                  child: ListView.builder(
                    itemCount: roomProvider.rooms.length,
                    itemBuilder: (context, index) {
                      final room = roomProvider.rooms[index];
                      return ListTile(
                        title: Text(room.name),
                          tileColor: roomProvider.selectedRoom == room
                            ? const Color.fromARGB(255, 164, 140, 175).withOpacity(0.3) // highlight color
                            : null,
                        onTap: () =>
                            roomProvider.selectRoom(room), // select room
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}

// Toolbar right: table details display
class HomeToolbarRight extends StatelessWidget {
  final int? selectedTableIndex;
  
  const HomeToolbarRight({super.key, required this.selectedTableIndex});

  Future<void> deleteRoom(BuildContext context) async {
    final roomProvider = Provider.of<RoomProvider>(context, listen: false);
    final room = roomProvider.selectedRoom;
    if (room == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete room?'),
        content: Text("Are you sure you want to delete the room '${room.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              roomProvider.deleteRoom(room);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Room '${room.name}' deleted")),
              );
            },
            child: const Text("Delete"),
          ),
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomProvider = Provider.of<RoomProvider>(context);
    final room = roomProvider.selectedRoom;
    
    // Get the selected table if available
    TableRect? selectedTable;
    if (selectedTableIndex != null && room != null && room.tables.length > selectedTableIndex!) {
      selectedTable = room.tables[selectedTableIndex!];
    }

    return SizedBox(
      width: 200,
      child: Column(
        children: [
          // Room management buttons
          ElevatedButton(
            onPressed: () {
              final room = roomProvider.selectedRoom;
              if (room == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("No room selected")),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditRoomPage(roomToEdit: room),
                ),
              );
            },
            child: const Text('Edit this room'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => deleteRoom(context),
            child: const Text('Delete this room'),
          ),
          const SizedBox(height: 20),
          
          // Table details section
          if (selectedTable != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Table Details", 
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      const Text("Tag ID: ", 
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(selectedTable.tagId?.toString() ?? "Not set"),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text("Seats: ", 
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(selectedTable.seats?.toString() ?? "Not set"),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ] else if (room != null && room.tables.isNotEmpty) ...[
            const Text("Select a table to view details",
                style: TextStyle(fontStyle: FontStyle.italic)),
          ] else if (room != null) ...[
            const Text("No tables in this room",
                style: TextStyle(fontStyle: FontStyle.italic)),
          ]
        ],
      ),
    );
  }
}