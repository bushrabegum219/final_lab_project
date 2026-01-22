import 'package:flutter/material.dart';
import '../home/home_page.dart';
import '../auth/login_page.dart';
import '../services/supabase_client.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  
  static const coffeeItems = [
    {"name": "Espresso", "price": "\$3"},
    {"name": "Cappuccino", "price": "\$4"},
    {"name": "Latte", "price": "\$4"},
  ];

  static const coldDrinks = [
    {"name": "Iced Coffee", "price": "\$4"},
    {"name": "Cold Brew", "price": "\$5"},
  ];

  static const mochaItems = [
    {"name": "Chocolate Mocha", "price": "\$5"},
    {"name": "Caramel Mocha", "price": "\$5"},
  ];

  static const smoothies = [
    {"name": "Strawberry Smoothie", "price": "\$6"},
    {"name": "Mango Smoothie", "price": "\$6"},
  ];

  
  Widget buildItemRow(Map<String, String> item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(item["name"]!,
              style: const TextStyle(fontSize: 16, color: Colors.white)),
          Text(item["price"]!,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  
  Widget buildSection(String title, List<Map<String, String>> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const Divider(color: Colors.white),
          ...items.map(buildItemRow).toList(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 88, 46, 79),
        title: const Text("The Brownvibe Cafe"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AuthPage()),
            );
          },
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6F4E37), Color(0xFF8B5E3C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text(
                "Welcome to Our Coffee Shop",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.brown.withOpacity(0.6),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(3, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        "MENU",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 15),
                    buildSection("Coffee Items", coffeeItems),
                    buildSection("Cold Drinks", coldDrinks),
                    buildSection("Mocha Items", mochaItems),
                    buildSection("Smoothies", smoothies),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 180,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    if (user != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const HomePage()),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please login first to order"),
                        ),
                      );
                    }
                  },
                  child: const Text(
                    "Order here",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}
