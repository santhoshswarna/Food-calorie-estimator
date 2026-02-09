const functions = require('firebase-functions');
const Razorpay = require('razorpay');
const cors = require('cors')({ origin: true }); // Allows secure cross-origin requests

// CRITICAL: REPLACE WITH YOUR ACTUAL KEYS 
// Get these from your Razorpay Dashboard (Settings -> API Keys)
const RZ_KEY_ID = 'YOUR_RAZORPAY_KEY_ID'; 
const RZ_KEY_SECRET = 'YOUR_RAZORPAY_KEY_SECRET'; 

const razorpay = new Razorpay({
  key_id: RZ_KEY_ID,
  key_secret: RZ_KEY_SECRET,
});

// HTTPS callable function to create a Razorpay Order
exports.createRazorpayOrder = functions.https.onRequest((req, res) => {
  cors(req, res, async () => {
    // 1. Input Validation
    if (req.method !== 'POST') {
      return res.status(405).send('Method Not Allowed. Use POST.');
    }
    if (!req.body.amount || !req.body.currency) {
      return res.status(400).send('Missing amount or currency in request body.');
    }

    try {
      // Razorpay expects amount in paise (1 INR = 100 paise)
      const amountInPaise = Math.round(req.body.amount * 100); 

      // 2. Define Order Options
      const options = {
        amount: amountInPaise, 
        currency: req.body.currency, // Must be 'INR' for India
        receipt: 'receipt_order_' + Date.now(), // Unique receipt for tracking
        payment_capture: 1, // Automatically capture the payment after success
      };

      // 3. Create the Order via Razorpay API
      const order = await razorpay.orders.create(options);

      // 4. Send the Order ID back to the Flutter app
      return res.status(200).send({
        orderId: order.id,
      });

    } catch (error) {
      // Log the detailed error for debugging in the Firebase Functions logs
      console.error('Razorpay Order Creation Error:', error); 
      
      // Send a general 500 status back to the Flutter app
      return res.status(500).send({
        error: 'Failed to create Razorpay order. Check function logs for details.',
      });
    }
  });
});