import 'package:flutter/material.dart';

class AddProductPage extends StatelessWidget {
  final String stationId;
  const AddProductPage({super.key, required this.stationId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: const Center(child: Text("🔧 Add product form will go here.")),
    );
  }
}
