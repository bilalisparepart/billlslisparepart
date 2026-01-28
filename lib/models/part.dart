import 'package:hive/hive.dart';

part 'part.g.dart';

@HiveType(typeId: 0)
class Part extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? brand;

  @HiveField(3)
  String? sku;

  @HiveField(4)
  String? compatibility;

  @HiveField(5)
  String? location;

  @HiveField(6)
  late double costPrice;

  @HiveField(7)
  late double sellingPrice;

  @HiveField(8)
  late int currentStock;

  @HiveField(9)
  late int minAlertLevel;

  @HiveField(10)
  String? notes;

  @HiveField(11)
  late DateTime createdAt;

  @HiveField(12)
  late DateTime updatedAt;

  Part({
    required this.id,
    required this.name,
    this.brand,
    this.sku,
    this.compatibility,
    this.location,
    required this.costPrice,
    required this.sellingPrice,
    required this.currentStock,
    required this.minAlertLevel,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  // JSON serialization for backup/restore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'sku': sku,
      'compatibility': compatibility,
      'location': location,
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'currentStock': currentStock,
      'minAlertLevel': minAlertLevel,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Part.fromJson(Map<String, dynamic> json) {
    return Part(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String?,
      sku: json['sku'] as String?,
      compatibility: json['compatibility'] as String?,
      location: json['location'] as String?,
      costPrice: (json['costPrice'] as num).toDouble(),
      sellingPrice: (json['sellingPrice'] as num).toDouble(),
      currentStock: json['currentStock'] as int,
      minAlertLevel: json['minAlertLevel'] as int,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
