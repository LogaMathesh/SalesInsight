import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> sessions = [];
  Map<int, double> sessionProfits = {};

  @override
  void initState() {
    super.initState();
    loadSessions();
  }

  Future<void> loadSessions() async {
    final data = await DatabaseHelper.instance.getSessions();
    Map<int, double> profits = {};

    for (var s in data) {
      final profit = await DatabaseHelper.instance.getSessionProfit(s['id']);
      profits[s['id']] = profit;
    }

    setState(() {
      sessions = data;
      sessionProfits = profits;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sales History")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: sessions.map((s) {
          final profit = sessionProfits[s['id']] ?? 0.0;

          return Card(
            child: ListTile(
              title: Text("Area: ${s['area']}"),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s['date']),
                  Text(
                    "Profit: ₹${profit.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HistoryDetailScreen(sessionId: s['id']),
                  ),
                );
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}
