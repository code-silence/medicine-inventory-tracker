import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'dart:math';

class AddItemScreen extends StatefulWidget {
  final Map? item;

  const AddItemScreen({super.key, this.item});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final nameController = TextEditingController();
  final stockController = TextEditingController();

  String category = 'medicine';
  String unit = 'vial';

  final box = Hive.box('inventoryBox');

  void saveItem() async {
    if (nameController.text.isEmpty || stockController.text.isEmpty) return;
    final parsedStock = int.tryParse(stockController.text) ?? 0;

    if (widget.item != null) {
      // update existing
      final id = widget.item!['id'];
      final updated = {
        'id': id,
        'name': nameController.text.trim(),
        'category': category,
        'unit': unit,
        'totalStock': parsedStock,
        'remainingStock': parsedStock,
      };

      await box.put(id, updated);
    } else {
      final id = Random().nextInt(999999).toString();

      final item = {
        'id': id,
        'name': nameController.text.trim(),
        'category': category,
        'unit': unit,
        'totalStock': parsedStock,
        'remainingStock': parsedStock,
      };

      await box.put(id, item);
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success"),
        content: Text(
          widget.item != null
              ? "Item updated successfully"
              : "Item added successfully",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    if (widget.item != null) {
      nameController.text = widget.item!['name'] ?? '';
      final rem = widget.item!['remainingStock']?.toString() ?? '';
      stockController.text = rem;
      category = widget.item!['category'] ?? 'medicine';
      unit =
          widget.item!['unit'] ??
          (category == 'medicine'
              ? 'vial'
              : category == 'syringe'
              ? 'piece'
              : 'box');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Item")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Item Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Total Stock",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField(
              initialValue: category,
              items: const [
                DropdownMenuItem(value: 'medicine', child: Text("Medicine")),
                DropdownMenuItem(value: 'syringe', child: Text("Syringe")),
                DropdownMenuItem(value: 'epi', child: Text("EPI Logistics")),
              ],
              onChanged: (value) {
                setState(() {
                  category = value!;
                  unit = category == 'medicine'
                      ? 'vial'
                      : category == 'syringe'
                      ? 'piece'
                      : 'box';
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Category",
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveItem,
                child: const Text("Save Item"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
