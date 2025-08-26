import '../imports.dart';

class HomeToolbarRight extends StatelessWidget {
  const HomeToolbarRight({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      child: Column(
        children: [
          ElevatedButton(
            onPressed: () {}, 
            child: Text('edit this room')
          )
        ],
      ),
    );
  }
}
