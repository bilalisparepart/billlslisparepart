import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bilalli_spare_part_manager/models/part.dart';
import 'package:bilalli_spare_part_manager/models/customer.dart';
import 'package:bilalli_spare_part_manager/providers/parts_provider.dart';
import 'package:bilalli_spare_part_manager/providers/transactions_provider.dart';
import 'package:bilalli_spare_part_manager/providers/customers_provider.dart';

class SellDialog extends StatefulWidget {
  final Part part;

  const SellDialog({super.key, required this.part});

  @override
  State<SellDialog> createState() => _SellDialogState();
}

class _SellDialogState extends State<SellDialog> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController(text: '1');
  final _customerController = TextEditingController();
  final _vehicleController = TextEditingController();
  bool _isLoading = false;
  Customer? _selectedCustomer;

  @override
  void initState() {
    super.initState();
    // Load customers if not already loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomersProvider>().loadCustomers();
    });
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _customerController.dispose();
    _vehicleController.dispose();
    super.dispose();
  }

  void _onCustomerSelected(Customer? customer) {
    setState(() {
      _selectedCustomer = customer;
      if (customer != null) {
        _customerController.text = customer.name;
        _vehicleController.text = customer.vehicleInfo ?? '';
      } else {
        _customerController.clear();
        _vehicleController.clear();
      }
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        final qty = int.parse(_qtyController.text);
        final customer = _customerController.text.isEmpty ? null : _customerController.text;
        final vehicle = _vehicleController.text.isEmpty ? null : _vehicleController.text;

        await context.read<PartsProvider>().sellPart(
          widget.part.id,
          qty,
          customer,
          vehicle,
          customerId: _selectedCustomer?.id,
        );

        if (mounted) {
          // Update transactions list
          await context.read<TransactionsProvider>().loadTransactions();

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sale recorded successfully')),
          );
          Navigator.of(context).pop(true); // Return true on success
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Sell ${widget.part.name}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Available Stock: ${widget.part.currentStock}'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _qtyController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter quantity';
                  }
                  final qty = int.tryParse(value);
                  if (qty == null || qty <= 0) {
                    return 'Invalid quantity';
                  }
                  if (qty > widget.part.currentStock) {
                    return 'Not enough stock';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Customer Selection Dropdown
              Consumer<CustomersProvider>(
                builder: (context, provider, _) {
                  final customers = provider.allCustomers;
                  return DropdownButtonFormField<Customer?>(
                    initialValue: _selectedCustomer,
                    decoration: const InputDecoration(
                      labelText: 'Select Customer (Optional)',
                      prefixIcon: Icon(Icons.person_search),
                    ),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem<Customer?>(
                        value: null,
                        child: Text('No customer / New customer'),
                      ),
                      ...customers.map((c) => DropdownMenuItem<Customer?>(
                        value: c,
                        child: Text(
                          c.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )),
                    ],
                    onChanged: _onCustomerSelected,
                  );
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _customerController,
                decoration: InputDecoration(
                  labelText: 'Customer Name (Optional)',
                  enabled: _selectedCustomer == null,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _vehicleController,
                decoration: InputDecoration(
                  labelText: 'Vehicle/Reference (Optional)',
                  enabled: _selectedCustomer == null,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(false),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading 
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Text('CONFIRM SALE'),
        ),
      ],
    );
  }
}
