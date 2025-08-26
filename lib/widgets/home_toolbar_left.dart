import '../imports.dart';

class HomeToolbarLeft extends StatelessWidget {
  final List<Widget> items;

  const HomeToolbarLeft({super.key, this.items = const []});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Column(
        children: [
          if (items.isNotEmpty)
            Expanded(
              child: ListView(
                children: items,
              ),
            ),
          Container(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) => const NewRoomPage(),
                  )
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
