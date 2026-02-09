import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final String _apiKey = "AIzaSyCBl47mvtL-XibhfMSUJ_0i6ZNBqPjZS2w";
  late final GenerativeModel _model;

  ChatService() {
  _model = GenerativeModel(
    model: 'models/gemini-2.5-flash', 
    apiKey: _apiKey,
  );
}

  Future<String> getResponse(String userMessage) async {
    try {
      // 1. Fetch current products from Firestore to give AI "knowledge"
      final snapshot = await FirebaseFirestore.instance.collection('products').get();
      
      String productCatalog = "Here is our product catalog:\n";
      for (var doc in snapshot.docs) {
        final data = doc.data();
        productCatalog += "- Name: ${data['name']}, Price: ${data['price']}, Category: ${data['category']}, Material: ${data['material'] ?? 'N/A'}, Features: ${data['features'] ?? 'N/A'}, Description: ${data['description'] ?? ''}\n";
      }

      // 2. Set the System Instructions
      final prompt = [
        Content.text("""
        You are a helpful e-commerce assistant for our store. 
        Use the following product catalog to answer the customer's question. 
        If they ask for a category (like accessories), list all products in that category.
        If they ask about materials or features, look at the specific product details provided.
        Be concise and friendly.
        
        $productCatalog
        
        Customer Question: $userMessage
        """)
      ];

      final response = await _model.generateContent(prompt);
      return response.text ?? "I'm sorry, I couldn't process that.";
    } catch (e) {
  print("Chat Error: $e"); // This will show the error in your Android Studio Console
  return "Error: ${e.toString()}"; // This will show the error inside the chat bubble
}
  }
}