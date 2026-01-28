import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:bilalli_spare_part_manager/services/database_service.dart';

class PdfService {
  static final _currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  static final _dateFormat = DateFormat('MMM d, yyyy');
  static final _dateTimeFormat = DateFormat('MMM d, yyyy h:mm a');

  /// Generate and share Sales Report PDF
  static Future<bool> generateSalesReport(DateTime startDate, DateTime endDate) async {
    try {
      // Fetch transactions within date range
      final allTransactions = DatabaseService.getAllTransactions();
      final transactions = allTransactions.where((t) {
        return t.type == 'SALE' &&
            t.createdAt.isAfter(startDate.subtract(const Duration(days: 1))) &&
            t.createdAt.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();

      // Sort by date (newest first)
      transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      // Calculate totals
      final totalRevenue = transactions.fold<double>(0, (sum, t) => sum + t.totalAmount);
      final totalProfit = transactions.fold<double>(0, (sum, t) => sum + t.profit);
      final totalUnits = transactions.fold<int>(0, (sum, t) => sum + t.quantity);

      // Create PDF
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          header: (context) => _buildHeader('Sales Report'),
          footer: (context) => _buildFooter(context),
          build: (context) => [
            // Date Range
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Period: ${_dateFormat.format(startDate)} - ${_dateFormat.format(endDate)}'),
                  pw.Text('Generated: ${_dateTimeFormat.format(DateTime.now())}'),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Summary Section
            pw.Text('Summary', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Row(
              children: [
                _buildSummaryCard('Total Revenue', _currencyFormat.format(totalRevenue)),
                pw.SizedBox(width: 10),
                _buildSummaryCard('Total Profit', _currencyFormat.format(totalProfit)),
                pw.SizedBox(width: 10),
                _buildSummaryCard('Transactions', '${transactions.length}'),
                pw.SizedBox(width: 10),
                _buildSummaryCard('Units Sold', '$totalUnits'),
              ],
            ),
            pw.SizedBox(height: 20),

            // Transactions Table
            pw.Text('Transactions', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),

            if (transactions.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                child: pw.Center(child: pw.Text('No sales in this period')),
              )
            else
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                cellStyle: const pw.TextStyle(fontSize: 9),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                cellPadding: const pw.EdgeInsets.all(6),
                headers: ['Date', 'Part Name', 'Qty', 'Unit Price', 'Total', 'Profit', 'Customer'],
                data: transactions.map((t) => [
                  _dateFormat.format(t.createdAt),
                  t.partName.length > 20 ? '${t.partName.substring(0, 20)}...' : t.partName,
                  '${t.quantity}',
                  _currencyFormat.format(t.unitPrice),
                  _currencyFormat.format(t.totalAmount),
                  _currencyFormat.format(t.profit),
                  t.customerName ?? '-',
                ]).toList(),
              ),
          ],
        ),
      );

      // Save and share
      return await _saveAndShare(pdf, 'sales_report');
    } catch (e) {
      return false;
    }
  }

  /// Generate and share Inventory Report PDF
  static Future<bool> generateInventoryReport() async {
    try {
      // Fetch all parts
      final parts = DatabaseService.getAllParts();
      
      // Sort by name
      parts.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

      // Calculate totals
      final totalParts = parts.length;
      final lowStockParts = parts.where((p) => p.currentStock <= p.minAlertLevel).toList();
      final totalCostValue = parts.fold<double>(0, (sum, p) => sum + (p.costPrice * p.currentStock));
      final totalSellingValue = parts.fold<double>(0, (sum, p) => sum + (p.sellingPrice * p.currentStock));

      // Create PDF
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          header: (context) => _buildHeader('Inventory Report'),
          footer: (context) => _buildFooter(context),
          build: (context) => [
            // Generated Date
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text('Generated: ${_dateTimeFormat.format(DateTime.now())}'),
            ),
            pw.SizedBox(height: 20),

            // Summary Section
            pw.Text('Summary', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Row(
              children: [
                _buildSummaryCard('Total Parts', '$totalParts'),
                pw.SizedBox(width: 10),
                _buildSummaryCard('Low Stock', '${lowStockParts.length}', isWarning: lowStockParts.isNotEmpty),
                pw.SizedBox(width: 10),
                _buildSummaryCard('Cost Value', _currencyFormat.format(totalCostValue)),
                pw.SizedBox(width: 10),
                _buildSummaryCard('Selling Value', _currencyFormat.format(totalSellingValue)),
              ],
            ),
            pw.SizedBox(height: 20),

            // Low Stock Alert
            if (lowStockParts.isNotEmpty) ...[
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColors.amber50,
                  border: pw.Border.all(color: PdfColors.amber),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Row(
                  children: [
                    pw.Text('! ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.amber800)),
                    pw.Text('${lowStockParts.length} part(s) are below minimum stock level'),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
            ],

            // Inventory Table
            pw.Text('All Parts', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),

            if (parts.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                child: pw.Center(child: pw.Text('No parts in inventory')),
              )
            else
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                cellStyle: const pw.TextStyle(fontSize: 9),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                cellPadding: const pw.EdgeInsets.all(6),
                headers: ['Part Name', 'Brand', 'Cost', 'Sell Price', 'Stock', 'Min', 'Status'],
                data: parts.map((p) {
                  final isLowStock = p.currentStock <= p.minAlertLevel;
                  return [
                    p.name.length > 18 ? '${p.name.substring(0, 18)}...' : p.name,
                    p.brand ?? '-',
                    _currencyFormat.format(p.costPrice),
                    _currencyFormat.format(p.sellingPrice),
                    '${p.currentStock}',
                    '${p.minAlertLevel}',
                    isLowStock ? 'LOW' : 'OK',
                  ];
                }).toList(),
              ),
          ],
        ),
      );

      // Save and share
      return await _saveAndShare(pdf, 'inventory_report');
    } catch (e) {
      return false;
    }
  }

  static pw.Widget _buildHeader(String title) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'BILALLI',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey800,
                ),
              ),
              pw.Text(
                'Spare Part Manager',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              ),
            ],
          ),
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300)),
      ),
      padding: const pw.EdgeInsets.only(top: 10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'BILALLI Spare Part Manager',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
          pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryCard(String label, String value, {bool isWarning = false}) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: isWarning ? PdfColors.amber50 : PdfColors.blue50,
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: isWarning ? PdfColors.amber800 : PdfColors.blue800,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
            ),
          ],
        ),
      ),
    );
  }

  static Future<bool> _saveAndShare(pw.Document pdf, String fileNamePrefix) async {
    try {
      final bytes = await pdf.save();
      final timestamp = DateTime.now().toIso8601String().split('T')[0];
      final fileName = 'bilalli_${fileNamePrefix}_$timestamp.pdf';

      // Use printing package for cross-platform sharing/printing
      await Printing.sharePdf(
        bytes: bytes,
        filename: fileName,
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}
