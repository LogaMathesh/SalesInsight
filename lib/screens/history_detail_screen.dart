import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class HistoryDetailScreen extends StatefulWidget {
  final int sessionId;

  const HistoryDetailScreen({super.key, required this.sessionId});

  @override
  State<HistoryDetailScreen> createState() => _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends State<HistoryDetailScreen> {
  List<Map<String, dynamic>> items = [];
  double totalProfit = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await DatabaseHelper.instance.getSessionItems(
      widget.sessionId,
    );

    final profit = await DatabaseHelper.instance.getSessionProfit(
      widget.sessionId,
    );

    setState(() {
      items = data;
      totalProfit = profit;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Session Details")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...items.map(
            (i) => Card(
              child: ListTile(
                title: Text(i['name']),
                subtitle: Text(
                  "Taken: ${i['quantity_taken']} | Sold: ${i['quantity_sold']}",
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            color: Colors.green.shade100,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                "Total Profit: ₹${totalProfit.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
