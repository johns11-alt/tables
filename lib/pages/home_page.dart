import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../imports.dart'; // assuming this contains Room, RoomProvider, etc.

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

class HomeToolbarLeft extends StatelessWidget {
  final List<Widget> items;

  const HomeToolbarLeft({super.key, this.items = const []});

  @override
  Widget build(BuildContext context) {
    final roomProvider = Provider.of<RoomProvider>(context);

    return SizedBox(
      width: 200,
      child: Column(
        children: [
          roomProvider.rooms.isEmpty
              ? const Center(child: Text('No rooms found'))
              : Expanded(
                  child: ListView.builder(
                    itemCount: roomProvider.rooms.length,
                    itemBuilder: (context, index) {
                      final room = roomProvider.rooms[index];
                      return ListTile(
                        title: Text(room.name),
                        onTap: () {
                          final roomProvider =
                              Provider.of<RoomProvider>(context, listen: false);
                          roomProvider.selectRoom(room); // triggers UI update
                        },
                      );
                    },
                  ),
                ),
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
        ],
      ),
    );
  }
}

class HomeToolbarRight extends StatelessWidget {
  const HomeToolbarRight({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Column(
        children: [
          ElevatedButton(
              onPressed: () {}, // implement editing room functionality
              child: const Text('Edit this room')),
        ],
      ),
    );
  }
}
