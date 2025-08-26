import '../imports.dart';

class NewRoomPage extends StatefulWidget {
  const NewRoomPage({super.key});

  @override
  State<NewRoomPage> createState() => _NewRoomPageState();
}

class _NewRoomPageState extends State<NewRoomPage> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => {
        //roomProvider
      },
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // final roomProvider = Provider.of<RoomProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Tables NewRoomPage")),
      body: Row(
        children: [
          Expanded(child: GestureDetector()),
          NewRoomToolbarRight(),
        ],
      ),
    );
  }
}
