import 'package:flutter/material.dart';
import '../services/supabase_client.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final supabase = SupabaseService.client;
  final _controller = TextEditingController();

  
  Future<void> addOrder() async {
    if (_controller.text.trim().isEmpty) return;

    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      await supabase.from('Orders').insert({
        'Item': _controller.text.trim(), 
        'User_id': user.id,              
        'Quantity': 1,
        'Status': 'pending',
      });

      _controller.clear();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  
  Future<void> deleteOrder(dynamic id) async {
    await supabase.from('Orders').delete().eq('id', id);
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    final stream = supabase
        .from('Orders')
        .stream(primaryKey: ['id'])
        .eq('User_id', user!.id); 

    return Scaffold(
      appBar: AppBar(
        title: const Text("Coffee Shop Orders"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration:
                        const InputDecoration(labelText: "Add Coffee Item"),
                  ),
                ),
                IconButton(
                  onPressed: addOrder,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final orders = snapshot.data!;
                if (orders.isEmpty) {
                  return const Center(child: Text("No orders yet"));
                }

                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];

                    return ListTile(
                      title: Text(order['Item']),
                      subtitle: Text(
                        "Qty: ${order['Quantity']} | Status: ${order['Status']}",
                      ),
                      trailing: IconButton(
                        icon:
                            const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => deleteOrder(order['id']),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
