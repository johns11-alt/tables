import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/room_model.dart';

class RoomProvider with ChangeNotifier {
  final List<Room> _rooms = [];

  List<Room> get rooms => _rooms;

  static const String storageKey = 'saved_rooms';

  // Load rooms from SharedPreferences
  Future<void> loadRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? storedRooms = prefs.getStringList(storageKey);

    if (storedRooms != null) {
      _rooms.clear();
      _rooms.addAll(storedRooms.map((e) => Room.fromJson(e)));
      notifyListeners();
    }
  }

  // Add room and save
  Future<void> addRoom(Room room) async {
    _rooms.add(room);
    notifyListeners();
    await saveRooms();
  }

  // Save all rooms to SharedPreferences
  Future<void> saveRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encoded = _rooms.map((e) => e.toJson()).toList();
    await prefs.setStringList(storageKey, encoded);
    printAllRooms();
  }

  Future<void> printAllRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? storedRooms = prefs.getStringList(storageKey);
    
    if (storedRooms != null) {
    for (var roomJson in storedRooms) {
      final room = Room.fromJson(roomJson);
      debugPrint('Room name: ${room.name}');
    }
  } else {
    debugPrint('No rooms saved.');
  }
  }
}
