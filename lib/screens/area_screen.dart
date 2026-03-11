import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class AreaScreen extends StatefulWidget {
  const AreaScreen({super.key});

  @override
  State<AreaScreen> createState() => _AreaScreenState();
}

class _AreaScreenState extends State<AreaScreen> {
  List<Map<String, dynamic>> areas = [];
  final controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadAreas();
  }

  Future<void> loadAreas() async {
    final data = await DatabaseHelper.instance.getAreas();
    setState(() {
      areas = data;
    });
  }

  Future<void> addArea() async {
    if (controller.text.isEmpty) return;

    await DatabaseHelper.instance.insertArea(controller.text);
    controller.clear();
    loadAreas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Area")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      labelText: "Add New Area",
                    ),
                  ),
                ),
                IconButton(onPressed: addArea, icon: const Icon(Icons.add)),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: areas.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(areas[index]['name']),
                  onTap: () {
                    Navigator.pop(context, areas[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
