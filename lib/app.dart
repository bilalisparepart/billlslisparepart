import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bilalli_spare_part_manager/theme/app_theme.dart';
import 'package:bilalli_spare_part_manager/providers/parts_provider.dart';
import 'package:bilalli_spare_part_manager/providers/transactions_provider.dart';
import 'package:bilalli_spare_part_manager/providers/analytics_provider.dart';
import 'package:bilalli_spare_part_manager/providers/customers_provider.dart';
import 'package:bilalli_spare_part_manager/screens/main_screen.dart';

class BilalliApp extends StatelessWidget {
  const BilalliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PartsProvider()),
        ChangeNotifierProvider(create: (_) => TransactionsProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
        ChangeNotifierProvider(create: (_) => CustomersProvider()),
      ],
      child: MaterialApp(
        title: 'BILALLI Spare Parts',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainScreen(),
      ),
    );
  }
}
