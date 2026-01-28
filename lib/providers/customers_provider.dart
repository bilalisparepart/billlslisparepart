import 'package:flutter/foundation.dart';
import 'package:bilalli_spare_part_manager/models/customer.dart';
import 'package:bilalli_spare_part_manager/models/transaction.dart';
import 'package:bilalli_spare_part_manager/services/database_service.dart';

class CustomersProvider extends ChangeNotifier {
  List<Customer> _customers = [];
  String _searchQuery = '';
  bool _isLoading = false;

  // Getters
  List<Customer> get customers => _filteredCustomers;
  List<Customer> get allCustomers => _customers;
  int get totalCustomers => _customers.length;
  bool get isLoading => _isLoading;

  List<Customer> get _filteredCustomers {
    if (_searchQuery.isEmpty) return _customers;
    final query = _searchQuery.toLowerCase();
    return _customers.where((c) =>
      c.name.toLowerCase().contains(query) ||
      (c.phone?.toLowerCase().contains(query) ?? false) ||
      (c.vehicleInfo?.toLowerCase().contains(query) ?? false)
    ).toList();
  }

  // Methods
  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadCustomers() async {
    _isLoading = true;
    notifyListeners();
    
    _customers = DatabaseService.getAllCustomers();
    // Sort alphabetically by name
    _customers.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCustomer(Customer customer) async {
    await DatabaseService.addCustomer(customer);
    await loadCustomers();
  }

  Future<void> updateCustomer(Customer customer) async {
    customer.updatedAt = DateTime.now();
    await DatabaseService.updateCustomer(customer);
    await loadCustomers();
  }

  Future<void> deleteCustomer(String id) async {
    await DatabaseService.deleteCustomer(id);
    await loadCustomers();
  }

  Customer? getCustomerById(String id) {
    try {
      return _customers.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Transaction> getTransactionsForCustomer(String customerId) {
    return DatabaseService.getTransactionsForCustomer(customerId);
  }

  double getTotalSpentByCustomer(String customerId) {
    final transactions = getTransactionsForCustomer(customerId);
    return transactions.fold(0, (sum, t) => sum + t.totalAmount);
  }

  int getPurchaseCountForCustomer(String customerId) {
    return getTransactionsForCustomer(customerId).length;
  }
}
