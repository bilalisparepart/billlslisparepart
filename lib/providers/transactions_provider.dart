import 'package:flutter/foundation.dart';
import 'package:bilalli_spare_part_manager/models/transaction.dart';
import 'package:bilalli_spare_part_manager/services/database_service.dart';

class TransactionsProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;

  // Getters
  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  
  List<Transaction> get todaySales {
    final now = DateTime.now();
    return _transactions.where((t) {
      return t.createdAt.year == now.year &&
             t.createdAt.month == now.month &&
             t.createdAt.day == now.day &&
             t.type == 'SALE';
    }).toList();
  }

  double get todayProfit => todaySales.fold(0, (sum, t) => sum + t.profit);

  // Methods
  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    
    _transactions = DatabaseService.getAllTransactions();
    // Sort by newest first
    _transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction(Transaction transaction) async {
    await DatabaseService.addTransaction(transaction);
    await loadTransactions();
  }
}
