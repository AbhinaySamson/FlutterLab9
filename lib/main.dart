import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MaterialApp(
    title: "Update Product Details",
    home: ProductsApp(),
    debugShowCheckedModeBanner: false,
  ));
}

class ProductsApp extends StatefulWidget {
  const ProductsApp({super.key});

  @override
  State<ProductsApp> createState() => _ProductsAppState();
}

class _ProductsAppState extends State<ProductsApp> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  String _productName = "";
  String? _docId;
  String _message = "";

  Future<void> _searchProduct() async {
    String name = _searchController.text.trim();
    if (name.isNotEmpty) {
      final query = await FirebaseFirestore.instance
          .collection("products_details")
          .where("name", isEqualTo: name)
          .get();

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        final product = doc.data();

        setState(() {
          _productName = product["name"];
          _quantityController.text = product["quantity"].toString();
          _priceController.text = product["price"].toString();
          _docId = doc.id; // store doc id for update
          _message = "";
        });
      } else {
        setState(() {
          _productName = "";
          _quantityController.clear();
          _priceController.clear();
          _docId = null;
          _message = "Product not found";
        });
      }
    }
  }


  Future<void> _updateProduct() async {
    if (_docId != null) {
      await FirebaseFirestore.instance
          .collection("products_details")
          .doc(_docId)
          .update({
        "quantity": double.parse(_quantityController.text),
        "price": double.parse(_priceController.text)
      });

      setState(() {
        _message = " Product details updated successfully!";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Update Product Details"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: "Enter Product Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _searchProduct,
              child: const Text("Search"),
            ),
            const SizedBox(height: 20),

            if (_productName.isNotEmpty) ...[
              Text("Product: $_productName", style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
              TextField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: "Enter New Quantity",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: "Enter New Price",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _updateProduct,
                child: const Text("Update"),
              ),
            ],
            const SizedBox(height: 20),
            if (_message.isNotEmpty)
              Text(_message, style: const TextStyle(color: Colors.green, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
