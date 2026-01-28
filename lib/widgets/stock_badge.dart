import 'package:flutter/material.dart';
import 'package:bilalli_spare_part_manager/theme/app_theme.dart';

class StockBadge extends StatelessWidget {
  final int stock;
  final int minAlertLevel;

  const StockBadge({
    super.key,
    required this.stock,
    required this.minAlertLevel,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    if (stock == 0) {
      color = AppTheme.errorColor;
      label = 'OUT OF STOCK';
    } else if (stock <= minAlertLevel) {
      color = AppTheme.warningColor;
      label = 'LOW STOCK';
    } else {
      color = AppTheme.successColor;
      label = 'IN STOCK';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
