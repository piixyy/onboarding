import 'package:flutter/material.dart';

class PaymentProcessingScreen extends StatefulWidget {
  final VoidCallback onPaymentSuccess;

  const PaymentProcessingScreen({super.key, required this.onPaymentSuccess});

  @override
  State<PaymentProcessingScreen> createState() => _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen> {
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _startMockPayment();
  }

  void _startMockPayment() async {
    // Simulate network delay (like a bank page loading)
    await Future.delayed(const Duration(seconds: 3));
    
    if (mounted) {
      setState(() => _isSuccess = true);
    }

    // Wait 1 more second to show the success checkmark, then go back
    await Future.delayed(const Duration(seconds: 1));
    widget.onPaymentSuccess(); 
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _isSuccess 
              ? const Icon(Icons.check_circle, color: Colors.green, size: 100)
              : const CircularProgressIndicator(strokeWidth: 6),
            const SizedBox(height: 24),
            Text(
              _isSuccess ? "Payment Confirmed!" : "Securely Processing Payment...",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text("Please do not refresh or close the app", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}