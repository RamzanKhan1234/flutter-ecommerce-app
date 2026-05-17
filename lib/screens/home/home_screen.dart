import 'package:ecommerce_app/core/utils/token_manager.dart';
import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/services/auth_service.dart';
import 'product_detail_screen.dart';
import '../auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoggedIn = false;
  List products = [];
  List filteredProducts = [];
  bool loading = true;

  bool cartActive = false; // 🔥 track cart color

  @override
  void initState() {
    super.initState();
    loadProducts();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final token = await TokenManager.getToken();
    setState(() {
      isLoggedIn = token != null;
    });
  }

  Future<void> loadProducts() async {
    setState(() => loading = true);

    try {
      final response = await ApiService.get("/products");

      if (response["success"] == true) {
        products = List.from(response["data"]["data"]);
        filteredProducts = products;
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => loading = false);
  }

  Future<void> logout() async {
    await AuthService.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void activateCartIcon() {
    setState(() {
      cartActive = true;
    });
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

    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              height: 160,
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
              ),
              alignment: Alignment.bottomLeft,
              child: const Text(
                "E-Shop",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (isLoggedIn)
              ListTile(
                leading: const Icon(Icons.shopping_cart),
                title: const Text("Cart"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, "/cart");
                },
              ),

            if (isLoggedIn)
              ListTile(
                leading: const Icon(Icons.receipt_long),
                title: const Text("My Orders"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, "/orders");
                },
              ),

            if (isLoggedIn)
              ListTile(
                leading: const Icon(Icons.lock),
                title: const Text("Change Password"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, "/change-password");
                },
              ),

            const Spacer(),
            const Divider(),

            if (isLoggedIn)
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text("Logout"),
                onTap: logout,
              ),

            if (!isLoggedIn)
              ListTile(
                leading: const Icon(Icons.login),
                title: const Text("Login"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, "/login");
                },
              ),
          ],
        ),
      ),

      // ================= APPBAR =================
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
          "E-Shop",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // 🔥 CART ICON
          IconButton(
            icon: Icon(
              Icons.shopping_cart,
              color: cartActive ? Colors.white : Colors.black, // 🔥 CHANGED
            ),
            onPressed: () {
              setState(() {
                cartActive = false; // reset to black
              });

              Navigator.pushNamed(context, "/cart");
            },
          ),

          // 🔍 SEARCH ICON
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: ProductSearchDelegate(
                  products,
                  onAddToCart: activateCartIcon,
                ),
              );
            },
          ),
        ],
      ),

      // ================= BODY =================
      body: RefreshIndicator(
        onRefresh: loadProducts,
        child: filteredProducts.isEmpty
            ? const Center(child: Text("No Products Found"))
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredProducts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProductDetailScreen(productId: product["id"]),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 15,
                            color: Colors.black.withOpacity(0.08),
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(18),
                              ),
                              child:
                                  product["images"] != null &&
                                      product["images"].isNotEmpty
                                  ? Image.network(
                                      product["images"][0]["image_url"],
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                    )
                                  : const Center(child: Icon(Icons.image)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product["name"],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (product["discount_price"] != null)
                                      Text(
                                        "\$${product["price"]}",
                                        style: const TextStyle(
                                          decoration:
                                              TextDecoration.lineThrough,
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    Text(
                                      "\$${product["discount_price"] ?? product["price"]}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

// ================= SEARCH DELEGATE =================
class ProductSearchDelegate extends SearchDelegate {
  final List products;
  final VoidCallback onAddToCart;

  ProductSearchDelegate(this.products, {required this.onAddToCart});

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(icon: const Icon(Icons.close), onPressed: () => query = ""),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = products.where((product) {
      final name = product["name"].toString().toLowerCase();
      return name.contains(query.toLowerCase());
    }).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final product = results[index];

        return ListTile(
          title: Text(product["name"]),
          subtitle: Text("\$${product["price"]}"),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(productId: product["id"]),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return buildResults(context);
  }
}
