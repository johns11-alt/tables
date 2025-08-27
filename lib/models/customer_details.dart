import '../imports.dart';

class CustomerDetails {
  TableStatus status;
  String name;
  int usedSeats;
  String accountNumber;
  String paidNumber;
  String info;

  CustomerDetails({
    this.status = TableStatus.unset,
    this.name = "",
    this.usedSeats = 0,
    this.accountNumber = "",
    this.paidNumber = "",
    this.info = "",
  });

  Map<String, dynamic> toMap() => {
    'status': status.index,
    'name': name,
    'usedSeats': usedSeats,
    'accountNumber': accountNumber,
    'paidNumber': paidNumber,
    'info': info,
  };

  factory CustomerDetails.fromMap(Map<String, dynamic> map) => CustomerDetails(
    status: TableStatus.values[map['status'] ?? 0],
    name: map['name'] ?? "",
    usedSeats: map['usedSeats'] ?? 0,
    accountNumber: map['accountNumber'] ?? "",
    paidNumber: map['paidNumber'] ?? "",
    info: map['info'] ?? "",
  );

  CustomerDetails copyWith({
    TableStatus? status,
    String? name,
    int? usedSeats,
    String? accountNumber,
    String? paidNumber,
    String? info,
  }) {
    return CustomerDetails(
      status: status ?? this.status,
      name: name ?? this.name,
      usedSeats: usedSeats ?? this.usedSeats,
      accountNumber: accountNumber ?? this.accountNumber,
      paidNumber: paidNumber ?? this.paidNumber,
      info: info ?? this.info,
    );
  }
}
