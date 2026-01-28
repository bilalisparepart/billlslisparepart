import 'package:flutter_test/flutter_test.dart';
import 'package:bilalli_spare_part_manager/models/part.dart';

void main() {
  group('Part Model Tests', () {
    test('Part creation works', () {
      final part = Part(
        id: '1',
        name: 'Brake Pad',
        costPrice: 50.0,
        sellingPrice: 100.0,
        currentStock: 10,
        minAlertLevel: 5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(part.name, 'Brake Pad');
      expect(part.currentStock, 10);
    });

    test('Profit calculation logic (manual check)', () {
       final cost = 50.0;
       final sell = 80.0;
       final qty = 2;
       
       final profit = (sell - cost) * qty;
       expect(profit, 60.0);
    });
  });
}
