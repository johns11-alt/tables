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

  Color _getTableColor(TableStatus status) {
    switch (status) {
      case TableStatus.free:
        return Colors.green;
      case TableStatus.occupied:
        return Colors.red;
      case TableStatus.reserved:
        return Colors.orange;
      case TableStatus.unset:
      default:
        return Colors.blue;
    }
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
                                  final tableColor = _getTableColor(table.customerDetails.status);
                                  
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
                                              ? tableColor.withOpacity(0.9)
                                              : tableColor.withOpacity(0.7),
                                          border: Border.all(
                                            color: selectedTableIndex == index
                                                ? Colors.yellow
                                                : tableColor,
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
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                table.tagId?.toString() ?? '?',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              if (table.customerDetails.status != TableStatus.unset)
                                                Text(
                                                  _getStatusText(table.customerDetails.status),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                            ],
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
          HomeToolbarRight(
            selectedTableIndex: selectedTableIndex,
            onCustomerDetailsUpdated: () {
              setState(() {}); // Refresh the UI when customer details change
            },
          ),
        ],
      ),
    );
  }

  String _getStatusText(TableStatus status) {
    switch (status) {
      case TableStatus.free:
        return "Free";
      case TableStatus.occupied:
        return "Occupied";
      case TableStatus.reserved:
        return "Reserved";
      case TableStatus.unset:
      default:
        return "";
    }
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

