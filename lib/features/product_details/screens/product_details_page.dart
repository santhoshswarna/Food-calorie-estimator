import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:e_commerce_website/features/cart/screens/cart_page.dart'; 

// Helper function to create the themed background container
Widget _buildBackgroundContainer(Widget child) {
  return Container(
    decoration: BoxDecoration(
      image: const DecorationImage(
        image: AssetImage('assets/images/backgroundimage.png'),
        fit: BoxFit.cover,
        opacity: 0.1, 
      ),
      gradient: LinearGradient(
        colors: [
          Colors.black.withOpacity(0.1),
          Colors.black.withOpacity(0.05),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    ),
    child: child,
  );
}

// 🔥 CORE FIX: Conditional Image Loading Helper (Copied from products_page.dart)
Widget _buildProductImage(String? imageUrl, {double? height, BoxFit fit = BoxFit.cover}) {
  if (imageUrl == null || imageUrl.isEmpty) {
    return const Center(child: Text('No Image'));
  }

  // Check if the path is a local asset path
  if (imageUrl.startsWith('assets/')) {
    return Image.asset(
      imageUrl,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => const Center(child: Text('Asset Load Error')),
    );
  } else {
    // Treat the path as a network URL
    return Image.network(
      imageUrl,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.error, color: Colors.red)),
    );
  }
}
// END OF CORE FIX HELPER

class ProductDetailsPage extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailsPage({super.key, required this.product});

  Future<void> _addToCart(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to add to cart!')),
      );
      return;
    }

    // SAFELY READ PRICE - CRITICAL FIX
    final priceValue = (product['price'] as num?);
    if (priceValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Product price is invalid or missing.')),
      );
      return; 
    }

    final cartRef = FirebaseFirestore.instance
        .collection('carts')
        .doc(user.uid)
        .collection('items');

    // Create or update the item in the user's cart
    await cartRef.doc(product['id']).set({
      'name': product['name'],
      'price': priceValue,
      'imageUrl': product['imageUrl'],
      'quantity': 1,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Product added to cart!')),
    );
  }

  // Helper method to safely get text data, returning null if empty
  String? _getText(String key) {
    final value = product[key];
    if (value is String && value.isNotEmpty) {
      return value;
    }
    return null;
  }

  // Helper method to build a detail row (used conditionally)
  List<Widget> _buildDetailRow(String label, String? data) {
    if (data == null) return [];
    
    return [
      Text('$label: $data', style: const TextStyle(color: Colors.black87)),
      const SizedBox(height: 10),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final price = (product['price'] as num?) ?? 0;
    
    final description = _getText('description');
    final display = _getText('display');
    final processor = _getText('processor');
    final rearCamera = _getText('rearCamera');
    final storageOptions = _getText('storageOptions');
    final battery = _getText('battery');
    final ram = _getText('ram');
    final fit = _getText('fit');
    final features = _getText('features');
    final gender = _getText('gender');
    final theme = _getText('theme');
    final material = _getText('material');
    final connectivity = _getText('connectivity');
    final mic = _getText('mic');

    return Scaffold(
      appBar: AppBar(
        title: Text(product['name'] ?? 'Details'),
        backgroundColor: Colors.white, 
        foregroundColor: Colors.black,
        elevation: 1,
        // ADDED CART ICON HERE
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartPage()),
              );
            },
          ),
        ],
      ),
      
      // CORE CHANGE: Wrap the body content in the background container
      body: _buildBackgroundContainer(
        SingleChildScrollView(
          child: Column(
            children: [
              Center(
                // 🔥 CORE FIX IMPLEMENTATION 🔥
                child: _buildProductImage(
                  product['imageUrl'],
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Name and Price
                    Text(
                      product['name'] ?? 'Product Name',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    Text(
                      '\$${price.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 20, color: Colors.green),
                    ),
                    const SizedBox(height: 10),
                    
                    // Product Description (General)
                    if (description != null) ...[
                      Text(description, style: const TextStyle(color: Colors.black87)),
                      const SizedBox(height: 10),
                    ],

                    // Dynamic Detail Rows
                    ..._buildDetailRow('Display', display),
                    ..._buildDetailRow('Processor', processor),
                    ..._buildDetailRow('RAM', ram),
                    ..._buildDetailRow('Rear Camera', rearCamera),
                    ..._buildDetailRow('Storage Options', storageOptions),
                    ..._buildDetailRow('Battery', battery),
                    ..._buildDetailRow('Fit', fit),
                    ..._buildDetailRow('Features', features),
                    ..._buildDetailRow('Gender', gender),
                    ..._buildDetailRow('Theme', theme),
                    ..._buildDetailRow('Material', material),
                    ..._buildDetailRow('Connectivity', connectivity),
                    ..._buildDetailRow('Mic', mic),

                    // Final spacer before button
                    const SizedBox(height: 20), 

                    // Add to Cart Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _addToCart(context),
                        icon: const Icon(Icons.shopping_cart),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
                        label: const Text('Add to Cart', style: TextStyle(color: Colors.black)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}