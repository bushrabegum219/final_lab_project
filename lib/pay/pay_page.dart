import 'package:flutter/material.dart';

class PayPage extends StatefulWidget {
  const PayPage({super.key});

  @override
  State<PayPage> createState() => _PayPageState();
}

class _PayPageState extends State<PayPage> {
  String selectedPayment = 'Cash';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Choose Payment Method",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            RadioListTile(
              title: const Text("Cash"),
              value: 'Cash',
              groupValue: selectedPayment,
              onChanged: (value) {
                setState(() => selectedPayment = value!);
              },
            ),
            RadioListTile(
              title: const Text("Bkash"),
              value: 'Bkash',
              groupValue: selectedPayment,
              onChanged: (value) {
                setState(() => selectedPayment = value!);
              },
            ),
            RadioListTile(
              title: const Text("Card"),
              value: 'Card',
              groupValue: selectedPayment,
              onChanged: (value) {
                setState(() => selectedPayment = value!);
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Payment done via $selectedPayment"),
                  ),
                );
              },
              child: const Text("Pay Bill"),
            ),
          ],
        ),
      ),
    );
  }
}
