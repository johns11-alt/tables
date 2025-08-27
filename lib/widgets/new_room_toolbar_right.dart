import '../imports.dart';

class NewRoomToolbar extends StatelessWidget {
  final bool isImageLoaded;
  final bool isCreating;
  final VoidCallback onAddTable;
  final VoidCallback onSaveTable;
  final VoidCallback onSaveRoom;
  final VoidCallback onAddImage;
  final int? activeTableIndex;
  final List<TableRect> tables;
  final ValueChanged<int?>? onTagIdChanged;
  final ValueChanged<int?>? onSeatsChanged;

  const NewRoomToolbar({
    super.key,
    required this.isImageLoaded,
    required this.isCreating,
    required this.onAddTable,
    required this.onSaveTable,
    required this.onSaveRoom,
    required this.onAddImage,
    required this.tables,
    this.activeTableIndex,
    this.onTagIdChanged,
    this.onSeatsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        isImageLoaded
            ? (isCreating
                ? ElevatedButton(onPressed: onSaveTable, child: const Text('Save Table'))
                : ElevatedButton(onPressed: onAddTable, child: const Text('New Table')))
            : Container(),
        const SizedBox(height: 10),
        isImageLoaded
            ? ElevatedButton(onPressed: onSaveRoom, child: const Text('Save Room'))
            : Container(),
        !isImageLoaded
            ? ElevatedButton(onPressed: onAddImage, child: const Text('Add Image'))
            : Container(),
        if (activeTableIndex != null) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Table Details", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Tag ID"),
                  onChanged: (value) => onTagIdChanged?.call(int.tryParse(value)),
                  controller: TextEditingController(
                      text: tables[activeTableIndex!].tagId?.toString() ?? ""),
                ),
                const SizedBox(height: 10),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Seats"),
                  onChanged: (value) => onSeatsChanged?.call(int.tryParse(value)),
                  controller: TextEditingController(
                      text: tables[activeTableIndex!].seats?.toString() ?? ""),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
