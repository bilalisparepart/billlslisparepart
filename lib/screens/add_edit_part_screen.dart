import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:bilalli_spare_part_manager/models/part.dart';
import 'package:bilalli_spare_part_manager/providers/parts_provider.dart';

class AddEditPartScreen extends StatefulWidget {
  final Part? part; // null for Add, non-null for Edit

  const AddEditPartScreen({super.key, this.part});

  @override
  State<AddEditPartScreen> createState() => _AddEditPartScreenState();
}

class _AddEditPartScreenState extends State<AddEditPartScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  late TextEditingController _nameController;
  late TextEditingController _brandController;
  late TextEditingController _skuController;
  late TextEditingController _compatibilityController;
  late TextEditingController _locationController;
  late TextEditingController _costPriceController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _stockController;
  late TextEditingController _minAlertController;
  late TextEditingController _notesController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final p = widget.part;
    _nameController = TextEditingController(text: p?.name ?? '');
    _brandController = TextEditingController(text: p?.brand ?? '');
    _skuController = TextEditingController(text: p?.sku ?? '');
    _compatibilityController = TextEditingController(text: p?.compatibility ?? '');
    _locationController = TextEditingController(text: p?.location ?? '');
    _costPriceController = TextEditingController(text: p?.costPrice.toString() ?? '');
    _sellingPriceController = TextEditingController(text: p?.sellingPrice.toString() ?? '');
    _stockController = TextEditingController(text: p?.currentStock.toString() ?? '');
    _minAlertController = TextEditingController(text: p?.minAlertLevel.toString() ?? '5');
    _notesController = TextEditingController(text: p?.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _skuController.dispose();
    _compatibilityController.dispose();
    _locationController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _stockController.dispose();
    _minAlertController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final name = _nameController.text;
        final brand = _brandController.text.isEmpty ? null : _brandController.text;
        final sku = _skuController.text.isEmpty ? null : _skuController.text;
        final compatibility = _compatibilityController.text.isEmpty ? null : _compatibilityController.text;
        final location = _locationController.text.isEmpty ? null : _locationController.text;
        final costPrice = double.parse(_costPriceController.text);
        final sellingPrice = double.parse(_sellingPriceController.text);
        final currentStock = int.parse(_stockController.text);
        final minAlertLevel = int.parse(_minAlertController.text);
        final notes = _notesController.text.isEmpty ? null : _notesController.text;

        // Warning if Selling < Cost
        if (sellingPrice < costPrice) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Warning'),
              content: const Text('Selling price is lower than cost price. Continue?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('CONTINUE')),
              ],
            ),
          );
          if (confirm != true) {
            setState(() => _isLoading = false);
            return;
          }
        }

        if (!mounted) return;

        final provider = context.read<PartsProvider>();

        if (widget.part == null) {
          // Add new
          final newPart = Part(
            id: _uuid.v4(),
            name: name,
            brand: brand,
            sku: sku,
            compatibility: compatibility,
            location: location,
            costPrice: costPrice,
            sellingPrice: sellingPrice,
            currentStock: currentStock,
            minAlertLevel: minAlertLevel,
            notes: notes,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          await provider.addPart(newPart);
        } else {
          // Update existing
          widget.part!
            ..name = name
            ..brand = brand
            ..sku = sku
            ..compatibility = compatibility
            ..location = location
            ..costPrice = costPrice
            ..sellingPrice = sellingPrice
            ..currentStock = currentStock
            ..minAlertLevel = minAlertLevel
            ..notes = notes
            ..updatedAt = DateTime.now(); // Provider calls updatePart which also sets updatedAt but setting it here is fine
          
          await provider.updatePart(widget.part!);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Part saved successfully')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Part'),
        content: const Text('Are you sure you want to delete this part? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      setState(() => _isLoading = true);
      try {
        await context.read<PartsProvider>().deletePart(widget.part!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Part deleted')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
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
    final isEditing = widget.part != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Part' : 'Add New Part'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _isLoading ? null : _delete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Part Name *'),
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _brandController,
                      decoration: const InputDecoration(labelText: 'Brand'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _skuController,
                      decoration: const InputDecoration(labelText: 'Shop SKU'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _compatibilityController,
                decoration: const InputDecoration(labelText: 'Compatibility'),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location / Shelf'),
              ),
              const SizedBox(height: 24),
              Text('Pricing & Stock', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _costPriceController,
                      decoration: const InputDecoration(labelText: 'Cost Price *', prefixText: '\$'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Invalid';
                        if (double.parse(v) <= 0) return '> 0';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _sellingPriceController,
                      decoration: const InputDecoration(labelText: 'Selling Price *', prefixText: '\$'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Invalid';
                        if (double.parse(v) <= 0) return '> 0';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      decoration: const InputDecoration(labelText: 'Current Stock *'),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (int.tryParse(v) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _minAlertController,
                      decoration: const InputDecoration(labelText: 'Min Alert Level'),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (int.tryParse(v) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('SAVE PART'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
