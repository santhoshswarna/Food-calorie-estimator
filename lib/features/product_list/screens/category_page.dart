import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:e_commerce_website/features/product_details/screens/product_details_page.dart';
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

// 🔥 CORE FIX: Conditional Image Loading Helper
Widget _buildProductImage(String? imageUrl, {double? height, BoxFit fit = BoxFit.cover}) {
  if (imageUrl == null || imageUrl.isEmpty) {
    return const Center(child: Text('No Image'));
  }

  // Check if the path is a local asset path (for your current Firestore data)
  if (imageUrl.startsWith('assets/')) {
    return Image.asset(
      imageUrl,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => const Center(child: Text('Asset Load Error', style: TextStyle(color: Colors.red))),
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

class CategoryPage extends StatelessWidget {
  final String categoryName;

  const CategoryPage({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    // CRITICAL: Filter products where 'category' field equals the selected categoryName
    final productStream = FirebaseFirestore.instance
        .collection('products')
        .where('category', isEqualTo: categoryName)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName.toUpperCase()),
        backgroundColor: Colors.white, 
        foregroundColor: Colors.black,
        elevation: 1,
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
      
      // CORE CHANGE: Wrap the StreamBuilder in the background container
      body: _buildBackgroundContainer(
        StreamBuilder<QuerySnapshot>(
          stream: productStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('Error loading products.'));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text('No ${categoryName.toUpperCase()} products found.'));
            }

            final products = snapshot.data!.docs;
            return GridView.builder(
              padding: const EdgeInsets.all(10.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final productData = products[index].data() as Map<String, dynamic>;
                productData['id'] = products[index].id;
                final price = (productData['price'] as num?) ?? 0;

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailsPage(product: productData),
                      ),
                    );
                  },
                  child: Card(
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            // 🔥 CORE FIX IMPLEMENTATION 🔥
                            child: _buildProductImage(
                              productData['imageUrl'],
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(productData['name'] ?? 'No Name', style: const TextStyle(color: Colors.black)),
                        ),
                        Text(
                          '\$${price.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}