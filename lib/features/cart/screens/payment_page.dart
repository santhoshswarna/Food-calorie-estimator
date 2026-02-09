import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Note: We keep Razorpay imports for now, but the logic is bypassed.
import 'package:razorpay_flutter/razorpay_flutter.dart'; 
import 'dart:convert';
import 'package:http/http.dart' as http; 

class PaymentPage extends StatefulWidget {
  final double totalAmount;
  
  const PaymentPage({super.key, required this.totalAmount});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  // We keep the Razorpay instance and handlers defined, but they won't be actively used yet.
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    // Initialize handlers but rely on the main function being bypassed.
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    
    // We remove the auto-open call here to allow the manual button to work cleanly
    // WidgetsBinding.instance.addPostFrameCallback((_) { _createAndOpenRazorpayOrder(); });
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  // --- MOCK HANDLERS (To fulfill the Razorpay contract) ---
  void _handlePaymentSuccess(PaymentSuccessResponse response) {}
  void _handlePaymentError(PaymentFailureResponse response) {}
  void _handleExternalWallet(ExternalWalletResponse response) {}
  
  // --- CORE LOGIC: SIMULATE ORDER PLACEMENT ---

  Future<void> _logOrderAndClearCart(String? paymentId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    final cartRef = FirebaseFirestore.instance.collection('carts').doc(user.uid).collection('items');
    final cartSnapshot = await cartRef.get();

    // 1. Log the MOCK order
    await FirebaseFirestore.instance.collection('orders').add({
      'userId': user.uid,
      'items': cartSnapshot.docs.map((doc) => doc.data()).toList(),
      'totalAmount': widget.totalAmount,
      'paymentId': "MOCK_PAYMENT_DEMO_ID", // Use a placeholder ID
      'orderDate': FieldValue.serverTimestamp(),
      'status': 'Order Placed', // Custom status for the demo
    });

    // 2. Clear the cart
    for (var doc in cartSnapshot.docs) {
      await doc.reference.delete();
    }
  }
  
  Future<void> _processMockPayment(BuildContext context) async {
    // Show a loading indicator
    showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));
    
    // Simulate a network delay (like a real payment gateway would have)
    await Future.delayed(const Duration(seconds: 2));

    try {
      // 1. Simulate Success Message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order simulated and logged.')),
      );
      
      // 2. Log the MOCK order and clear cart
      await _logOrderAndClearCart("MOCK_PAYMENT_DEMO_ID");
      
      // Close the loading indicator
      Navigator.pop(context); 
      
      // 3. Navigate home
      Navigator.of(context).popUntil((route) => route.isFirst);

    } catch (e) {
      // If something fails (e.g., Firestore write error)
      if (Navigator.of(context).canPop()) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error placing order: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Helper function for background (re-defined here for copy-paste simplicity)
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

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      
      body: _buildBackgroundContainer(
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security_update_warning, size: 50, color: Colors.orangeAccent),
              const SizedBox(height: 10),
              const Text(
                'PAYMENT SYSTEM IS OFFLINE',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent),
              ),
              const SizedBox(height: 10),
              const Text(
                'Click "Place Order" to simulate a successful transaction',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 30),
              
              // This is the new mock button
              ElevatedButton(
                onPressed: () => _processMockPayment(context),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(250, 55),
                  backgroundColor: Colors.cyan,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'Place Demo Order (₹${widget.totalAmount.toStringAsFixed(2)})', 
                  style: const TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}