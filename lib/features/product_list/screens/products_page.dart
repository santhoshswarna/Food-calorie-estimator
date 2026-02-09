import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:e_commerce_website/features/product_details/screens/product_details_page.dart';
import 'package:e_commerce_website/features/cart/screens/cart_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'category_page.dart';
// 🔥 IMPORT YOUR CHAT PAGE HERE
import 'package:e_commerce_website/features/chat/screens/chat_page.dart'; 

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

// Conditional Image Loading Helper
Widget _buildProductImage(String? imageUrl, {double? height, BoxFit fit = BoxFit.cover}) {
  if (imageUrl == null || imageUrl.isEmpty) {
    return const Center(child: Text('No Image'));
  }
  if (imageUrl.startsWith('assets/')) {
    return Image.asset(
      imageUrl,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => const Center(child: Text('Asset Load Error', style: TextStyle(color: Colors.red))),
    );
  } else {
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

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  Widget _buildCategoryChip(BuildContext context, String label, String categoryKey) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: ActionChip(
        label: Text(label),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CategoryPage(categoryName: categoryKey),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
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
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),

      // 🔥 ADDED THE AI CHATBOT BUTTON HERE 🔥
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.cyan,
        tooltip: 'Ask AI Assistant',
        child: const Icon(Icons.chat, color: Colors.black),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatPage()),
          );
        },
      ),
      
      body: _buildBackgroundContainer(
        Column( 
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildCategoryChip(context, 'Mobiles', 'mobiles'),
                  _buildCategoryChip(context, 'Accessories', 'accessories'),
                  _buildCategoryChip(context, 'Dresses', 'dresses'),
                  _buildCategoryChip(context, 'Footwear', 'footwear'),
                  _buildCategoryChip(context, 'Electronics', 'electronics'),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(10.0, 4.0, 10.0, 8.0),
              child: Text(
                'All Products',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded( 
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('products').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text('Something went wrong'));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No products found.'));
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
                          elevation: 2, 
                          child: Column(
                            children: [
                              Expanded(
                                child: Center(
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
          ],
        ),
      ),
    );
  }
}