import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:bilalli_spare_part_manager/services/pdf_service.dart';
import 'package:bilalli_spare_part_manager/utils/formatters.dart';
import 'package:bilalli_spare_part_manager/theme/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // Markup Calculator
  final _costPriceController = TextEditingController();
  final _marginController = TextEditingController();
  double? _calculatedSellingPrice;
  double? _calculatedProfit;

  // Reverse Markup Calculator
  final _reverseCostController = TextEditingController();
  final _reverseSellingController = TextEditingController();
  double? _calculatedMargin;
  double? _calculatedReverseProfit;

  // Sales Report Date Range
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _isGeneratingSalesReport = false;
  bool _isGeneratingInventoryReport = false;

  @override
  void dispose() {
    _costPriceController.dispose();
    _marginController.dispose();
    _reverseCostController.dispose();
    _reverseSellingController.dispose();
    super.dispose();
  }

  void _calculateMarkup() {
    final cost = double.tryParse(_costPriceController.text);
    final margin = double.tryParse(_marginController.text);

    if (cost != null && cost > 0 && margin != null) {
      setState(() {
        _calculatedSellingPrice = cost * (1 + margin / 100);
        _calculatedProfit = _calculatedSellingPrice! - cost;
      });
    } else {
      setState(() {
        _calculatedSellingPrice = null;
        _calculatedProfit = null;
      });
    }
  }

  void _calculateReverseMarkup() {
    final cost = double.tryParse(_reverseCostController.text);
    final selling = double.tryParse(_reverseSellingController.text);

    if (cost != null && cost > 0 && selling != null && selling > 0) {
      setState(() {
        _calculatedMargin = ((selling - cost) / cost) * 100;
        _calculatedReverseProfit = selling - cost;
      });
    } else {
      setState(() {
        _calculatedMargin = null;
        _calculatedReverseProfit = null;
      });
    }
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _generateSalesReport() async {
    setState(() => _isGeneratingSalesReport = true);

    try {
      final success = await PdfService.generateSalesReport(_startDate, _endDate);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Sales report generated!' : 'Failed to generate report'),
            backgroundColor: success ? AppTheme.successColor : AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingSalesReport = false);
      }
    }
  }

  Future<void> _generateInventoryReport() async {
    setState(() => _isGeneratingInventoryReport = true);

    try {
      final success = await PdfService.generateInventoryReport();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Inventory report generated!' : 'Failed to generate report'),
            backgroundColor: success ? AppTheme.successColor : AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingInventoryReport = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Tools'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Calculators Section
            Text(
              'Calculators',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            // Markup Calculator
            _buildMarkupCalculator(),
            const SizedBox(height: 16),

            // Reverse Markup Calculator
            _buildReverseMarkupCalculator(),

            const SizedBox(height: 32),

            // Reports Section
            Text(
              'PDF Reports',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            // Sales Report
            _buildSalesReportCard(),
            const SizedBox(height: 16),

            // Inventory Report
            _buildInventoryReportCard(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMarkupCalculator() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calculate, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  'Markup Calculator',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Calculate selling price based on cost and desired margin',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _costPriceController,
                    decoration: const InputDecoration(
                      labelText: 'Cost Price',
                      prefixText: '\$ ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => _calculateMarkup(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _marginController,
                    decoration: const InputDecoration(
                      labelText: 'Margin',
                      suffixText: '%',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => _calculateMarkup(),
                  ),
                ),
              ],
            ),
            if (_calculatedSellingPrice != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          'Selling Price',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          AppFormatters.toCurrency(_calculatedSellingPrice!),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppTheme.successColor,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          'Profit',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          AppFormatters.toCurrency(_calculatedProfit!),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppTheme.successColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReverseMarkupCalculator() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.percent, color: Colors.orange[700]),
                const SizedBox(width: 8),
                Text(
                  'Reverse Markup Calculator',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Find your margin percentage from cost and selling price',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _reverseCostController,
                    decoration: const InputDecoration(
                      labelText: 'Cost Price',
                      prefixText: '\$ ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => _calculateReverseMarkup(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _reverseSellingController,
                    decoration: const InputDecoration(
                      labelText: 'Selling Price',
                      prefixText: '\$ ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => _calculateReverseMarkup(),
                  ),
                ),
              ],
            ),
            if (_calculatedMargin != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _calculatedMargin! >= 0
                      ? AppTheme.successColor.withValues(alpha: 0.1)
                      : AppTheme.errorColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          'Margin',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '${_calculatedMargin!.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: _calculatedMargin! >= 0 ? AppTheme.successColor : AppTheme.errorColor,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          'Profit',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          AppFormatters.toCurrency(_calculatedReverseProfit!),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: _calculatedReverseProfit! >= 0 ? AppTheme.successColor : AppTheme.errorColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSalesReportCard() {
    final dateFormat = DateFormat('MMM d, yyyy');
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.receipt_long, color: Colors.purple[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sales Report',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Generate a PDF with all sales in the selected date range',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _selectStartDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Start Date',
                        prefixIcon: Icon(Icons.calendar_today, size: 20),
                      ),
                      child: Text(dateFormat.format(_startDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: _selectEndDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'End Date',
                        prefixIcon: Icon(Icons.calendar_today, size: 20),
                      ),
                      child: Text(dateFormat.format(_endDate)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isGeneratingSalesReport ? null : _generateSalesReport,
                icon: _isGeneratingSalesReport
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.picture_as_pdf),
                label: Text(_isGeneratingSalesReport ? 'GENERATING...' : 'GENERATE SALES REPORT'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryReportCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory, color: Colors.teal[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Inventory Report',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Generate a PDF snapshot of current inventory with stock levels and values',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Includes all parts, stock levels, low stock alerts, and total inventory value',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isGeneratingInventoryReport ? null : _generateInventoryReport,
                icon: _isGeneratingInventoryReport
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.picture_as_pdf),
                label: Text(_isGeneratingInventoryReport ? 'GENERATING...' : 'GENERATE INVENTORY REPORT'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
