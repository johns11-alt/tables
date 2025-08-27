import '../imports.dart';

class EditRoomToolbar extends StatelessWidget {
  final TextEditingController nameController;
  final bool isImageLoaded;
  final bool isCreating;
  final VoidCallback onAddTable;
  final VoidCallback onSaveTable;
  final Future<void> Function() onSaveRoom;
  final VoidCallback onAddImage;
  final int? activeTableIndex;
  final List<TableRect> tables;
  final ValueChanged<int?>? onTagIdChanged;
  final ValueChanged<int?>? onSeatsChanged;

  const EditRoomToolbar({
    super.key,
    required this.nameController,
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
        // Room name field at the top
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Room Name',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Buttons
        if (isImageLoaded) ...[
          isCreating
              ? ElevatedButton(onPressed: onSaveTable, child: const Text('Save Table'))
              : ElevatedButton(onPressed: onAddTable, child: const Text('New Table')),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: onSaveRoom, child: const Text('Save Room')),
        ] else ...[
          ElevatedButton(onPressed: onAddImage, child: const Text('Add Image')),
        ],

        const SizedBox(height: 10),

        // Table details (active table only)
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
                  decoration: const InputDecoration(
                    labelText: "Tag ID",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => onTagIdChanged?.call(int.tryParse(value)),
                  controller: TextEditingController(
                      text: tables[activeTableIndex!].tagId?.toString() ?? ""),
                ),
                const SizedBox(height: 10),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Seats",
                    border: OutlineInputBorder(),
                  ),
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
