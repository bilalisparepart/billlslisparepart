import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:bilalli_spare_part_manager/models/part.dart';
import 'package:bilalli_spare_part_manager/models/transaction.dart';
import 'package:bilalli_spare_part_manager/services/database_service.dart';

class PartsProvider extends ChangeNotifier {
  List<Part> _parts = [];
  String _searchQuery = '';
  bool _isLoading = false;
  final _uuid = const Uuid();

  // Getters
  List<Part> get parts => _filteredParts;
  List<Part> get lowStockParts => _parts.where((p) => p.currentStock <= p.minAlertLevel).toList();
  int get totalParts => _parts.length;
  int get lowStockCount => lowStockParts.length;
  bool get isLoading => _isLoading;

  List<Part> get _filteredParts {
    if (_searchQuery.isEmpty) return _parts;
    final query = _searchQuery.toLowerCase();
    return _parts.where((p) => 
      p.name.toLowerCase().contains(query) ||
      (p.brand?.toLowerCase().contains(query) ?? false) ||
      (p.compatibility?.toLowerCase().contains(query) ?? false)
    ).toList();
  }

  // Methods
  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadParts() async {
    _isLoading = true;
    notifyListeners();
    
    _parts = DatabaseService.getAllParts();
    // Sort by updated recently
    _parts.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPart(Part part) async {
    await DatabaseService.addPart(part);
    await loadParts();
  }

  Future<void> updatePart(Part part) async {
    part.updatedAt = DateTime.now();
    await DatabaseService.updatePart(part);
    await loadParts();
  }

  Future<void> deletePart(String id) async {
    await DatabaseService.deletePart(id);
    await loadParts();
  }

  Future<void> incrementStock(String id) async {
    final part = _parts.firstWhere((p) => p.id == id);
    part.currentStock++;
    await updatePart(part);
  }

  Future<void> decrementStock(String id) async {
    final part = _parts.firstWhere((p) => p.id == id);
    if (part.currentStock > 0) {
      part.currentStock--;
      await updatePart(part);
    }
  }

  Future<void> sellPart(String id, int qty, String? customer, String? vehicle, {String? customerId}) async {
    final part = _parts.firstWhere((p) => p.id == id);
    
    if (part.currentStock < qty) {
      throw Exception('Not enough stock');
    }

    // 1. Update Stock
    part.currentStock -= qty;
    part.updatedAt = DateTime.now();
    await DatabaseService.updatePart(part);

    // 2. Create Transaction
    final transaction = Transaction(
      id: _uuid.v4(),
      partId: part.id,
      partName: part.name,
      type: 'SALE',
      quantity: qty,
      unitPrice: part.sellingPrice,
      totalAmount: part.sellingPrice * qty,
      profit: (part.sellingPrice - part.costPrice) * qty,
      customerName: customer,
      vehicleRef: vehicle,
      createdAt: DateTime.now(),
      customerId: customerId,
    );

    // 3. Save Transaction
    await DatabaseService.addTransaction(transaction);

    // Reload parts to reflect changes
    await loadParts();
  }
}
