import '../imports.dart';

class HomeToolbarRight extends StatefulWidget {
  final int? selectedTableIndex;
  final VoidCallback onCustomerDetailsUpdated;
  
  const HomeToolbarRight({
    super.key, 
    required this.selectedTableIndex,
    required this.onCustomerDetailsUpdated,
  });

  @override
  State<HomeToolbarRight> createState() => _HomeToolbarRightState();
}

class _HomeToolbarRightState extends State<HomeToolbarRight> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usedSeatsController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _paidController = TextEditingController();
  final TextEditingController _infoController = TextEditingController();
  TableStatus _selectedStatus = TableStatus.unset;

  @override
  void dispose() {
    _nameController.dispose();
    _usedSeatsController.dispose();
    _accountController.dispose();
    _paidController.dispose();
    _infoController.dispose();
    super.dispose();
  }

  void _updateControllers(TableRect? table) {
    if (table == null) return;
    
    _nameController.text = table.customerDetails.name;
    _usedSeatsController.text = table.customerDetails.usedSeats.toString();
    _accountController.text = table.customerDetails.accountNumber;
    _paidController.text = table.customerDetails.paidNumber;
    _infoController.text = table.customerDetails.info;
    _selectedStatus = table.customerDetails.status;
  }

  Future<void> deleteRoom(BuildContext context) async {
    final roomProvider = Provider.of<RoomProvider>(context, listen: false);
    final room = roomProvider.selectedRoom;
    if (room == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete room?'),
        content: Text("Are you sure you want to delete the room '${room.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              roomProvider.deleteRoom(room);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Room '${room.name}' deleted")),
              );
            },
            child: const Text("Delete"),
          ),
        ],
      )
    );
  }

  void _saveCustomerDetails() {
    final roomProvider = Provider.of<RoomProvider>(context, listen: false);
    final room = roomProvider.selectedRoom;
    
    if (room == null || widget.selectedTableIndex == null) return;
    
    final table = room.tables[widget.selectedTableIndex!];
    
    // Update customer details
    table.customerDetails = CustomerDetails(
      status: _selectedStatus,
      name: _nameController.text,
      usedSeats: int.tryParse(_usedSeatsController.text) ?? 0,
      accountNumber: _accountController.text,
      paidNumber: _paidController.text,
      info: _infoController.text,
    );
    
    // Save to shared preferences
    roomProvider.saveRooms();
    
    // Refresh UI
    widget.onCustomerDetailsUpdated();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Customer details saved!")),
    );
  }

  void _clearCustomerDetails() {
    final roomProvider = Provider.of<RoomProvider>(context, listen: false);
    final room = roomProvider.selectedRoom;
    
    if (room == null || widget.selectedTableIndex == null) return;
    
    final table = room.tables[widget.selectedTableIndex!];
    
    // Reset customer details
    table.customerDetails = CustomerDetails();
    
    // Update controllers
    _updateControllers(table);
    
    // Save to shared preferences
    roomProvider.saveRooms();
    
    // Refresh UI
    setState(() {});
    widget.onCustomerDetailsUpdated();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Customer details cleared!")),
    );
  }

    String _getStatusText(TableStatus status) {
    switch (status) {
      case TableStatus.free:
        return "Free";
      case TableStatus.occupied:
        return "Occupied";
      case TableStatus.reserved:
        return "Reserved";
      case TableStatus.unset:
      default:
        return "Unset";
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomProvider = Provider.of<RoomProvider>(context);
    final room = roomProvider.selectedRoom;
    
    // Get the selected table if available
    TableRect? selectedTable;
    if (widget.selectedTableIndex != null && room != null && room.tables.length > widget.selectedTableIndex!) {
      selectedTable = room.tables[widget.selectedTableIndex!];
      
      // Update controllers when table changes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateControllers(selectedTable);
      });
    }

    return SizedBox(
      width: 200,
      child: Column(
        children: [
          // Room management buttons
          ElevatedButton(
            onPressed: () {
              final room = roomProvider.selectedRoom;
              if (room == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("No room selected")),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditRoomPage(roomToEdit: room),
                ),
              );
            },
            child: const Text('Edit this room'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => deleteRoom(context),
            child: const Text('Delete this room'),
          ),
          const SizedBox(height: 20),
          
          // Table details section
          if (selectedTable != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Table Details", 
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      const Text("Tag ID: ", 
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(selectedTable.tagId?.toString() ?? "Not set"),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text("Seats: ", 
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(selectedTable.seats?.toString() ?? "Not set"),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Customer Details Section
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Customer Details", 
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 15),
                  
                  // Status Dropdown
                  const Text("Status:", style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<TableStatus>(
                    value: _selectedStatus,
                    isExpanded: true,
                    onChanged: (TableStatus? newValue) {
                      setState(() {
                        _selectedStatus = newValue ?? TableStatus.unset;

                        // Update table immediately
                        final roomProvider = Provider.of<RoomProvider>(context, listen: false);
                        final room = roomProvider.selectedRoom;
                        if (room != null && widget.selectedTableIndex != null) {
                          final table = room.tables[widget.selectedTableIndex!];
                          table.customerDetails = table.customerDetails.copyWith(
                            status: _selectedStatus,
                          );
                          widget.onCustomerDetailsUpdated(); // refresh HomePage overlay
                        }
                      });
                    },
                    items: TableStatus.values.map((TableStatus status) {
                      return DropdownMenuItem<TableStatus>(
                        value: status,
                        child: Text(_getStatusText(status)),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 10),
                  
                  // Name Field
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Customer Name",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Used Seats Field
                  TextField(
                    controller: _usedSeatsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Used Seats",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Account Number Field
                  TextField(
                    controller: _accountController,
                    decoration: const InputDecoration(
                      labelText: "Account Number",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Paid Number Field
                  TextField(
                    controller: _paidController,
                    decoration: const InputDecoration(
                      labelText: "Paid Number",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Info Text Field
                  TextField(
                    controller: _infoController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: "Additional Info",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  
                  // Save and Clear Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: _saveCustomerDetails,
                        child: const Text("Save"),
                      ),
                      ElevatedButton(
                        onPressed: _clearCustomerDetails,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                        child: const Text("Clear"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else if (room != null && room.tables.isNotEmpty) ...[
            const Text("Select a table to view details",
                style: TextStyle(fontStyle: FontStyle.italic)),
          ] else if (room != null) ...[
            const Text("No tables in this room",
                style: TextStyle(fontStyle: FontStyle.italic)),
          ]
        ],
      ),
    );
  }
}