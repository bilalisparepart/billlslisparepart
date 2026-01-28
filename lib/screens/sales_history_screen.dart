import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:bilalli_spare_part_manager/models/transaction.dart';
import 'package:bilalli_spare_part_manager/providers/transactions_provider.dart';
import 'package:bilalli_spare_part_manager/utils/formatters.dart';
import 'package:bilalli_spare_part_manager/widgets/search_bar.dart';
import 'package:bilalli_spare_part_manager/widgets/empty_state.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionsProvider>().loadTransactions();
    });
  }

  bool _matchesSearch(Transaction t) {
    if (_searchQuery.isEmpty) return true;
    final q = _searchQuery.toLowerCase();
    return t.partName.toLowerCase().contains(q) ||
           (t.customerName?.toLowerCase().contains(q) ?? false) ||
           (t.vehicleRef?.toLowerCase().contains(q) ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales History'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppSearchBar(
              hintText: 'Search part, customer...',
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          Expanded(
            child: Consumer<TransactionsProvider>(
              builder: (context, provider, _) {
                // Show loading indicator while loading
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final filtered = provider.transactions.where(_matchesSearch).toList();

                if (filtered.isEmpty) {
                  return const EmptyState(
                    message: 'No sales yet',
                    icon: Icons.history,
                  );
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final transaction = filtered[index];
                    final showHeader = index == 0 || 
                      !_isSameDay(filtered[index - 1].createdAt, transaction.createdAt);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showHeader)
                          _buildDateHeader(transaction.createdAt),
                        _buildTransactionItem(transaction),
                      ],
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

  bool _isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  Widget _buildDateHeader(DateTime date) {
    final now = DateTime.now();
    String label;
    if (_isSameDay(date, now)) {
      label = 'Today';
    } else if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
      label = 'Yesterday';
    } else {
      label = AppFormatters.toDate(date);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[200],
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.grey[700],
            ),
      ),
    );
  }

  Widget _buildTransactionItem(Transaction t) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    t.partName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  AppFormatters.toCurrency(t.totalAmount),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${t.quantity} x ${AppFormatters.toCurrency(t.unitPrice)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  'Profit: ${AppFormatters.toCurrency(t.profit)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            if (t.customerName != null || t.vehicleRef != null) ...[
              const Divider(),
              Row(
                children: [
                  if (t.customerName != null)
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.person, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Flexible(child: Text(t.customerName!, style: Theme.of(context).textTheme.bodySmall)),
                        ],
                      ),
                    ),
                  if (t.vehicleRef != null)
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.directions_car, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Flexible(child: Text(t.vehicleRef!, style: Theme.of(context).textTheme.bodySmall)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                DateFormat('h:mm a').format(t.createdAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
