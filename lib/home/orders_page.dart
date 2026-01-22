import 'package:flutter/material.dart';
import '../services/supabase_client.dart';
import '../pay/pay_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final supabase = SupabaseService.client;
  final _itemController = TextEditingController();
  int quantity = 1;

  final List<String> allowedItems = [
    "Espresso",
    "Cappuccino",
    "Latte",
    "Iced Coffee",
    "Cold Brew",
    "Chocolate Mocha",
    "Caramel Mocha",
    "Strawberry Smoothie",
    "Mango Smoothie",
  ];

  Future<void> addOrder() async {
    final user = supabase.auth.currentUser;
    final itemName = _itemController.text.trim();

    if (itemName.isEmpty || user == null) return;

    if (!allowedItems.contains(itemName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("This item is not available"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await supabase.from('Orders').insert({
      'Item': itemName,
      'Quantity': quantity,
      'Status': 'pending',
      'User_id': user.id,
    });

    _itemController.clear();
    setState(() => quantity = 1);
  }

  Future<void> deleteOrder(int id) async {
    await supabase.from('Orders').delete().eq('id', id);
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'canceled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = supabase
        .from('Orders')
        .stream(primaryKey: ['id'])
        .eq('User_id', supabase.auth.currentUser!.id);

    return Scaffold(
      resizeToAvoidBottomInset: false, 
      appBar: AppBar(
        title: const Text("Coffee Shop Orders"),
        backgroundColor: Colors.brown,
      ),

      body: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.brown, Color(0xFFB08B4F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _itemController,
                      decoration: const InputDecoration(
                        labelText: "Coffee Name",
                        prefixIcon:
                            Icon(Icons.local_cafe, color: Colors.brown),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            if (quantity > 1) setState(() => quantity--);
                          },
                        ),
                        Text(
                          quantity.toString(),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => setState(() => quantity++),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: addOrder,
                        child: const Text("Add Order"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: stream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final orders = snapshot.data!;
                  if (orders.isEmpty) {
                    return const Center(
                      child: Text(
                        "No orders yet",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                getStatusColor(order['Status']),
                            child: const Icon(Icons.local_cafe,
                                color: Colors.white),
                          ),
                          title: Text(order['Item']),
                          subtitle: Text(
                            "Qty: ${order['Quantity']} | ${order['Status']}",
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteOrder(order['id']),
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

      
      bottomSheet: Container(
        padding: const EdgeInsets.all(12),
        color: Colors.white,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PayPage()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              "Pay Bill",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
