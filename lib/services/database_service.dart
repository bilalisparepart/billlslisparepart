import 'package:hive_flutter/hive_flutter.dart';
import 'package:bilalli_spare_part_manager/models/part.dart';
import 'package:bilalli_spare_part_manager/models/transaction.dart';
import 'package:bilalli_spare_part_manager/models/customer.dart';

class DatabaseService {
  static const String _partsBoxName = 'parts';
  static const String _transactionsBoxName = 'transactions';
  static const String _customersBoxName = 'customers';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register Adapters
    Hive.registerAdapter(PartAdapter());
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(CustomerAdapter());

    // Open Boxes
    await Hive.openBox<Part>(_partsBoxName);
    await Hive.openBox<Transaction>(_transactionsBoxName);
    await Hive.openBox<Customer>(_customersBoxName);
  }

  // Parts
  static Box<Part> get _partsBox => Hive.box<Part>(_partsBoxName);

  static List<Part> getAllParts() {
    return _partsBox.values.toList();
  }

  static Future<void> addPart(Part part) async {
    await _partsBox.put(part.id, part);
  }

  static Future<void> updatePart(Part part) async {
    await part.save();
  }

  static Future<void> deletePart(String id) async {
    await _partsBox.delete(id);
  }

  // Transactions
  static Box<Transaction> get _transactionsBox => Hive.box<Transaction>(_transactionsBoxName);

  static List<Transaction> getAllTransactions() {
    return _transactionsBox.values.toList();
  }

  static Future<void> addTransaction(Transaction transaction) async {
    await _transactionsBox.put(transaction.id, transaction);
  }

  // Customers
  static Box<Customer> get _customersBox => Hive.box<Customer>(_customersBoxName);

  static List<Customer> getAllCustomers() {
    return _customersBox.values.toList();
  }

  static Customer? getCustomer(String id) {
    return _customersBox.get(id);
  }

  static Future<void> addCustomer(Customer customer) async {
    await _customersBox.put(customer.id, customer);
  }

  static Future<void> updateCustomer(Customer customer) async {
    await customer.save();
  }

  static Future<void> deleteCustomer(String id) async {
    await _customersBox.delete(id);
  }

  static List<Transaction> getTransactionsForCustomer(String customerId) {
    return _transactionsBox.values
        .where((t) => t.customerId == customerId)
        .toList();
  }

  // Clear all data (for backup restore)
  static Future<void> clearAllData() async {
    await _partsBox.clear();
    await _transactionsBox.clear();
    await _customersBox.clear();
  }
}
