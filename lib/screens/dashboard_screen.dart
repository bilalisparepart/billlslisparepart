import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bilalli_spare_part_manager/providers/parts_provider.dart';
import 'package:bilalli_spare_part_manager/providers/transactions_provider.dart';
import 'package:bilalli_spare_part_manager/widgets/part_card.dart';
import 'package:bilalli_spare_part_manager/widgets/search_bar.dart';
import 'package:bilalli_spare_part_manager/widgets/empty_state.dart';
import 'package:bilalli_spare_part_manager/screens/add_edit_part_screen.dart';
import 'package:bilalli_spare_part_manager/screens/settings_screen.dart';
import 'package:bilalli_spare_part_manager/screens/reports_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load data when screen init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartsProvider>().loadParts();
      context.read<TransactionsProvider>().loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.asset(
                'assets/images/logo.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            const Text('BILALLI'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.description_outlined),
            tooltip: 'Reports & Tools',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Part',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEditPartScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: AppSearchBar(
              onChanged: (value) {
                context.read<PartsProvider>().search(value);
              },
            ),
          ),
          
          // Stats Row
          Consumer2<PartsProvider, TransactionsProvider>(
            builder: (context, partsProvider, transProvider, _) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem(context, 'Total', '${partsProvider.totalParts}'),
                    _buildStatItem(context, 'Low Stock', '${partsProvider.lowStockCount}', isWarning: partsProvider.lowStockCount > 0),
                    _buildStatItem(context, 'Today Sales', '${transProvider.todaySales.length}'),
                  ],
                ),
              );
            },
          ),
          
          // Parts List
          Expanded(
            child: Consumer<PartsProvider>(
              builder: (context, provider, _) {
                // Show loading indicator while loading
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (provider.parts.isEmpty) {
                  // If raw parts is empty, show "Add your first part"
                  if (provider.totalParts == 0) {
                     return EmptyState(
                      message: 'No parts yet. Add your first part!',
                      icon: Icons.inventory_2_outlined,
                      actionLabel: 'ADD PART',
                      onAction: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddEditPartScreen()),
                        );
                      },
                    );
                  }
                  
                  // If just search result is empty
                  return const EmptyState(
                    message: 'No parts found matching your search.',
                    icon: Icons.search_off,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.parts.length,
                  itemBuilder: (context, index) {
                    final part = provider.parts[index];
                    return PartCard(
                      part: part,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => AddEditPartScreen(part: part)),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, {bool isWarning = false}) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: isWarning ? Theme.of(context).colorScheme.error : null,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
