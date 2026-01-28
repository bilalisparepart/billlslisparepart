import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bilalli_spare_part_manager/providers/transactions_provider.dart';
import 'package:bilalli_spare_part_manager/providers/analytics_provider.dart';
import 'package:bilalli_spare_part_manager/providers/customers_provider.dart';
import 'package:bilalli_spare_part_manager/screens/dashboard_screen.dart';
import 'package:bilalli_spare_part_manager/screens/sales_history_screen.dart';
import 'package:bilalli_spare_part_manager/screens/analytics_screen.dart';
import 'package:bilalli_spare_part_manager/screens/customers_screen.dart';
import 'package:bilalli_spare_part_manager/theme/app_theme.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    SalesHistoryScreen(),
    AnalyticsScreen(),
    CustomersScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          // Refresh data when switching tabs
          switch (index) {
            case 1: // History
              context.read<TransactionsProvider>().loadTransactions();
              break;
            case 2: // Analytics
              context.read<AnalyticsProvider>().loadAnalytics();
              break;
            case 3: // Customers
              context.read<CustomersProvider>().loadCustomers();
              break;
          }
        },
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Inventory',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            activeIcon: Icon(Icons.history_edu),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Customers',
          ),
        ],
      ),
    );
  }
}
