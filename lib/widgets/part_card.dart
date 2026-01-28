import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bilalli_spare_part_manager/models/part.dart';
import 'package:bilalli_spare_part_manager/providers/parts_provider.dart';
import 'package:bilalli_spare_part_manager/utils/formatters.dart';
import 'package:bilalli_spare_part_manager/widgets/stock_badge.dart';
import 'package:bilalli_spare_part_manager/widgets/sell_dialog.dart';

class PartCard extends StatelessWidget {
  final Part part;
  final VoidCallback onTap;

  const PartCard({
    super.key,
    required this.part,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      part.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  StockBadge(
                    stock: part.currentStock,
                    minAlertLevel: part.minAlertLevel,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${part.brand ?? "No Brand"} • ${part.location ?? "No Location"}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    AppFormatters.toCurrency(part.sellingPrice),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    color: Colors.grey[600],
                    onPressed: () {
                      context.read<PartsProvider>().decrementStock(part.id);
                    },
                  ),
                  Text(
                    '${part.currentStock}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: Colors.grey[600],
                    onPressed: () {
                      context.read<PartsProvider>().incrementStock(part.id);
                    },
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => SellDialog(part: part),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(80, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('SELL'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
