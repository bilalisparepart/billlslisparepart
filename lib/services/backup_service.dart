import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:bilalli_spare_part_manager/models/part.dart';
import 'package:bilalli_spare_part_manager/models/transaction.dart';
import 'package:bilalli_spare_part_manager/models/customer.dart';
import 'package:bilalli_spare_part_manager/services/database_service.dart';

class BackupService {
  static const String _backupVersion = '1.0';
  static const String _appName = 'BILALLI Spare Part Manager';

  /// Creates a backup of all data and returns the file path
  static Future<Map<String, dynamic>> createBackup() async {
    // Fetch all data
    final parts = DatabaseService.getAllParts();
    final transactions = DatabaseService.getAllTransactions();
    final customers = DatabaseService.getAllCustomers();

    // Create backup structure
    final backup = {
      'version': _backupVersion,
      'appName': _appName,
      'createdAt': DateTime.now().toIso8601String(),
      'counts': {
        'parts': parts.length,
        'transactions': transactions.length,
        'customers': customers.length,
      },
      'data': {
        'parts': parts.map((p) => p.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
        'customers': customers.map((c) => c.toJson()).toList(),
      },
    };

    return backup;
  }

  /// Exports backup to a JSON file and opens share sheet
  static Future<bool> exportBackup() async {
    try {
      final backup = await createBackup();
      final jsonString = const JsonEncoder.withIndent('  ').convert(backup);

      // Create temporary file
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().toIso8601String().split('T')[0];
      final fileName = 'bilalli_backup_$timestamp.json';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsString(jsonString);

      // Share the file
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'BILALLI Backup - $timestamp',
        ),
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Validates backup file structure
  static bool validateBackup(Map<String, dynamic> backup) {
    try {
      // Check required fields
      if (!backup.containsKey('version')) return false;
      if (!backup.containsKey('data')) return false;

      final data = backup['data'] as Map<String, dynamic>;
      if (!data.containsKey('parts')) return false;
      if (!data.containsKey('transactions')) return false;
      if (!data.containsKey('customers')) return false;

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Imports backup from a JSON file
  /// Returns a map with counts of imported items or null on failure
  static Future<Map<String, int>?> importBackup() async {
    try {
      // Pick file
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      final file = result.files.first;
      String jsonString;

      // Read file content
      if (file.bytes != null) {
        // Web platform
        jsonString = utf8.decode(file.bytes!);
      } else if (file.path != null) {
        // Mobile/Desktop platform
        final fileHandle = File(file.path!);
        jsonString = await fileHandle.readAsString();
      } else {
        return null;
      }

      // Parse JSON
      final backup = jsonDecode(jsonString) as Map<String, dynamic>;

      // Validate structure
      if (!validateBackup(backup)) {
        return null;
      }

      final data = backup['data'] as Map<String, dynamic>;

      // Parse data
      final partsJson = data['parts'] as List<dynamic>;
      final transactionsJson = data['transactions'] as List<dynamic>;
      final customersJson = data['customers'] as List<dynamic>;

      final parts = partsJson
          .map((p) => Part.fromJson(p as Map<String, dynamic>))
          .toList();
      final transactions = transactionsJson
          .map((t) => Transaction.fromJson(t as Map<String, dynamic>))
          .toList();
      final customers = customersJson
          .map((c) => Customer.fromJson(c as Map<String, dynamic>))
          .toList();

      // Clear existing data and restore
      await DatabaseService.clearAllData();

      // Import all data
      for (final part in parts) {
        await DatabaseService.addPart(part);
      }
      for (final transaction in transactions) {
        await DatabaseService.addTransaction(transaction);
      }
      for (final customer in customers) {
        await DatabaseService.addCustomer(customer);
      }

      return {
        'parts': parts.length,
        'transactions': transactions.length,
        'customers': customers.length,
      };
    } catch (e) {
      return null;
    }
  }

  /// Gets backup info without importing
  static Future<Map<String, dynamic>?> getBackupInfo() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      final file = result.files.first;
      String jsonString;

      if (file.bytes != null) {
        jsonString = utf8.decode(file.bytes!);
      } else if (file.path != null) {
        final fileHandle = File(file.path!);
        jsonString = await fileHandle.readAsString();
      } else {
        return null;
      }

      final backup = jsonDecode(jsonString) as Map<String, dynamic>;

      if (!validateBackup(backup)) {
        return null;
      }

      return {
        'version': backup['version'],
        'createdAt': backup['createdAt'],
        'counts': backup['counts'],
      };
    } catch (e) {
      return null;
    }
  }
}
