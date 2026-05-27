import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/add_item_screen.dart';
import 'package:hive/hive.dart';
import 'screens/delivery_screen.dart';
import 'widgets/empty_state.dart';

// Helper: push a page with a subtle fade+slide transition
Future<T?> pushWithTransition<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('inventoryBox');
  await Hive.openBox('deliveryBox');

  runApp(const MediStockApp());
}

class MediStockApp extends StatelessWidget {
  const MediStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MediStock',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        textTheme: GoogleFonts.poppinsTextTheme(),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final pages = const [
    HomeScreen(),
    StockScreen(),
    AnalyticsScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: pages[currentIndex],
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            children: [
              ...previousChildren,
              if (currentChild != null) currentChild,
            ],
          );
        },
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: "Stock",
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: "Analytics",
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: "History",
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();

  IconData getIcon(String category) {
    switch (category) {
      case 'medicine':
        return Icons.medication;
      case 'syringe':
        return Icons.healing;
      case 'epi':
        return Icons.local_shipping;
      default:
        return Icons.inventory_2;
    }
  }
}

class _HomeScreenState extends State<HomeScreen> {
  final box = Hive.box('inventoryBox');

  void editItem(BuildContext context, Map item) {
    pushWithTransition(context, AddItemScreen(item: item)).then((_) {
      setState(() {});
    });
  }

  List get items => box.values.toList();

  int get totalMedicines {
    return items.where((e) => e['category'] == 'medicine').length;
  }

  int get totalSyringes {
    return items.where((e) => e['category'] == 'syringe').length;
  }

  int get totalEpi {
    return items.where((e) => e['category'] == 'epi').length;
  }

  int get lowStock {
    return items.where((e) => (e['remainingStock'] ?? 0) <= 10).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.add_box),
                        title: const Text("Add Item"),
                        onTap: () {
                          Navigator.pop(context);
                          pushWithTransition(
                            context,
                            const AddItemScreen(),
                          ).then((_) => setState(() {}));
                        },
                      ),

                      ListTile(
                        leading: const Icon(Icons.local_shipping),
                        title: const Text("Add Delivery"),
                        onTap: () {
                          Navigator.pop(context);
                          pushWithTransition(
                            context,
                            const DeliveryScreen(),
                          ).then((_) => setState(() {}));
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        child: const Icon(Icons.add),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Welcome back, user👋",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),

              const SizedBox(height: 8),

              const Text(
                "Dashboard",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  _card(
                    "Medicines",
                    totalMedicines.toString(),
                    Icons.medication,
                  ),
                  const SizedBox(width: 10),
                  _card("Syringes", totalSyringes.toString(), Icons.healing),
                  const SizedBox(width: 10),
                  _card("Logistics", totalEpi.toString(), Icons.local_shipping),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  _card("Low Stock", lowStock.toString(), Icons.warning),
                  _card(
                    "Total Items",
                    items.length.toString(),
                    Icons.inventory_2,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                "Recent Items",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        title: "No Items Yet",
                        subtitle:
                            "Add medicines, syringes, or logistics to get started",
                        icon: Icons.inventory_2,
                      )
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];

                          return Dismissible(
                            key: Key(item['id'].toString()),

                            direction: DismissDirection.endToStart,

                            confirmDismiss: (direction) async {
                              return await showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Delete Item"),
                                  content: const Text(
                                    "Are you sure you want to delete this item?",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text("Cancel"),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text("Delete"),
                                    ),
                                  ],
                                ),
                              );
                            },

                            onDismissed: (direction) {
                              box.delete(item['id']);
                              setState(() {});
                            },

                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),

                            child: Card(
                              child: ListTile(
                                leading: Icon(getIcon(item['category'])),
                                title: Text(item['name']),
                                subtitle: Text(
                                  item['category'] == 'medicine'
                                      ? 'Medicine'
                                      : item['category'] == 'syringe'
                                      ? 'Syringe'
                                      : 'EPI Logistics',
                                ),
                                trailing: Text(
                                  "Stock: ${item['remainingStock']}",
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(String title, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 26, color: Colors.teal),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }

  IconData getIcon(String category) {
    switch (category) {
      case 'medicine':
        return Icons.medication;
      case 'syringe':
        return Icons.healing;
      case 'epi':
        return Icons.local_shipping;
      default:
        return Icons.inventory_2;
    }
  }
}

//dummy screens for now, will be replaced with actual screens later

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final box = Hive.box('inventoryBox');

  String selectedCategory = 'all';
  String searchText = '';

  List get items => box.values.toList();

  List get filteredItems {
    return items.where((item) {
      final matchCategory = selectedCategory == 'all'
          ? true
          : item['category'] == selectedCategory;

      final matchSearch = item['name'].toString().toLowerCase().contains(
        searchText.toLowerCase(),
      );

      return matchCategory && matchSearch;
    }).toList();
  }

  void deleteItem(String id) {
    box.delete(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Stock")),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // SEARCH BAR
            TextField(
              decoration: const InputDecoration(
                hintText: "Search item...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),

            const SizedBox(height: 10),

            // FILTER CHIPS
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip("All", "all"),
                _chip("Medicine", "medicine"),
                _chip("Syringe", "syringe"),
                _chip("EPI", "epi"),
              ],
            ),

            const SizedBox(height: 10),

            // LIST
            Expanded(
              child: filteredItems.isEmpty
                  ? const EmptyState(
                      title: "No Stock Found",
                      subtitle: "Try changing filter or add items",
                      icon: Icons.search_off,
                    )
                  : ListView.builder(
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];

                        final isLowStock = (item['remainingStock'] ?? 0) <= 10;

                        return Dismissible(
                          key: Key(item['id'].toString()),

                          direction: DismissDirection.endToStart,

                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text("Delete Item"),
                                content: const Text(
                                  "Are you sure you want to delete this item?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text("Cancel"),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text("Delete"),
                                  ),
                                ],
                              ),
                            );
                          },

                          onDismissed: (_) {
                            deleteItem(item['id']);
                          },

                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),

                          child: Card(
                            color: isLowStock
                                ? Colors.red.shade50
                                : Colors.white,
                            child: GestureDetector(
                              onLongPress: () {
                                pushWithTransition(
                                  context,
                                  AddItemScreen(item: item),
                                ).then((_) => setState(() {}));
                              },
                              child: ListTile(
                                leading: Icon(
                                  item['category'] == 'medicine'
                                      ? Icons.medication
                                      : item['category'] == 'syringe'
                                      ? Icons.healing
                                      : Icons.local_shipping,
                                ),

                                title: Text(item['name']),

                                subtitle: Text(
                                  "Category: ${_categoryLabel(item['category'])}  |  Stock: ${item['remainingStock']}",
                                ),

                                trailing: isLowStock
                                    ? const Icon(
                                        Icons.warning,
                                        color: Colors.red,
                                      )
                                    : const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                      ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(String category) {
    if (category == 'medicine') return 'Medicine';
    if (category == 'syringe') return 'Syringe';
    if (category == 'epi') return 'EPI Logistics';
    return category.toString();
  }

  Widget _chip(String label, String value) {
    final isSelected = selectedCategory == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.teal : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : Colors.black),
        ),
      ),
    );
  }
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final box = Hive.box('inventoryBox');

  List get items => box.values.toList();

  int get medicineCount =>
      items.where((e) => e['category'] == 'medicine').length;

  int get syringeCount => items.where((e) => e['category'] == 'syringe').length;

  int get epiCount => items.where((e) => e['category'] == 'epi').length;

  int get lowStock =>
      items.where((e) => (e['remainingStock'] ?? 0) <= 10).length;

  int get totalStock {
    int total = 0;
    for (var item in items) {
      total += (item['remainingStock'] ?? 0) as int;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final total = (medicineCount + syringeCount + epiCount).toDouble();

    final double medicinePercent = total == 0 ? 0.0 : medicineCount / total;

    final double syringePercent = total == 0 ? 0.0 : syringeCount / total;

    final double epiPercent = total == 0 ? 0.0 : epiCount / total;

    return Scaffold(
      appBar: AppBar(title: const Text("Analytics")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Overview",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            // SUMMARY CARDS
            Row(
              children: [
                _card("Total Items", items.length.toString()),
                const SizedBox(width: 10),
                _card("Low Stock", lowStock.toString()),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                _card("Medicines", medicineCount.toString()),
                const SizedBox(width: 10),
                _card("Syringes", syringeCount.toString()),
                const SizedBox(width: 10),
                _card("Logistics", epiCount.toString()),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              "Category Distribution",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            // SIMPLE PIE STYLE VISUAL
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _circle("Medicine", medicinePercent, Colors.teal),
                _circle("Syringe", syringePercent, Colors.orange),
                _circle("Logistics", epiPercent, Colors.blue),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              "Stock Status",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            LinearProgressIndicator(
              value: totalStock == 0 ? 0 : totalStock / 1000,
              minHeight: 10,
              backgroundColor: Colors.grey.shade300,
              color: Colors.teal,
            ),

            const SizedBox(height: 10),

            Text("Total Remaining Stock: $totalStock"),
          ],
        ),
      ),
    );
  }

  Widget _card(String title, String value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circle(String label, double value, Color color) {
    return Column(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 6),
          ),
          child: Center(
            child: Text(
              "${(value * 100).toStringAsFixed(0)}%",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final box = Hive.box('deliveryBox');

  String search = "";
  String selectedLocation = "all";

  List get items => box.values.toList();

  List get filteredItems {
    final list = items.where((item) {
      final matchSearch = item['itemName'].toString().toLowerCase().contains(
        search.toLowerCase(),
      );

      final matchLocation = selectedLocation == "all"
          ? true
          : item['district'] == selectedLocation;

      return matchSearch && matchLocation;
    }).toList();

    int _ts(Map item) {
      try {
        if (item['timestamp'] != null) return item['timestamp'] as int;
        return DateTime.parse(item['date'].toString()).millisecondsSinceEpoch;
      } catch (_) {
        return 0;
      }
    }

    list.sort((a, b) => _ts(b).compareTo(_ts(a)));

    return list;
  }

  void deleteHistory(String id) {
    box.delete(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("History")),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // SEARCH
            TextField(
              decoration: const InputDecoration(
                hintText: "Search item...",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  search = value;
                });
              },
            ),

            const SizedBox(height: 10),

            // LOCATION FILTER
            DropdownButtonFormField<String>(
              initialValue: selectedLocation,
              items: [
                const DropdownMenuItem(
                  value: "all",
                  child: Text("All Locations"),
                ),
                ...[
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
                ].map((e) {
                  return DropdownMenuItem(value: e, child: Text(e));
                }),
              ],
              onChanged: (value) {
                setState(() {
                  selectedLocation = value!;
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Filter Location",
              ),
            ),

            const SizedBox(height: 10),

            // LIST
            Expanded(
              child: filteredItems.isEmpty
                  ? const EmptyState(
                      title: "No History",
                      subtitle: "Delivery records will appear here",
                      icon: Icons.history,
                    )
                  : ListView.builder(
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];

                        return Dismissible(
                          key: Key(item['id'].toString()),

                          direction: DismissDirection.endToStart,

                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text("Delete History"),
                                content: const Text(
                                  "Are you sure you want to delete this record?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text("Cancel"),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text("Delete"),
                                  ),
                                ],
                              ),
                            );
                          },

                          onDismissed: (_) {
                            deleteHistory(item['id']);
                          },

                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),

                          child: Card(
                            child: ListTile(
                              leading: const Icon(Icons.local_shipping),

                              title: Text(item['itemName']),

                              subtitle: Text(
                                "${item['district']} • ${item['quantity']} units",
                              ),

                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.calendar_today, size: 16),
                                  Text(() {
                                    try {
                                      final parsed = DateTime.parse(
                                        item['date'].toString(),
                                      );
                                      final dd = parsed.day.toString().padLeft(
                                        2,
                                        '0',
                                      );
                                      final mm = parsed.month
                                          .toString()
                                          .padLeft(2, '0');
                                      final yy = (parsed.year % 100)
                                          .toString()
                                          .padLeft(2, '0');
                                      return "$dd/$mm/$yy";
                                    } catch (_) {
                                      return item['date']
                                          .toString()
                                          .split(" ")
                                          .first;
                                    }
                                  }(), style: const TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
