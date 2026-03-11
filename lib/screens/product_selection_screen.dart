import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'sales_tracking_screen.dart';

class ProductSelectionScreen extends StatefulWidget {
  final int sessionId;

  const ProductSelectionScreen({super.key, required this.sessionId});

  @override
  State<ProductSelectionScreen> createState() => _ProductSelectionScreenState();
}

class _ProductSelectionScreenState extends State<ProductSelectionScreen> {
  List<Map<String, dynamic>> products = [];
  Map<int, TextEditingController> qtyControllers = {};

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final data = await DatabaseHelper.instance.getProducts();
    setState(() {
      products = data;
      for (var p in data) {
        qtyControllers[p['id']] = TextEditingController();
      }
    });
  }

  Future<void> proceed() async {
    for (var p in products) {
      final text = qtyControllers[p['id']]!.text;

      if (text.isNotEmpty) {
        await DatabaseHelper.instance.insertSalesItem(
          widget.sessionId,
          p['id'],
          int.parse(text),
        );
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SalesTrackingScreen(sessionId: widget.sessionId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Products")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...products.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(child: Text(p['name'])),
                  SizedBox(
                    width: 80,
                    child: TextField(
                      controller: qtyControllers[p['id']],
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: "Qty"),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: proceed,
            child: const Text("Start Selling"),
          ),
        ],
      ),
    );
  }
}
