import 'package:flutter/foundation.dart';
import 'package:bilalli_spare_part_manager/models/transaction.dart';
import 'package:bilalli_spare_part_manager/services/database_service.dart';

enum DateRange { today, thisWeek, thisMonth, last30Days, allTime }

class AnalyticsProvider extends ChangeNotifier {
  List<Transaction> _allTransactions = [];
  DateRange _selectedRange = DateRange.thisMonth;
  bool _isLoading = false;

  // Getters
  DateRange get selectedRange => _selectedRange;
  bool get isLoading => _isLoading;

  List<Transaction> get _filteredTransactions {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    
    return _allTransactions.where((t) {
      if (t.type != 'SALE') return false; // Only count sales
      
      switch (_selectedRange) {
        case DateRange.today:
          return t.createdAt.isAfter(startOfToday) || 
                 t.createdAt.isAtSameMomentAs(startOfToday);
        case DateRange.thisWeek:
          final startOfWeek = startOfToday.subtract(Duration(days: now.weekday - 1));
          return t.createdAt.isAfter(startOfWeek) || 
                 t.createdAt.isAtSameMomentAs(startOfWeek);
        case DateRange.thisMonth:
          final startOfMonth = DateTime(now.year, now.month, 1);
          return t.createdAt.isAfter(startOfMonth) || 
                 t.createdAt.isAtSameMomentAs(startOfMonth);
        case DateRange.last30Days:
          final thirtyDaysAgo = startOfToday.subtract(const Duration(days: 30));
          return t.createdAt.isAfter(thirtyDaysAgo);
        case DateRange.allTime:
          return true;
      }
    }).toList();
  }

  // Summary Statistics
  double get totalRevenue {
    return _filteredTransactions.fold(0, (sum, t) => sum + t.totalAmount);
  }

  double get totalProfit {
    return _filteredTransactions.fold(0, (sum, t) => sum + t.profit);
  }

  int get numberOfSales {
    return _filteredTransactions.length;
  }

  int get unitsSold {
    return _filteredTransactions.fold(0, (sum, t) => sum + t.quantity);
  }

  // Daily Profit Data for Line Chart
  List<DailyProfit> get dailyProfitData {
    final transactions = _filteredTransactions;
    
    // Group transactions by day
    final Map<String, double> profitByDay = {};
    
    for (final t in transactions) {
      final dateKey = '${t.createdAt.year}-${t.createdAt.month.toString().padLeft(2, '0')}-${t.createdAt.day.toString().padLeft(2, '0')}';
      profitByDay[dateKey] = (profitByDay[dateKey] ?? 0) + t.profit;
    }
    
    // Sort by date and convert to list
    final sortedKeys = profitByDay.keys.toList()..sort();
    
    // Limit to last 14 days for readability
    final keysToShow = sortedKeys.length > 14 
        ? sortedKeys.sublist(sortedKeys.length - 14) 
        : sortedKeys;
    
    return keysToShow.map((key) {
      final parts = key.split('-');
      return DailyProfit(
        date: DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2])),
        profit: profitByDay[key]!,
      );
    }).toList();
  }

  // Top Selling Parts by Quantity
  List<PartSales> get topSellingParts {
    final transactions = _filteredTransactions;
    final Map<String, int> salesByPart = {};
    final Map<String, String> partNames = {};
    
    for (final t in transactions) {
      salesByPart[t.partId] = (salesByPart[t.partId] ?? 0) + t.quantity;
      partNames[t.partId] = t.partName;
    }
    
    final sortedEntries = salesByPart.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    // Return top 5
    return sortedEntries.take(5).map((entry) {
      return PartSales(
        partId: entry.key,
        partName: partNames[entry.key]!,
        quantity: entry.value,
      );
    }).toList();
  }

  // Most Profitable Parts
  List<PartProfit> get mostProfitableParts {
    final transactions = _filteredTransactions;
    final Map<String, double> profitByPart = {};
    final Map<String, String> partNames = {};
    
    for (final t in transactions) {
      profitByPart[t.partId] = (profitByPart[t.partId] ?? 0) + t.profit;
      partNames[t.partId] = t.partName;
    }
    
    final sortedEntries = profitByPart.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    // Return top 5
    return sortedEntries.take(5).map((entry) {
      return PartProfit(
        partId: entry.key,
        partName: partNames[entry.key]!,
        totalProfit: entry.value,
      );
    }).toList();
  }

  // Methods
  void setDateRange(DateRange range) {
    _selectedRange = range;
    notifyListeners();
  }

  Future<void> loadAnalytics() async {
    _isLoading = true;
    notifyListeners();
    
    _allTransactions = DatabaseService.getAllTransactions();
    
    _isLoading = false;
    notifyListeners();
  }
}

// Data classes for chart data
class DailyProfit {
  final DateTime date;
  final double profit;

  DailyProfit({required this.date, required this.profit});
}

class PartSales {
  final String partId;
  final String partName;
  final int quantity;

  PartSales({required this.partId, required this.partName, required this.quantity});
}

class PartProfit {
  final String partId;
  final String partName;
  final double totalProfit;

  PartProfit({required this.partId, required this.partName, required this.totalProfit});
}
