import 'package:flutter/material.dart';
import 'package:bilalli_spare_part_manager/services/database_service.dart';
import 'package:bilalli_spare_part_manager/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.init();
  runApp(const BilalliApp());
}
