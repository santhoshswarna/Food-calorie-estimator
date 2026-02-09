import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
// NEW IMPORT for payment page navigation
import 'package:e_commerce_website/features/cart/screens/payment_page.dart';

// Helper function to create the themed background container
Widget _buildBackgroundContainer(Widget child) {
  return Container(
    decoration: BoxDecoration(
      // Background Image
      image: const DecorationImage(
        image: AssetImage('assets/images/backgroundimage.png'), // YOUR IMAGE HERE
        fit: BoxFit.cover,
        opacity: 0.1, // Low opacity for content readability
      ),
      // Gradient Overlay (Subtle fade)
      gradient: LinearGradient(
        colors: [
          Colors.black.withOpacity(0.1), // Very slight gradient for depth
          Colors.black.withOpacity(0.05),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    ),
    child: child,
  );
}

// 🔥 CORE FIX: Conditional Image Loading Helper (NEW FOR THIS FILE)
Widget _buildProductImage(String? imageUrl, {double? height, BoxFit fit = BoxFit.cover}) {
  if (imageUrl == null || imageUrl.isEmpty) {
    return const Center(child: Text('No Image'));
  }

  // Check if the path is a local asset path
  if (imageUrl.startsWith('assets/')) {
    return Image.asset(
      imageUrl,
      width: 50, // Fixed width for cart list view
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => const Center(child: Text('Asset Error')),
    );
  } else {
    // Treat the path as a network URL
    return Image.network(
      imageUrl,
      width: 50, // Fixed width for cart list view
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
      errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.error, color: Colors.red, size: 20)),
    );
  }
}
// END OF CORE FIX HELPER

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Handle unauthenticated state (no background needed here)
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Cart')),
        body: const Center(child: Text('Please sign in to view your cart.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.white, // Keep AppBar white for consistency
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      
      // CORE CHANGE: Wrap the body in the background container
      body: _buildBackgroundContainer(
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('carts')
              .doc(user.uid)
              .collection('items')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('Something went wrong'));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('Your cart is empty.'));
            }

            final cartItems = snapshot.data!.docs;
            double total = 0;
            for (var item in cartItems) {
              // Safely ensure price is treated as a number for calculation
              total += (item['price'] as num? ?? 0) * (item['quantity'] as num? ?? 0);
            }

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return ListTile(
                        // 🔥 CORE FIX IMPLEMENTATION 🔥
                        leading: _buildProductImage(item['imageUrl'], height: 50),
                        
                        title: Text(item['name'], style: const TextStyle(color: Colors.black)),
                        subtitle: Text('\$${item['price'].toString()} x ${item['quantity']}', style: const TextStyle(color: Colors.black54)),
                        trailing: IconButton(
                          icon: const Icon(Icons.remove_shopping_cart, color: Colors.red),
                          onPressed: () {
                            // Remove item from cart in Firestore
                            FirebaseFirestore.instance
                                .collection('carts')
                                .doc(user.uid)
                                .collection('items')
                                .doc(item.id)
                                .delete();
                          },
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Total: \$${total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
                // Checkout Button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (total > 0) {
                          // Navigate to the PaymentPage, passing the total amount
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PaymentPage(totalAmount: total),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Add items to proceed!')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan, // Themed color
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Proceed to Checkout', style: TextStyle(color: Colors.black)),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}