import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:bilalli_spare_part_manager/providers/parts_provider.dart';
import 'package:bilalli_spare_part_manager/widgets/part_card.dart';
import 'package:bilalli_spare_part_manager/widgets/empty_state.dart';
import 'package:bilalli_spare_part_manager/screens/add_edit_part_screen.dart';
import 'package:bilalli_spare_part_manager/utils/formatters.dart';

class LowStockScreen extends StatefulWidget {
  const LowStockScreen({super.key});

  @override
  State<LowStockScreen> createState() => _LowStockScreenState();
}

class _LowStockScreenState extends State<LowStockScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartsProvider>().loadParts();
    });
  }

  Future<void> _shareList(BuildContext context) async {
    final parts = context.read<PartsProvider>().lowStockParts;
    if (parts.isEmpty) return;

    final buffer = StringBuffer();
    buffer.writeln(
      '⚠️ LOW STOCK REPORT - ${AppFormatters.toDateTime(DateTime.now())}',
    );
    buffer.writeln('----------------------------------------');

    for (var part in parts) {
      buffer.writeln('• ${part.name} (${part.brand ?? "Generic"})');
      buffer.writeln(
        '  Stock: ${part.currentStock} (Alert: ${part.minAlertLevel})',
      );
      buffer.writeln('  Location: ${part.location ?? "N/A"}');
      buffer.writeln('');
    }

    await SharePlus.instance.share(
      ShareParams(text: buffer.toString(), subject: 'Bilalli Low Stock Report'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Low Stock Alerts'),
        actions: [
          Consumer<PartsProvider>(
            builder: (context, provider, _) {
              return IconButton(
                icon: const Icon(Icons.share),
                onPressed: provider.lowStockParts.isEmpty
                    ? null
                    : () => _shareList(context),
              );
            },
          ),
        ],
      ),
      body: Consumer<PartsProvider>(
        builder: (context, provider, _) {
          final lowStockParts = provider.lowStockParts;

          if (lowStockParts.isEmpty) {
            return const EmptyState(
              message: 'All stocked up! No low stock alerts.',
              icon: Icons.check_circle_outline,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: lowStockParts.length,
            itemBuilder: (context, index) {
              final part = lowStockParts[index];
              return PartCard(
                part: part,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditPartScreen(part: part),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
