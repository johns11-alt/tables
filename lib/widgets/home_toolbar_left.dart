import '../imports.dart';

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