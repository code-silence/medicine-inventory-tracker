import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  final inventoryBox = Hive.box('inventoryBox');
  final deliveryBox = Hive.box('deliveryBox');
  DateTime selectedDate = DateTime.now();

  String? selectedItemId;
  String district = "";
  int quantity = 0;

  List get items => inventoryBox.values.toList();

  void saveDelivery() {
    if (selectedItemId == null || district.isEmpty || quantity <= 0) return;

    final item = inventoryBox.get(selectedItemId);

    if (item == null) return;

    int remaining = item['remainingStock'];

    if (quantity > remaining) {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          title: Text("Error"),
          content: Text("Not enough stock"),
        ),
      );
      return;
    }

    // UPDATE STOCK
    item['remainingStock'] = remaining - quantity;
    inventoryBox.put(selectedItemId, item);

    // SAVE DELIVERY
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    deliveryBox.put(id, {
      'id': id,
      'itemName': item['name'],
      'category': item['category'],
      'district': district,
      'quantity': quantity,
      'date': selectedDate.toString(),
      'timestamp': selectedDate.millisecondsSinceEpoch,
    });

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success"),
        content: const Text("Delivery saved"),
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Delivery")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ITEM SELECT
            DropdownButtonFormField(
              value: selectedItemId,
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item['id'],
                  child: Text("${item['name']} (${item['remainingStock']})"),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedItemId = value as String;
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Select Item",
              ),
            ),

            const SizedBox(height: 12),

            // DISTRICT
            DropdownButtonFormField<String>(
              value: district.isEmpty ? null : district,
              items:
                  const [
                    "Mollarhat UHC",
                    "Fakirhat UHC",
                    "Chitalmari UHC",
                    "Bagerhat Sadar UHC",
                    "Kachua",
                    "Rampal",
                    "Mongla",
                    "Morrelganj",
                    "Sharankhola",
                    "Bagerhat Municipality",
                    "Mongla Municipality",
                  ].map((location) {
                    return DropdownMenuItem(
                      value: location,
                      child: Text(location),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  district = value ?? "";
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Select Location",
              ),
            ),

            const SizedBox(height: 12),

            // DATE
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );

                      if (picked != null) {
                        setState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      selectedDate.toLocal().toString().split(' ').first,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // QUANTITY
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Quantity",
              ),
              onChanged: (value) {
                quantity = int.tryParse(value) ?? 0;
              },
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveDelivery,
                child: const Text("Save Delivery"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
