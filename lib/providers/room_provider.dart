import '../imports.dart';

class RoomProvider with ChangeNotifier {
  final List<Room> _rooms = [];
  Room? _selectedRoom;

  List<Room> get rooms => _rooms;
  Room? get selectedRoom => _selectedRoom;

  static const String storageKey = 'saved_rooms';

  Future<void> loadRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? storedRooms = prefs.getStringList(storageKey);

    if (storedRooms != null) {
      _rooms.clear();
      _rooms.addAll(storedRooms.map((e) => Room.fromJson(e)));
      notifyListeners();
    }
  }

  Future<void> addRoom(Room room) async {
    _rooms.add(room);
    notifyListeners();
    await saveRooms();
  }

  Future<void> saveRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encoded = _rooms.map((e) => e.toJson()).toList();
    await prefs.setStringList(storageKey, encoded);
  }

  void selectRoom(Room room) {
    _selectedRoom = room;
    notifyListeners();
  }

  Future<void> deleteRoom(Room room) async {
    _rooms.remove(room);

    if (_selectedRoom == room) {
      _selectedRoom = _rooms.isNotEmpty ? _rooms.first : null;
    }

    notifyListeners();
    await saveRooms();
  }
}
