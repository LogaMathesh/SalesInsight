import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'product_selection_screen.dart';

class SalesStartScreen extends StatefulWidget {
  const SalesStartScreen({super.key});

  @override
  State<SalesStartScreen> createState() => _SalesStartScreenState();
}

class _SalesStartScreenState extends State<SalesStartScreen> {
  final areaController = TextEditingController();

  Future<void> startSession() async {
    if (areaController.text.isEmpty) return;

    final now = DateTime.now().toIso8601String();

    final sessionId = await DatabaseHelper.instance.createSession(
      now,
      areaController.text,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ProductSelectionScreen(sessionId: sessionId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Start Sales")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: areaController,
              decoration: const InputDecoration(labelText: "Area Name"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(onPressed: startSession, child: const Text("Start")),
          ],
        ),
      ),
    );
  }
}
