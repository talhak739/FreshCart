import 'package:flutter/material.dart';

class StockAlertDialog extends StatelessWidget {
  final String productName;
  final int availableStock;
  final int requestedQuantity;

  const StockAlertDialog({
    super.key,
    required this.productName,
    required this.availableStock,
    required this.requestedQuantity,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Stock Limit Reached'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Product: $productName'),
          const SizedBox(height: 8),
          Text('Available Stock: $availableStock items'),
          const SizedBox(height: 8),
          Text('Requested: $requestedQuantity items'),
          const SizedBox(height: 16),
          Text(
            'You cannot add more items than available in stock.',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    );
  }
}