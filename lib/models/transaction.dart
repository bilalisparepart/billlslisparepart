import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 1)
class Transaction extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String partId;

  @HiveField(2)
  late String partName;

  @HiveField(3)
  late String type; // 'SALE' or 'RESTOCK'

  @HiveField(4)
  late int quantity;

  @HiveField(5)
  late double unitPrice;

  @HiveField(6)
  late double totalAmount;

  @HiveField(7)
  late double profit;

  @HiveField(8)
  String? customerName;

  @HiveField(9)
  String? vehicleRef;

  @HiveField(10)
  late DateTime createdAt;

  @HiveField(11)
  String? customerId;

  Transaction({
    required this.id,
    required this.partId,
    required this.partName,
    required this.type,
    required this.quantity,
    required this.unitPrice,
    required this.totalAmount,
    required this.profit,
    this.customerName,
    this.vehicleRef,
    required this.createdAt,
    this.customerId,
  });

  // JSON serialization for backup/restore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'partId': partId,
      'partName': partName,
      'type': type,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalAmount': totalAmount,
      'profit': profit,
      'customerName': customerName,
      'vehicleRef': vehicleRef,
      'createdAt': createdAt.toIso8601String(),
      'customerId': customerId,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      partId: json['partId'] as String,
      partName: json['partName'] as String,
      type: json['type'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      profit: (json['profit'] as num).toDouble(),
      customerName: json['customerName'] as String?,
      vehicleRef: json['vehicleRef'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      customerId: json['customerId'] as String?,
    );
  }
}
