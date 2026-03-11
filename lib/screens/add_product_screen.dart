import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final nameController = TextEditingController();
  final costController = TextEditingController();
  final sellingController = TextEditingController();

  Future<void> saveProduct() async {
    if (nameController.text.isEmpty ||
        costController.text.isEmpty ||
        sellingController.text.isEmpty) {
      return;
    }

    final product = Product(
      name: nameController.text,
      costPrice: double.parse(costController.text),
      sellingPrice: double.parse(sellingController.text),
    );

    await DatabaseHelper.instance.insertProduct(product.toMap());

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),

            TextField(
              controller: costController,
              decoration: const InputDecoration(labelText: "Cost Price"),
              keyboardType: TextInputType.number,
            ),

            TextField(
              controller: sellingController,
              decoration: const InputDecoration(labelText: "Selling Price"),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            ElevatedButton(onPressed: saveProduct, child: const Text("Save")),
          ],
        ),
      ),
    );
  }
}
