import 'package:ecommerce_app/core/utils/token_manager.dart';
import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/full_screen_image_viewer.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Map product = {};
  bool loading = true;
  bool adding = false;
  bool cartActive = false; // 🔥 track cart icon color
  int currentImage = 0;

  final PageController pageController = PageController();

  @override
  void initState() {
    super.initState();
    loadProduct();
  }

  Future<void> loadProduct() async {
    try {
      final response = await ApiService.get("/products/${widget.productId}");

      setState(() {
        product = response["data"] ?? {};
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Future<void> addToCart() async {
    final token = await TokenManager.getToken();

    // 🔐 LOGIN CHECK
    if (token == null) {
      Navigator.pushNamed(context, "/login");
      return;
    }

    setState(() => adding = true);

    try {
      final response = await ApiService.post("/cart/add", {
        "product_id": product["id"],
      }, auth: true);

      if (response["success"] == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Added to cart")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => adding = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: Color(0xFF667EEA),
          ),
        ),
      );
    }

    final images = product["images"] ?? [];
    final price = product["price"];
    final discount = product["discount_price"];
    final stock = product["stock"] ?? 0;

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
          "Product Details",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.shopping_cart,
              color: cartActive ? Colors.white : Colors.black,
            ),
            onPressed: () {
              setState(() {
                cartActive = false; // 🔥 reset to black
              });

              Navigator.pushNamed(context, "/cart");
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= IMAGE SLIDER =================
            SizedBox(
              height: 320,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: pageController,
                    itemCount: images.length,
                    onPageChanged: (index) {
                      setState(() => currentImage = index);
                    },
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FullScreenImageViewer(
                                images: images,
                                initialIndex: index,
                              ),
                            ),
                          );
                        },
                        child: Image.network(
                          images[index]["image_url"],
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      );
                    },
                  ),

                  Positioned(
                    bottom: 15,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: currentImage == index ? 12 : 8,
                          height: currentImage == index ? 12 : 8,
                          decoration: BoxDecoration(
                            color: currentImage == index
                                ? Colors.white
                                : Colors.white54,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                product["name"] ?? "",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (discount != null)
                    Text(
                      "\$$price",
                      style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey,
                      ),
                    ),
                  const SizedBox(width: 8),
                  Text(
                    "\$${discount ?? price}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                stock > 0 ? "In Stock" : "Out of Stock",
                style: TextStyle(
                  color: stock > 0 ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    color: Colors.black.withOpacity(0.05),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Description",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product["description"] ?? "No description available.",
                    style: const TextStyle(fontSize: 15),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
        ),
        child: SizedBox(
          height: 55,
          child: ElevatedButton(
            onPressed: stock == 0 || adding ? null : addToCart,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667EEA),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: adding
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("Add To Cart", style: TextStyle(fontSize: 16)),
          ),
        ),
      ),
    );
  }
}
