import '../imports.dart';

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
                          final roomProvider = Provider.of<RoomProvider>(context, listen: false);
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
