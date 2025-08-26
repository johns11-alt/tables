import '../imports.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final roomProvider = Provider.of<RoomProvider>(context, listen: false);
      await roomProvider.loadRooms();

      // auto-select first room if none selected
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
        Expanded(
          child: Center(
            child: Builder(
              builder: (_) {
                final room = roomProvider.selectedRoom;
                debugPrint('selected room is $room');
                
                if (room == null) {
                  return const Text("Select a room to view its tables");
                }

                if (room.imageBytes != null) {
                  debugPrint('Displaying image from bytes');
                  return Image.memory(
                    room.imageBytes!,
                    fit: BoxFit.contain,
                    width: 700,
                    height: 700,
                  );
                }

                if (room.imageFile != null && room.imageFile!.existsSync()) {
                  debugPrint('Displaying image from file');
                  return Image.file(
                    room.imageFile!,
                    fit: BoxFit.contain,
                    width: 700,
                    height: 700,
                  );
                }

                debugPrint('No image available for this room');
                return const Text("No image available");
              },
            ),
          ),
        ),
        const HomeToolbarRight(),
      ],
    ),
  );
}
}
