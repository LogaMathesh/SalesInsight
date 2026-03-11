import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class SalesTrackingScreen extends StatefulWidget {
  final int sessionId;

  const SalesTrackingScreen({super.key, required this.sessionId});

  @override
  State<SalesTrackingScreen> createState() => _SalesTrackingScreenState();
}

class _SalesTrackingScreenState extends State<SalesTrackingScreen> {
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  Future<void> loadItems() async {
    final data = await DatabaseHelper.instance.getSessionItems(
      widget.sessionId,
    );
    setState(() => items = data);
  }

  Future<void> sell(Map<String, dynamic> item) async {
    int taken = item['quantity_taken'];
    int sold = item['quantity_sold'];

    if (sold >= taken) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cannot sell more than taken")),
      );
      return;
    }

    await DatabaseHelper.instance.updateSoldQty(
      widget.sessionId,
      item['product_id'],
      sold + 1,
    );

    loadItems();
  }

  void endSales() {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Selling")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...items.map(
            (item) => Card(
              child: ListTile(
                title: Text(item['name']),
                subtitle: Text(
                  "Taken: ${item['quantity_taken']} | Sold: ${item['quantity_sold']}",
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => sell(item),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(onPressed: endSales, child: const Text("End Sales")),
        ],
      ),
    );
  }
}
