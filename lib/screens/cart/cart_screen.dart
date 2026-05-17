import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart' hide Card;
import '../../core/services/api_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List cartItems = [];
  double total = 0;
  bool loading = true;

  bool codLoading = false;
  bool stripeLoading = false;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    try {
      final response = await ApiService.get("/cart", auth: true);

      if (response["success"] == true) {
        cartItems = response["data"]["items"] ?? [];
        total = double.tryParse(response["data"]["total"].toString()) ?? 0.0;
      }
    } catch (e) {
      print("Cart Load Error: $e");
    }

    setState(() => loading = false);
  }

  Future<void> removeItem(int id) async {
    try {
      await ApiService.delete("/cart/$id", auth: true);
      loadCart();
    } catch (e) {
      print("Remove Error: $e");
    }
  }

  // ================= COD =================
  Future<void> checkoutCOD() async {
    if (phoneController.text.isEmpty || addressController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Phone & Address required")));
      return;
    }

    setState(() => codLoading = true);

    try {
      final response = await ApiService.post("/checkout/cod", {
        "phone": phoneController.text.trim(),
        "address": addressController.text.trim(),
      }, auth: true);

      print("COD Response: $response");

      if (response["success"] == true) {
        Navigator.pushReplacementNamed(context, "/orders");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response["message"] ?? "COD Failed")),
        );
      }
    } catch (e) {
      print("COD Error: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("COD Error: $e")));
    }

    setState(() => codLoading = false);
  }

  // ================= STRIPE =================
  Future<void> payWithStripe() async {
    if (phoneController.text.isEmpty || addressController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Phone & Address required")));
      return;
    }

    setState(() => stripeLoading = true);

    try {
      final intent = await ApiService.post(
        "/stripe/payment-intent",
        {},
        auth: true,
      );

      final clientSecret = intent["clientSecret"];

      print("Client Secret: $clientSecret");

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: "E-Shop",
        ),
      );

      await Stripe.instance.presentPaymentSheet();

      // 🔥 FIX: extract payment intent id
      final paymentIntentId = clientSecret.split('_secret')[0];

      final confirmResponse = await ApiService.post("/stripe/confirm-order", {
        "phone": phoneController.text.trim(),
        "address": addressController.text.trim(),
        "payment_intent": paymentIntentId, // 🔥 IMPORTANT FIX
      }, auth: true);

      print("Stripe Confirm Response: $confirmResponse");

      if (confirmResponse["success"] == true) {
        Navigator.pushReplacementNamed(context, "/orders");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(confirmResponse["message"] ?? "Stripe Failed"),
          ),
        );
      }
    } catch (e) {
      print("Stripe Error: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Stripe Error: $e")));
    }

    setState(() => stripeLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF667EEA)),
        ),
      );
    }

    if (cartItems.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text("Your cart is empty", style: TextStyle(fontSize: 18)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            ),
          ),
        ),
        title: const Text(
          "My Cart",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                final product = item["product"];

                String? imageUrl;

                if (product["images"] != null && product["images"].isNotEmpty) {
                  imageUrl = product["images"][0]["image_url"];
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 12,
                        color: Colors.black.withOpacity(0.05),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: imageUrl != null
                            ? Image.network(
                                imageUrl,
                                height: 70,
                                width: 70,
                                fit: BoxFit.cover,
                              )
                            : const Icon(Icons.image, size: 60),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product["name"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Qty: ${item["quantity"]}",
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => removeItem(item["id"]),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(blurRadius: 12, color: Colors.black12)],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "\$${total.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    labelText: "Phone",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressController,
                  decoration: InputDecoration(
                    labelText: "Address",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: codLoading ? null : checkoutCOD,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: codLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Cash on Delivery"),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: stripeLoading ? null : payWithStripe,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF667EEA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: stripeLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Pay with Stripe"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
