import '../imports.dart';

class NewRoomToolbarRight extends StatelessWidget {
  const NewRoomToolbarRight({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      child: Column(
        children: [
          ElevatedButton(
            onPressed: () {}, 
            child: Text('save')
          )
        ],
      ),
    );
  }
}
