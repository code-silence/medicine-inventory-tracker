class InventoryItem {
  String id;
  String name;
  String category; // medicine, syringe, or epi
  String unit;
  int totalStock;
  int remainingStock;

  InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.totalStock,
    required this.remainingStock,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'unit': unit,
      'totalStock': totalStock,
      'remainingStock': remainingStock,
    };
  }

  factory InventoryItem.fromMap(Map data) {
    return InventoryItem(
      id: data['id'],
      name: data['name'],
      category: data['category'],
      unit: data['unit'],
      totalStock: data['totalStock'],
      remainingStock: data['remainingStock'],
    );
  }
}
