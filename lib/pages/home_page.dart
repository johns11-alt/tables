import '../imports.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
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
      appBar: AppBar(title: const Text("Tables Homepage")),
      body: Row(
        children: [
          HomeToolbarLeft(),
          Expanded(child: GestureDetector()),
          HomeToolbarRight(),
        ],
      ),
    );
  }
}
