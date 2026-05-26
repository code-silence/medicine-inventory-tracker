import 'package:hive/hive.dart';
import '../models/inventory_item.dart';

class HiveService {
  final Box box = Hive.box('inventoryBox');

  // ADD ITEM
  Future<void> addItem(InventoryItem item) async {
    await box.put(item.id, item.toMap());
  }

  // GET ALL ITEMS
  List<InventoryItem> getAllItems() {
    final data = box.values.toList();
    return data.map((e) => InventoryItem.fromMap(e)).toList();
  }

  // DELETE ITEM
  Future<void> deleteItem(String id) async {
    await box.delete(id);
  }

  // UPDATE ITEM STOCK
  Future<void> updateItem(InventoryItem item) async {
    await box.put(item.id, item.toMap());
  }
}